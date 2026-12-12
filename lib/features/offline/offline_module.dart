import 'package:flutter/material.dart';

import 'offline_banner.dart';

export 'offline_banner.dart';

Future<void> initOffline() async {}

// Exported screen wrapper in case navigation ever opens the offline view directly.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: SafeArea(child: OfflineBanner()),
  );
}
