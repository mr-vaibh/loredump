import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../domain/entities/generation_mode.dart';
import '../../../core/widgets/logo.dart';
import '../../providers/providers.dart';
import '../../providers/story_generation_notifier.dart';
import '../../widgets/story/story_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _permissionGranted = false;
  bool _permissionPermanentlyDenied = false;

  @override
  void initState() {
    super.initState();
    _loadRecentPhotos();
  }

  Future<void> _loadRecentPhotos() async {
    final perm = await PhotoManager.requestPermissionExtend();
    print('Permission state: $perm, isAuth: ${perm.isAuth}, hasAccess: ${perm.hasAccess}');

    if (perm.isAuth || perm.hasAccess) {
      setState(() {
        _permissionGranted = true;
        _permissionPermanentlyDenied = false;
      });
    } else {
      // Check if permanently denied (won't show dialog again)
      final isPermanent = perm == PermissionState.denied ||
          perm == PermissionState.restricted;
      setState(() {
        _permissionGranted = false;
        _permissionPermanentlyDenied = isPermanent;
      });
      return;
    }

    final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
    if (albums.isEmpty) return;

    final allAlbum = albums.firstWhere((a) => a.isAll, orElse: () => albums.first);
    final assets = await allAlbum.getAssetListRange(start: 0, end: 20);

    final mode = ref.read(settingsProvider).generationMode;
    if (mode == GenerationMode.onOpen) {
      _autoScanNewPhotos(assets);
    }
  }

  Future<void> _autoScanNewPhotos(List<AssetEntity> assets) async {
    final storyRepo = ref.read(storyRepositoryProvider);
    final lastScanned = await storyRepo.getLastScannedAt();
    final newPhotos = lastScanned != null
        ? assets.where((a) => a.createDateTime.isAfter(lastScanned)).toList()
        : assets.take(3).toList();

    for (final photo in newPhotos) {
      final existing = await storyRepo.getStoryForPhoto(photo.id);
      if (existing == null) {
        await ref.read(storyGenerationProvider.notifier).generateForPhoto(photo);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final genState = ref.watch(storyGenerationProvider);
    final libraryState = ref.watch(libraryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoreDumpLogo(size: 32),
            SizedBox(width: 10),
            Text('LORE DUMP'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: () => context.push('/album-picker'),
            tooltip: 'Pick from album',
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (genState.value?.isGenerating == true)
            SliverToBoxAdapter(child: _GeneratingBanner(state: genState.value!)),
          if (!_permissionGranted)
            SliverFillRemaining(
              child: _PermissionPrompt(
                onGrant: _loadRecentPhotos,
                permanentlyDenied: _permissionPermanentlyDenied,
              ),
            )
          else ...[
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('RECENT STORIES', style: TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.grey)),
              ),
            ),
            libraryState.when(
              data: (lib) => lib.stories.isEmpty
                  ? const SliverFillRemaining(child: _EmptyState())
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (ctx, i) => StoryCard(story: lib.stories[i]),
                        childCount: lib.stories.take(10).length,
                      ),
                    ),
              loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
              error: (e, _) => SliverFillRemaining(child: Center(child: Text('Error: $e'))),
            ),
          ],
        ],
      ),
    );
  }
}

class _GeneratingBanner extends StatelessWidget {
  final StoryGenerationState state;
  const _GeneratingBanner({required this.state});

  @override
  Widget build(BuildContext context) {
    final progress = state.total > 0 ? state.progress / state.total : null;
    return Container(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: progress,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              state.total > 0
                  ? 'Generating stories... ${state.progress}/${state.total}'
                  : 'Generating story...',
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionPrompt extends StatelessWidget {
  final VoidCallback onGrant;
  final bool permanentlyDenied;
  const _PermissionPrompt({required this.onGrant, this.permanentlyDenied = false});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.photo_library, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Photo access needed', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(
              permanentlyDenied
                  ? 'Permission was denied. Open Settings and enable Photos access for LoreDump.'
                  : 'LoreDump needs access to your photos to generate stories.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: permanentlyDenied
                  ? () => PhotoManager.openSetting()
                  : onGrant,
              child: Text(permanentlyDenied ? 'Open Settings' : 'Grant Access'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoreDumpLogo(size: 72),
            SizedBox(height: 16),
            Text('No stories yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            Text('New photos will get stories automatically.\nOr go to Settings to backfill existing photos.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
