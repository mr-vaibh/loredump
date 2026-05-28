import 'dart:convert';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:http/http.dart' as http;
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/prompt_constants.dart';
import '../domain/entities/story_theme.dart';

// Called by Android when the service starts — must be top-level.
@pragma('vm:entry-point')
void foregroundServiceEntryPoint() {
  FlutterForegroundTask.setTaskHandler(_StoryTaskHandler());
}

class _StoryTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    await _processNewPhotos();
  }

  @override
  Future<void> onRepeatEvent(DateTime timestamp) async {
    await _processNewPhotos();
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {}

  Future<void> _processNewPhotos() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('service_groq_key') ?? '';
    if (apiKey.isEmpty) return;

    final perm = await PhotoManager.requestPermissionExtend();
    if (!perm.isAuth && !perm.hasAccess) return;

    final existing = Set<String>.from(prefs.getStringList('story_photo_ids') ?? []);

    final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
    if (albums.isEmpty) return;

    final all = albums.firstWhere((a) => a.isAll, orElse: () => albums.first);
    final assets = await all.getAssetListRange(start: 0, end: 99999);

    // Process in chronological order (oldest first)
    final pending = assets
        .where((a) => !existing.contains(a.id))
        .toList()
      ..sort((a, b) => a.createDateTime.compareTo(b.createDateTime));

    for (final asset in pending) {
      try {
        final bytes = await asset.originBytes;
        if (bytes == null) continue;

        final themeName = prefs.getString('default_theme') ?? 'dramatic';
        final theme = StoryTheme.values.firstWhere(
          (t) => t.name == themeName,
          orElse: () => StoryTheme.dramatic,
        );

        final story = await _callGroq(apiKey: apiKey, imageBytes: bytes, theme: theme);
        if (story == null) continue;

        // Persist story
        final stories = prefs.getStringList('stories_v1') ?? [];
        stories.add(jsonEncode({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'photo_local_id': asset.id,
          'story_text': story,
          'theme_name': theme.name,
          'created_at_ms': DateTime.now().millisecondsSinceEpoch,
          'photo_taken_at_ms': asset.createDateTime.millisecondsSinceEpoch,
        }));
        await prefs.setStringList('stories_v1', stories);

        final ids = List<String>.from(prefs.getStringList('story_photo_ids') ?? [])..add(asset.id);
        await prefs.setStringList('story_photo_ids', ids);

        FlutterForegroundTask.updateService(
          notificationTitle: 'LoreDump',
          notificationText: 'Story written for ${_formatDate(asset.createDateTime)}',
        );
      } catch (_) {
        continue;
      }
    }
  }

  Future<String?> _callGroq({
    required String apiKey,
    required List<int> imageBytes,
    required StoryTheme theme,
  }) async {
    final base64Image = base64Encode(imageBytes);
    final systemPrompt = switch (theme) {
      StoryTheme.dramatic => PromptConstants.dramaticSystem,
      StoryTheme.darkComedy => PromptConstants.darkComedySystem,
      StoryTheme.thrillerNoir => PromptConstants.thrillerNoirSystem,
      StoryTheme.natureDocumentary => PromptConstants.natureDocumentarySystem,
      StoryTheme.romance => PromptConstants.romanceSystem,
      StoryTheme.cosmicHorror => PromptConstants.cosmicHorrorSystem,
      StoryTheme.custom => PromptConstants.dramaticSystem,
    };

    final response = await http.post(
      Uri.parse('${AppConstants.groqBaseUrl}/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': AppConstants.defaultModel,
        'messages': [
          {'role': 'system', 'content': systemPrompt},
          {
            'role': 'user',
            'content': [
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/jpeg;base64,$base64Image'},
              },
              {'type': 'text', 'text': 'Write the story now.'},
            ],
          },
        ],
        'max_tokens': 500,
        'temperature': 1.1,
      }),
    );

    if (response.statusCode != 200) return null;
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['choices'][0]['message']['content'] as String?;
  }

  String _formatDate(DateTime dt) =>
      '${dt.day}/${dt.month}/${dt.year}';
}

// ── Service control ──────────────────────────────────────────────────────────

class StoryForegroundService {
  static Future<void> init() async {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'loredump_service',
        channelName: 'LoreDump Story Service',
        channelDescription: 'Generates stories for your photos in the background.',
        onlyAlertOnce: true,
        playSound: false,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(5 * 60 * 1000),
        autoRunOnBoot: true,
        allowWakeLock: true,
      ),
    );
  }

  static Future<void> start(String apiKey) async {
    // Store key where the isolate can reach it
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('service_groq_key', apiKey);

    if (await FlutterForegroundTask.isRunningService) return;

    await FlutterForegroundTask.startService(
      serviceId: 1001,
      notificationTitle: 'LoreDump',
      notificationText: 'Looking for new photos…',
      callback: foregroundServiceEntryPoint,
    );
  }

  static Future<void> stop() async {
    await FlutterForegroundTask.stopService();
  }

  static Future<bool> get isRunning => FlutterForegroundTask.isRunningService;
}
