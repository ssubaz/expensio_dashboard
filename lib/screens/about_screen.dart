import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.account_balance_wallet_outlined, size: 56),
            const SizedBox(height: 16),
            Text('Expensio Viewer', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            const Text('A read-only dashboard for your Expensio data.'),
            const SizedBox(height: 24),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version = snapshot.data?.version;
                if (version == null) return const SizedBox.shrink();
                return Text('Version $version');
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'Author: SUBASH S',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.code),
              title: const Text('GitHub'),
              subtitle: const Text('github.com/ssubaz'),
              onTap: () => _open(Uri.parse('https://github.com/ssubaz')),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.business_center_outlined),
              title: const Text('LinkedIn'),
              subtitle: const Text('linkedin.com/in/ssubaz'),
              onTap: () => _open(Uri.parse('https://linkedin.com/in/ssubaz')),
            ),
          ],
        ),
      ),
    );
  }
}
