import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PRIVACY POLICY')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          _LastUpdated('May 2025'),
          SizedBox(height: 24),

          _Highlight(
            icon: Icons.cloud_off,
            color: Color(0xFF4CAF50),
            title: 'Your photos never leave your device.',
            body:
                'LoreDump does NOT upload, transmit, store, or share your photos with any server, cloud service, or third party — ever. '
                'This app has no backend, no database, no cloud storage of its own. '
                'Your camera roll stays entirely on your device.',
          ),
          SizedBox(height: 16),

          _Highlight(
            icon: Icons.wifi_lock,
            color: Color(0xFFFF9800),
            title: 'The only network call: story generation.',
            body:
                'The one and only outbound request this app makes is to the Groq AI API '
                '(api.groq.com) to generate story text. '
                'What is sent: a compressed copy of the photo image, your selected story theme, and a system prompt. '
                'What is NOT sent: your name, location, device ID, contacts, or any personal metadata. '
                'Story text returned from Groq is stored locally on your device only.',
          ),
          SizedBox(height: 24),

          _Section('1. Data We Collect',
              'We collect nothing. LoreDump has no servers, no analytics, no crash reporting, '
              'no advertising SDKs, and no user accounts. There is nothing to collect.'),

          _Section('2. Photo Access',
              'LoreDump requests permission to read photos from your device gallery. '
              'This permission is used solely to display your photos within the app and to send them '
              'to Groq AI for story generation. Photos are read locally and are never written to '
              'any external location by this app.'),

          _Section('3. Third-Party Services',
              'The only third-party service used is Groq AI (groq.com) for story generation. '
              'When you generate a story, an image is transmitted to Groq\'s API over an encrypted HTTPS connection. '
              'Groq\'s own privacy policy governs how they handle API requests. '
              'We recommend reviewing it at groq.com/privacy.'),

          _Section('4. Local Storage',
              'All stories, settings, and preferences are stored locally on your device using '
              'Android\'s private app storage (SharedPreferences). Nothing is synced externally.'),

          _Section('5. Background Processing',
              'If you enable "Always On" mode, LoreDump runs a foreground service that '
              'periodically checks for new photos and generates stories. '
              'This service operates entirely on-device. No data is sent to any server '
              'other than the Groq API call for each story generation.'),

          _Section('6. Children\'s Privacy',
              'LoreDump is not directed at children under 13. '
              'We do not knowingly collect any information from children.'),

          _Section('7. Changes to This Policy',
              'We may update this policy occasionally. Any changes will be reflected '
              'in the app\'s Settings → About section with an updated date.'),

          _Section('8. Contact',
              'Questions? Open an issue at github.com/mr-vaibh/loredump'),

          SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _LastUpdated extends StatelessWidget {
  final String date;
  const _LastUpdated(this.date);

  @override
  Widget build(BuildContext context) {
    return Text('Last updated: $date',
        style: const TextStyle(color: Colors.grey, fontSize: 12));
  }
}

class _Highlight extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  const _Highlight({required this.icon, required this.color, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: color, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 6),
                Text(body,
                    style: const TextStyle(fontSize: 13, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 6),
          Text(body,
              style: const TextStyle(color: Color(0xFFB0A898), fontSize: 13, height: 1.6)),
        ],
      ),
    );
  }
}
