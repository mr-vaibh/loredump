enum StoryTheme {
  dramatic,
  darkComedy,
  thrillerNoir,
  natureDocumentary,
  romance,
  cosmicHorror,
  custom,
}

extension StoryThemeX on StoryTheme {
  String get displayName => switch (this) {
        StoryTheme.dramatic => 'Dramatic / Unhinged',
        StoryTheme.darkComedy => 'Dark Comedy',
        StoryTheme.thrillerNoir => 'Thriller / Noir',
        StoryTheme.natureDocumentary => 'Nature Documentary',
        StoryTheme.romance => 'Romance',
        StoryTheme.cosmicHorror => 'Cosmic Horror',
        StoryTheme.custom => 'Custom Prompt',
      };

  String get emoji => switch (this) {
        StoryTheme.dramatic => '🎭',
        StoryTheme.darkComedy => '😈',
        StoryTheme.thrillerNoir => '🕵️',
        StoryTheme.natureDocumentary => '🎙️',
        StoryTheme.romance => '🌹',
        StoryTheme.cosmicHorror => '🐙',
        StoryTheme.custom => '✍️',
      };
}
