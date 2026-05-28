import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/widgets/logo.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ABOUT')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                const LoreDumpLogo(size: 88),
                const SizedBox(height: 16),
                const Text('LoreDump',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(
                  _version.isNotEmpty ? 'Version $_version' : '',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'AI Photo Storyteller',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 36),
          _InfoCard(
            children: [
              const _Row(icon: Icons.auto_stories, label: 'What it does',
                  value: 'Generates dramatic, unhinged, deeply personal short-form stories for your photos using AI.'),
              const Divider(height: 1),
              const _Row(icon: Icons.person_outline, label: 'Author', value: 'Vaibhav Shukla'),
              const Divider(height: 1),
              _Row(
                icon: Icons.code,
                label: 'Source code',
                value: 'github.com/mr-vaibh/loredump',
                onTap: () => launchUrl(
                Uri.parse('https://github.com/mr-vaibh/loredump'),
                mode: LaunchMode.externalApplication,
              ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoCard(
            children: [
              const _Row(icon: Icons.cloud_off, label: 'No servers',
                  value: 'This app has no backend of its own. Your photos never leave your device.'),
              const Divider(height: 1),
              const _Row(icon: Icons.lock_outline, label: 'Private by design',
                  value: 'The only network request made is to Groq AI to generate story text. No photos are uploaded anywhere else.'),
              const Divider(height: 1),
              const _Row(icon: Icons.storage, label: 'Local storage only',
                  value: 'All stories are stored on-device in your app\'s private storage.'),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push('/privacy-policy'),
            child: const Text('Privacy Policy'),
          ),
          const SizedBox(height: 32),
          const Center(
            child: Text('Made with chaos and questionable life choices.',
                style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: children),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;
  const _Row({required this.icon, required this.label, required this.value, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(fontSize: 11, letterSpacing: 1, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: TextStyle(
                        fontSize: 13,
                        color: onTap != null
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      )),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.open_in_new, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
