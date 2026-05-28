import 'story_theme.dart';

class PhotoStory {
  final String id;
  final String photoLocalId;
  final String? seriesId;
  final int? seriesPartNumber;
  final String storyText;
  final StoryTheme theme;
  final String? customPrompt;
  final DateTime createdAt;
  final DateTime photoTakenAt;

  const PhotoStory({
    required this.id,
    required this.photoLocalId,
    this.seriesId,
    this.seriesPartNumber,
    required this.storyText,
    required this.theme,
    this.customPrompt,
    required this.createdAt,
    required this.photoTakenAt,
  });
}

class StorySeries {
  final String id;
  final String title;
  final List<PhotoStory> parts;
  final DateTime createdAt;

  const StorySeries({
    required this.id,
    required this.title,
    required this.parts,
    required this.createdAt,
  });
}
