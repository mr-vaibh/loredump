import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../data/repositories/groq_repository.dart';
import '../../data/repositories/story_repository.dart';
import '../../domain/entities/story_theme.dart';
import 'story_generation_notifier.dart';
import 'library_notifier.dart';
import 'settings_notifier.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in ProviderScope');
});

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final storyRepositoryProvider = Provider<StoryRepository>((ref) {
  return StoryRepository(ref.watch(sharedPreferencesProvider));
});

final groqApiKeyProvider = FutureProvider<String?>((ref) async {
  final storage = ref.watch(secureStorageProvider);
  final stored = await storage.read(key: 'groq_api_key');
  // Fall back to .env if nothing saved in secure storage
  final envKey = dotenv.env['GROQ_API_KEY'];
  return (stored != null && stored.isNotEmpty) ? stored : envKey;
});

final groqRepositoryProvider = Provider<GroqRepository?>((ref) {
  final apiKeyAsync = ref.watch(groqApiKeyProvider);
  return apiKeyAsync.maybeWhen(
    data: (key) => key != null && key.isNotEmpty ? GroqRepository(apiKey: key) : null,
    orElse: () => null,
  );
});

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

final storyGenerationProvider =
    AsyncNotifierProvider<StoryGenerationNotifier, StoryGenerationState>(
  StoryGenerationNotifier.new,
);

final libraryProvider =
    AsyncNotifierProvider<LibraryNotifier, LibraryState>(LibraryNotifier.new);

final selectedThemeProvider = StateProvider<StoryTheme>((ref) {
  return StoryTheme.dramatic;
});
