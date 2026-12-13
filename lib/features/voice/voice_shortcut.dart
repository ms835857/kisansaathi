import 'package:flutter/material.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import 'voice_screen.dart';

class VoiceShortcutObserver extends NavigatorObserver {
  final state = ValueNotifier((visible: false, enabled: false));

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    // The initial route can change while the Navigator is still building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator == null || !topRoute.isCurrent) return;
      if (topRoute is PopupRoute) {
        // Leave the strip in place under a dialog, but disable its button.
        state.value = (visible: state.value.visible, enabled: false);
        return;
      }
      final available =
          topRoute is PageRoute &&
          topRoute.settings.name != Routes.login &&
          topRoute.settings.name != Routes.voice;
      state.value = (visible: available, enabled: available);
    });
  }
}

class VoiceShortcut extends StatefulWidget {
  const VoiceShortcut({super.key, required this.observer, required this.child});

  final VoiceShortcutObserver observer;
  final Widget child;

  @override
  State<VoiceShortcut> createState() => _VoiceShortcutState();
}

class _VoiceShortcutState extends State<VoiceShortcut> {
  bool _opening = false;

  Future<void> _open() async {
    final navigator = widget.observer.navigator;
    final overlay = navigator?.overlay;
    if (_opening || navigator == null || overlay == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _opening = true);
    try {
      ModalRoute<VoiceCommand>? sheet;
      final command = await showModalBottomSheet<VoiceCommand>(
        context: overlay.context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (context) {
          sheet = ModalRoute.of<VoiceCommand>(context);
          return const FractionallySizedBox(
            heightFactor: 0.8,
            child: VoiceScreen(quickLaunch: true),
          );
        },
      );
      // Wait for dismissal before opening another route or starting a new session.
      await sheet?.completed;
      if (mounted && navigator.mounted && command != null) {
        navigator.pushNamed(command.route, arguments: command.arguments);
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.observer.state,
      builder: (context, state, child) {
        // Keep the Navigator in the same tree position when the strip hides.
        return Column(
          children: [
            if (state.visible)
              Material(
                color: Theme.of(context).colorScheme.surfaceContainer,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton.icon(
                        onPressed: state.enabled && !_opening ? _open : null,
                        icon: const Icon(Icons.mic),
                        label: Text(tr(context, 'Voice', 'آواز')),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              key: const ValueKey('voice-shortcut-navigator'),
              child: MediaQuery.removePadding(
                context: context,
                removeTop: state.visible,
                child: child!,
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}
