import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import '../../../domain/entities/story_theme.dart';
import '../../providers/providers.dart';

class AlbumPickerScreen extends ConsumerStatefulWidget {
  const AlbumPickerScreen({super.key});

  @override
  ConsumerState<AlbumPickerScreen> createState() => _AlbumPickerScreenState();
}

class _AlbumPickerScreenState extends ConsumerState<AlbumPickerScreen> {
  List<AssetPathEntity> _albums = [];
  AssetPathEntity? _selectedAlbum;
  List<AssetEntity> _photos = [];
  final Set<String> _selectedIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    final perm = await PhotoManager.requestPermissionExtend();
    if (!perm.isAuth && !perm.hasAccess) {
      setState(() => _loading = false);
      return;
    }
    final albums = await PhotoManager.getAssetPathList(type: RequestType.image);
    setState(() {
      _albums = albums;
      _loading = false;
    });
  }

  Future<void> _selectAlbum(AssetPathEntity album) async {
    setState(() => _selectedAlbum = album);
    final photos = await album.getAssetListRange(start: 0, end: 200);
    setState(() => _photos = photos);
  }

  Future<void> _generateForSelected() async {
    final selected = _photos.where((p) => _selectedIds.contains(p.id)).toList();
    final theme = ref.read(selectedThemeProvider);
    for (final photo in selected) {
      await ref.read(storyGenerationProvider.notifier).generateForPhoto(photo, theme: theme);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_albums.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('PICK ALBUM')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography_outlined, size: 48, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('No photo access', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              const Text('Grant photo permission first from the Home screen.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => PhotoManager.openSetting(),
                child: const Text('Open Settings'),
              ),
            ],
          ),
        ),
      );
    }

    if (_selectedAlbum == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('PICK ALBUM')),
        body: ListView.builder(
          itemCount: _albums.length,
          itemBuilder: (ctx, i) => ListTile(
            leading: const Icon(Icons.photo_album_outlined),
            title: Text(_albums[i].name),
            onTap: () => _selectAlbum(_albums[i]),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedAlbum!.name.toUpperCase()),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() {
            _selectedAlbum = null;
            _selectedIds.clear();
          }),
        ),
        actions: [
          if (_selectedIds.isNotEmpty)
            TextButton(
              onPressed: _generateForSelected,
              child: Text('Generate ${_selectedIds.length}'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: _ThemeDropdown(
              current: ref.watch(selectedThemeProvider),
              onChanged: (t) => ref.read(selectedThemeProvider.notifier).state = t,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(2),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
              ),
              itemCount: _photos.length,
              itemBuilder: (ctx, i) {
                final photo = _photos[i];
                final selected = _selectedIds.contains(photo.id);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selectedIds.remove(photo.id);
                    } else {
                      _selectedIds.add(photo.id);
                    }
                  }),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AssetEntityImage(photo, fit: BoxFit.cover, thumbnailSize: const ThumbnailSize.square(200)),
                      if (selected)
                        Container(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                          child: const Icon(Icons.check_circle, color: Colors.white),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeDropdown extends StatelessWidget {
  final StoryTheme current;
  final void Function(StoryTheme) onChanged;
  const _ThemeDropdown({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<StoryTheme>(
      value: current,
      onChanged: (t) => t != null ? onChanged(t) : null,
      decoration: const InputDecoration(labelText: 'Story Theme'),
      items: StoryTheme.values
          .where((t) => t != StoryTheme.custom)
          .map((t) => DropdownMenuItem(value: t, child: Text('${t.emoji} ${t.displayName}')))
          .toList(),
    );
  }
}
