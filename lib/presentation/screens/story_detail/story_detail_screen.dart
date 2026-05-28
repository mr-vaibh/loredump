import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../domain/entities/story_theme.dart';
import '../../providers/providers.dart';

class StoryDetailScreen extends ConsumerStatefulWidget {
  final String storyId;
  const StoryDetailScreen({super.key, required this.storyId});

  @override
  ConsumerState<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends ConsumerState<StoryDetailScreen> {
  AssetEntity? _asset;

  @override
  void initState() {
    super.initState();
    _loadAsset();
  }

  Future<void> _loadAsset() async {
    final stories = await ref.read(storyRepositoryProvider).getAllStories();
    final story = stories.firstWhere((s) => s.id == widget.storyId);
    final asset = await AssetEntity.fromId(story.photoLocalId);
    if (mounted) setState(() => _asset = asset);
  }

  @override
  Widget build(BuildContext context) {
    return ref.watch(libraryProvider).when(
          data: (lib) {
            final story = lib.stories.firstWhere(
              (s) => s.id == widget.storyId,
              orElse: () => throw Exception('Story not found'),
            );

            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => _regenerate(story.theme),
                    tooltip: 'Regenerate',
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () => Share.share(story.storyText),
                    tooltip: 'Share',
                  ),
                ],
              ),
              body: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 320,
                    pinned: true,
                    automaticallyImplyLeading: false,
                    flexibleSpace: FlexibleSpaceBar(
                      background: _asset != null
                          ? AssetEntityImage(_asset!, fit: BoxFit.cover)
                          : const ColoredBox(color: Color(0xFF1A1A1A)),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(story.theme.emoji, style: const TextStyle(fontSize: 18)),
                              const SizedBox(width: 8),
                              Text(
                                story.theme.displayName.toUpperCase(),
                                style: const TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(story.storyText, style: Theme.of(context).textTheme.bodyLarge),
                          const SizedBox(height: 32),
                          _ThemeSelector(
                            current: story.theme,
                            onSelect: _regenerate,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
        );
  }

  Future<void> _regenerate(StoryTheme theme) async {
    if (_asset == null) return;
    final genState = ref.read(storyGenerationProvider).value;
    if (genState?.isGenerating == true) return;

    await ref.read(storyRepositoryProvider).deleteStory(widget.storyId);
    await ref
        .read(storyGenerationProvider.notifier)
        .generateForPhoto(_asset!, theme: theme);

    if (mounted) Navigator.of(context).pop();
  }
}

class _ThemeSelector extends StatelessWidget {
  final StoryTheme current;
  final void Function(StoryTheme) onSelect;
  const _ThemeSelector({required this.current, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('RETELL AS', style: TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.grey)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: StoryTheme.values.where((t) => t != StoryTheme.custom).map((t) {
            final selected = t == current;
            return ActionChip(
              label: Text('${t.emoji} ${t.displayName}'),
              backgroundColor: selected
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                  : null,
              side: selected
                  ? BorderSide(color: Theme.of(context).colorScheme.primary)
                  : null,
              onPressed: () => onSelect(t),
            );
          }).toList(),
        ),
      ],
    );
  }
}
