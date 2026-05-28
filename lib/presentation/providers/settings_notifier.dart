import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/generation_mode.dart';
import '../../domain/entities/story_theme.dart';
import '../../services/story_foreground_service.dart';
import 'providers.dart';

class SettingsState {
  final StoryTheme defaultTheme;
  final GenerationMode generationMode;
  final bool hasApiKey;

  const SettingsState({
    this.defaultTheme = StoryTheme.dramatic,
    this.generationMode = GenerationMode.onOpen,
    this.hasApiKey = false,
  });

  SettingsState copyWith({
    StoryTheme? defaultTheme,
    GenerationMode? generationMode,
    bool? hasApiKey,
  }) =>
      SettingsState(
        defaultTheme: defaultTheme ?? this.defaultTheme,
        generationMode: generationMode ?? this.generationMode,
        hasApiKey: hasApiKey ?? this.hasApiKey,
      );
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final themeName = prefs.getString('default_theme') ?? 'dramatic';
    final modeName = prefs.getString('generation_mode') ?? 'onOpen';
    final hasKey = ref.watch(groqApiKeyProvider).maybeWhen(
          data: (k) => k != null && k.isNotEmpty,
          orElse: () => false,
        );
    return SettingsState(
      defaultTheme: StoryTheme.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => StoryTheme.dramatic,
      ),
      generationMode: GenerationMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => GenerationMode.onOpen,
      ),
      hasApiKey: hasKey,
    );
  }

  Future<void> setGenerationMode(GenerationMode mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('generation_mode', mode.name);
    state = state.copyWith(generationMode: mode);

    final apiKey = await ref.read(groqApiKeyProvider.future);

    if (mode == GenerationMode.alwaysOn && apiKey != null) {
      await StoryForegroundService.start(apiKey);
    } else {
      await StoryForegroundService.stop();
    }
  }

  Future<void> setDefaultTheme(StoryTheme theme) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('default_theme', theme.name);
    state = state.copyWith(defaultTheme: theme);
  }
}
