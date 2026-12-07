import 'package:flutter/material.dart';
import '../../core/placeholder_screen.dart';

Future<void> initOffline() async {}

class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen('Offline', 'آف لائن');
}
