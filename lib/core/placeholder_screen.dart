import 'package:flutter/material.dart';

import 'language.dart';

class PlaceholderScreen extends StatelessWidget {
  final String titleEn;
  final String titleUr;

  const PlaceholderScreen(this.titleEn, this.titleUr, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, titleEn, titleUr))),
      body: Center(
        child: Text(tr(
          context,
          'Sample screen. Feature coming soon.',
          'نمونہ اسکرین۔ فیچر جلد آئے گا۔',
        )),
      ),
    );
  }
}
