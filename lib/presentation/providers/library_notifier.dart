import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/photo_story.dart';
import '../../domain/entities/story_theme.dart';
import 'providers.dart';

class LibraryState {
  final List<PhotoStory> stories;
  final StoryTheme? activeFilter;
  final String searchQuery;

  const LibraryState({
    this.stories = const [],
    this.activeFilter,
    this.searchQuery = '',
  });

  LibraryState copyWith({
    List<PhotoStory>? stories,
    StoryTheme? activeFilter,
    bool clearFilter = false,
    String? searchQuery,
  }) =>
      LibraryState(
        stories: stories ?? this.stories,
        activeFilter: clearFilter ? null : (activeFilter ?? this.activeFilter),
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

class LibraryNotifier extends AsyncNotifier<LibraryState> {
  @override
  Future<LibraryState> build() async {
    final repo = ref.watch(storyRepositoryProvider);
    final stories = await repo.getAllStories();
    return LibraryState(stories: stories);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final repo = ref.read(storyRepositoryProvider);
    final stories = await repo.getAllStories();
    state = AsyncData(LibraryState(stories: stories));
  }

  Future<void> setFilter(StoryTheme? theme) async {
    final repo = ref.read(storyRepositoryProvider);
    final stories = theme != null
        ? await repo.getStoriesByTheme(theme)
        : await repo.getAllStories();
    state = AsyncData(
      state.value!.copyWith(
        stories: stories,
        activeFilter: theme,
        clearFilter: theme == null,
      ),
    );
  }

  Future<void> search(String query) async {
    final repo = ref.read(storyRepositoryProvider);
    final stories = query.isEmpty
        ? await repo.getAllStories()
        : await repo.searchStories(query);
    state = AsyncData(
      state.value!.copyWith(stories: stories, searchQuery: query),
    );
  }

  Future<void> deleteStory(String storyId) async {
    final repo = ref.read(storyRepositoryProvider);
    await repo.deleteStory(storyId);
    await refresh();
  }
}
