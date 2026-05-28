import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/photo_story.dart';
import '../../domain/entities/story_theme.dart';
import 'providers.dart';

class StoryGenerationState {
  final bool isGenerating;
  final int progress;
  final int total;
  final String? currentPhotoId;
  final String? error;

  const StoryGenerationState({
    this.isGenerating = false,
    this.progress = 0,
    this.total = 0,
    this.currentPhotoId,
    this.error,
  });

  StoryGenerationState copyWith({
    bool? isGenerating,
    int? progress,
    int? total,
    String? currentPhotoId,
    String? error,
  }) =>
      StoryGenerationState(
        isGenerating: isGenerating ?? this.isGenerating,
        progress: progress ?? this.progress,
        total: total ?? this.total,
        currentPhotoId: currentPhotoId ?? this.currentPhotoId,
        error: error,
      );
}

class StoryGenerationNotifier
    extends AsyncNotifier<StoryGenerationState> {
  static const _uuid = Uuid();

  @override
  Future<StoryGenerationState> build() async {
    return const StoryGenerationState();
  }

  Future<PhotoStory?> generateForPhoto(
    AssetEntity asset, {
    StoryTheme? theme,
    String? customPrompt,
  }) async {
    final groq = ref.read(groqRepositoryProvider);
    if (groq == null) {
      state = AsyncData(state.value!.copyWith(error: 'No API key configured'));
      return null;
    }

    final storyRepo = ref.read(storyRepositoryProvider);
    final settings = ref.read(settingsProvider);
    final resolvedTheme = theme ?? settings.defaultTheme;

    state = AsyncData(state.value!.copyWith(
      isGenerating: true,
      currentPhotoId: asset.id,
      error: null,
    ));

    try {
      final bytes = await asset.originBytes;
      if (bytes == null) throw Exception('Could not load image bytes');

      final storyText = await groq.generateStory(
        imageBytes: bytes,
        theme: resolvedTheme,
        customPrompt: customPrompt,
      );

      final story = PhotoStory(
        id: _uuid.v4(),
        photoLocalId: asset.id,
        storyText: storyText,
        theme: resolvedTheme,
        customPrompt: customPrompt,
        createdAt: DateTime.now(),
        photoTakenAt: asset.createDateTime,
      );

      await storyRepo.saveStory(story);
      await storyRepo.setLastScannedAt(DateTime.now());

      ref.invalidate(libraryProvider);

      state = AsyncData(state.value!.copyWith(
        isGenerating: false,
        currentPhotoId: null,
      ));
      return story;
    } catch (e) {
      state = AsyncData(state.value!.copyWith(
        isGenerating: false,
        error: e.toString(),
        currentPhotoId: null,
      ));
      return null;
    }
  }

  Future<String> backfillAllPhotos({StoryTheme? theme}) async {
    final groq = ref.read(groqRepositoryProvider);
    if (groq == null) return 'no_api_key';

    final perm = await PhotoManager.requestPermissionExtend();
    if (!perm.isAuth && !perm.hasAccess) return 'no_permission';

    final storyRepo = ref.read(storyRepositoryProvider);
    final existing = await storyRepo.getPhotoIdsWithStories();

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      filterOption: FilterOptionGroup(
        orders: [const OrderOption(type: OrderOptionType.createDate, asc: false)],
      ),
    );

    if (albums.isEmpty) return 'no_photos';

    final cameraAlbum = albums.firstWhere(
      (a) => a.isAll,
      orElse: () => albums.first,
    );

    final assets = await cameraAlbum.getAssetListRange(start: 0, end: 99999);
    final pending = assets.where((a) => !existing.contains(a.id)).toList();

    if (pending.isEmpty) return 'all_done';

    state = AsyncData(state.value!.copyWith(
      isGenerating: true,
      progress: 0,
      total: pending.length,
    ));

    for (var i = 0; i < pending.length; i++) {
      await generateForPhoto(pending[i], theme: theme);
      state = AsyncData(state.value!.copyWith(progress: i + 1));
    }

    state = AsyncData(state.value!.copyWith(isGenerating: false));
    return 'done';
  }
}
