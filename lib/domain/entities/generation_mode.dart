enum GenerationMode {
  alwaysOn,
  onOpen,
  manual,
}

extension GenerationModeX on GenerationMode {
  String get displayName => switch (this) {
        GenerationMode.alwaysOn => 'Always On',
        GenerationMode.onOpen => 'On App Open',
        GenerationMode.manual => 'Manual Only',
      };

  String get description => switch (this) {
        GenerationMode.alwaysOn =>
          'Runs continuously in the background, even when the app is closed.',
        GenerationMode.onOpen =>
          'Picks up new photos each time you open the app.',
        GenerationMode.manual =>
          'Never generates automatically. Use Backfill or Album Picker.',
      };

  String get icon => switch (this) {
        GenerationMode.alwaysOn => '⚡',
        GenerationMode.onOpen => '📱',
        GenerationMode.manual => '🤚',
      };
}
