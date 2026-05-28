import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/generation_mode.dart';
import '../../../domain/entities/story_theme.dart';
import '../../providers/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final genState = ref.watch(storyGenerationProvider);
    final isBackfilling = genState.value?.isGenerating == true && (genState.value?.total ?? 0) > 0;

    ref.listen(storyGenerationProvider, (_, next) {
      final error = next.value?.error;
      if (error != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), backgroundColor: Colors.red),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader('DEFAULT STORY THEME'),
          ...StoryTheme.values.where((t) => t != StoryTheme.custom).map(
                (t) => RadioListTile<StoryTheme>(
                  value: t,
                  groupValue: settings.defaultTheme,
                  onChanged: (v) => ref.read(settingsProvider.notifier).setDefaultTheme(v!),
                  title: Text('${t.emoji} ${t.displayName}'),
                  activeColor: Theme.of(context).colorScheme.primary,
                ),
              ),
          const SizedBox(height: 24),
          _SectionHeader('GENERATION MODE'),
          ...GenerationMode.values.map((mode) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: settings.generationMode == mode
                      ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5)
                      : BorderSide.none,
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => ref.read(settingsProvider.notifier).setGenerationMode(mode),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Text(mode.icon, style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mode.displayName,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                              const SizedBox(height: 2),
                              Text(mode.description,
                                  style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                        if (settings.generationMode == mode)
                          Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary),
                      ],
                    ),
                  ),
                ),
              )),
          const SizedBox(height: 24),
          _SectionHeader('BACKFILL'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Generate stories for all existing photos that don\'t have one yet.',
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  if (isBackfilling) ...[
                    LinearProgressIndicator(
                      value: genState.value!.total > 0
                          ? genState.value!.progress / genState.value!.total
                          : null,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${genState.value!.progress} / ${genState.value!.total} photos',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ] else
                    ElevatedButton.icon(
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Generate All Missing Stories'),
                      onPressed: () async {
                        final result = await ref
                            .read(storyGenerationProvider.notifier)
                            .backfillAllPhotos();
                        if (!context.mounted) return;
                        final messages = {
                          'no_api_key': 'API key not configured.',
                          'no_permission': 'Grant photo access first from the Home tab.',
                          'no_photos': 'No photos found on this device.',
                          'all_done': 'All photos already have stories.',
                          'done': 'Stories generated!',
                        };
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(messages[result] ?? result),
                            backgroundColor: result == 'done' ? Colors.green : Colors.orange,
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader('APP'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About LoreDump'),
                  trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                  onTap: () => context.push('/about'),
                ),
                const Divider(height: 1, indent: 16),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy Policy'),
                  trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                  onTap: () => context.push('/privacy-policy'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 11, letterSpacing: 2, color: Colors.grey),
      ),
    );
  }
}
