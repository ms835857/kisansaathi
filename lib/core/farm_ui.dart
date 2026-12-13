import 'package:flutter/material.dart';

import 'language.dart';
import 'routes.dart';

import 'farm_theme.dart';

export 'farm_theme.dart';

/// Keeps the diagram's spacing on forms without putting content behind the bar.
class FarmList extends StatelessWidget {
  const FarmList({
    super.key,
    required this.children,
    this.gap = 12,
    this.eager = false,
  });
  final List<Widget> children;
  final double gap;
  final bool eager;

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(20, 4, 20, 20);
    if (eager) {
      // Form validators need mounted fields even after they scroll off screen.
      return SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        ),
      );
    }
    return ListView.separated(
      padding: padding,
      itemCount: children.length,
      itemBuilder: (_, index) => children[index],
      separatorBuilder: (_, _) => SizedBox(height: gap),
    );
  }
}

class FarmNotice extends StatelessWidget {
  const FarmNotice(this.title, {super.key, this.detail, this.warning = false});
  final String title;
  final String? detail;
  final bool warning;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: warning ? wheat : leaf,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: warning ? ochre : forest),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            if (detail != null) Text(detail!),
          ],
        ),
      ),
    ),
  );
}

class SampleNotice extends StatelessWidget {
  const SampleNotice({super.key});
  @override
  Widget build(BuildContext context) =>
      FarmNotice(tr(context, 'Sample data', 'نمونہ ڈیٹا'), warning: true);
}

class FarmHeading extends StatelessWidget {
  const FarmHeading(this.title, {super.key, this.detail});
  final String title;
  final String? detail;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
      if (detail != null) Text(detail!, style: const TextStyle(color: muted)),
    ],
  );
}

class FarmNavigation extends StatelessWidget {
  const FarmNavigation(this.selected, {super.key});
  final int selected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selected,
    onDestinationSelected: (index) {
      if (index == selected) return;
      final navigator = Navigator.of(context);
      const routes = [Routes.home, Routes.fields, Routes.scan, Routes.store];
      if (selected == 0) {
        navigator.pushNamed(routes[index]);
      } else if (index == 0) {
        navigator.pushNamedAndRemoveUntil(Routes.home, (_) => false);
      } else {
        navigator.pushReplacementNamed(routes[index]);
      }
    },
    destinations: [
      NavigationDestination(
        icon: const Icon(Icons.home),
        label: tr(context, 'Home', 'مرکزی صفحہ'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.local_florist),
        label: tr(context, 'Fields', 'کھیت'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.center_focus_strong),
        label: tr(context, 'Scan', 'اسکین'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.storefront),
        label: tr(context, 'Store', 'دکان'),
      ),
    ],
  );
}
