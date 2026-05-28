import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/photo_story.dart';
import '../../domain/entities/story_theme.dart';
import '../models/story_model.dart';

class StoryRepository {
  static const _storiesKey = 'stories_v1';
  static const _lastScannedKey = 'last_scanned_at';

  final SharedPreferences _prefs;

  StoryRepository(this._prefs);

  Future<List<PhotoStory>> getAllStories() async {
    final raw = _prefs.getStringList(_storiesKey) ?? [];
    return raw
        .map((s) => StoryModel.fromJson(jsonDecode(s) as Map<String, dynamic>).toEntity())
        .toList()
      ..sort((a, b) => b.photoTakenAt.compareTo(a.photoTakenAt));
  }

  Future<PhotoStory?> getStoryForPhoto(String photoLocalId) async {
    final all = await getAllStories();
    try {
      return all.firstWhere((s) => s.photoLocalId == photoLocalId);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveStory(PhotoStory story) async {
    final all = await getAllStories();
    final updated = all.where((s) => s.id != story.id).toList()..add(story);
    await _persist(updated);
  }

  Future<void> deleteStory(String storyId) async {
    final all = await getAllStories();
    await _persist(all.where((s) => s.id != storyId).toList());
  }

  Future<List<PhotoStory>> getStoriesForSeries(String seriesId) async {
    final all = await getAllStories();
    return all
        .where((s) => s.seriesId == seriesId)
        .toList()
      ..sort((a, b) => (a.seriesPartNumber ?? 0).compareTo(b.seriesPartNumber ?? 0));
  }

  Future<List<PhotoStory>> searchStories(String query) async {
    final all = await getAllStories();
    final q = query.toLowerCase();
    return all
        .where((s) => s.storyText.toLowerCase().contains(q))
        .toList();
  }

  Future<List<PhotoStory>> getStoriesByTheme(StoryTheme theme) async {
    final all = await getAllStories();
    return all.where((s) => s.theme == theme).toList();
  }

  Future<Set<String>> getPhotoIdsWithStories() async {
    final all = await getAllStories();
    return all.map((s) => s.photoLocalId).toSet();
  }

  Future<DateTime?> getLastScannedAt() async {
    final ms = _prefs.getInt(_lastScannedKey);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  Future<void> setLastScannedAt(DateTime dt) async {
    await _prefs.setInt(_lastScannedKey, dt.millisecondsSinceEpoch);
  }

  Future<void> _persist(List<PhotoStory> stories) async {
    final raw = stories
        .map((s) => jsonEncode(StoryModel.fromEntity(s).toJson()))
        .toList();
    await _prefs.setStringList(_storiesKey, raw);
  }
}
