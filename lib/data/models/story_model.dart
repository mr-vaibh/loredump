import '../../domain/entities/photo_story.dart';
import '../../domain/entities/story_theme.dart';

class StoryModel {
  final String id;
  final String photoLocalId;
  final String? seriesId;
  final int? seriesPartNumber;
  final String storyText;
  final String themeName;
  final String? customPrompt;
  final int createdAtMs;
  final int photoTakenAtMs;

  const StoryModel({
    required this.id,
    required this.photoLocalId,
    this.seriesId,
    this.seriesPartNumber,
    required this.storyText,
    required this.themeName,
    this.customPrompt,
    required this.createdAtMs,
    required this.photoTakenAtMs,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) => StoryModel(
        id: json['id'] as String,
        photoLocalId: json['photo_local_id'] as String,
        seriesId: json['series_id'] as String?,
        seriesPartNumber: json['series_part_number'] as int?,
        storyText: json['story_text'] as String,
        themeName: json['theme_name'] as String,
        customPrompt: json['custom_prompt'] as String?,
        createdAtMs: json['created_at_ms'] as int,
        photoTakenAtMs: json['photo_taken_at_ms'] as int,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'photo_local_id': photoLocalId,
        'series_id': seriesId,
        'series_part_number': seriesPartNumber,
        'story_text': storyText,
        'theme_name': themeName,
        'custom_prompt': customPrompt,
        'created_at_ms': createdAtMs,
        'photo_taken_at_ms': photoTakenAtMs,
      };

  PhotoStory toEntity() => PhotoStory(
        id: id,
        photoLocalId: photoLocalId,
        seriesId: seriesId,
        seriesPartNumber: seriesPartNumber,
        storyText: storyText,
        theme: StoryTheme.values.firstWhere(
          (t) => t.name == themeName,
          orElse: () => StoryTheme.dramatic,
        ),
        customPrompt: customPrompt,
        createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
        photoTakenAt: DateTime.fromMillisecondsSinceEpoch(photoTakenAtMs),
      );

  static StoryModel fromEntity(PhotoStory story) => StoryModel(
        id: story.id,
        photoLocalId: story.photoLocalId,
        seriesId: story.seriesId,
        seriesPartNumber: story.seriesPartNumber,
        storyText: story.storyText,
        themeName: story.theme.name,
        customPrompt: story.customPrompt,
        createdAtMs: story.createdAt.millisecondsSinceEpoch,
        photoTakenAtMs: story.photoTakenAt.millisecondsSinceEpoch,
      );
}
