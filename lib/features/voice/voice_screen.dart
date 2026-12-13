import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/language.dart';
import '../../core/routes.dart';
import 'voice_config.dart';
import 'voice_panel.dart';

final _speech = SpeechToText();
_VoiceScreenState? _activeScreen;

typedef VoiceCommand = ({String route, String? arguments});

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key, this.quickLaunch = false});

  final bool quickLaunch;

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  VoicePhase _state = VoicePhase.idle;
  String _words = '';
  Timer? _deadline;

  @override
  void initState() {
    super.initState();
    if (!widget.quickLaunch) return;
    // Wait until the sheet is on screen before asking Android to listen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isCurrent) _listen(context.read<LanguageState>().isUrdu);
    });
  }

  bool get _isCurrent => mounted && ModalRoute.isCurrentOf(context) == true;

  @override
  void dispose() {
    _deadline?.cancel();
    if (identical(_activeScreen, this)) {
      _activeScreen = null;
      if (_state == VoicePhase.listening) unawaited(_speech.cancel());
    }
    super.dispose();
  }

  Future<void> _listen(bool urdu) async {
    setState(() {
      _state = VoicePhase.starting;
      _words = '';
    });
    // The plugin keeps the first initialization callbacks across screen visits.
    _activeScreen = this;
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (status == SpeechToText.doneStatus) _activeScreen?._finish();
        },
        onError: (error) => _activeScreen?._speechError(error.errorMsg),
      );
      if (!_isCurrent) return;
      if (!available) {
        _show(VoicePhase.unavailable);
        return;
      }

      final language = urdu ? 'ur' : 'en';
      // Android's reported list can omit network recognition languages.
      final locales = await _speech.locales().onError((_, _) => []);
      if (!_isCurrent) return;
      final supported = locales.where(
        (locale) =>
            locale.localeId.toLowerCase().split(RegExp('[-_]')).first ==
            language,
      );
      final preferred = supported.where(
        (locale) =>
            locale.localeId.toLowerCase().replaceAll('-', '_') ==
            '${language}_pk',
      );
      final localeId =
          (preferred.firstOrNull ?? supported.firstOrNull)?.localeId ??
          (urdu ? voiceUrduLocale : 'en_US');

      _show(VoicePhase.listening);
      _deadline = Timer(voiceResultTimeout, _finish);
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          listenFor: voiceListenFor,
          pauseFor: voicePauseFor,
          cancelOnError: true,
        ),
        onResult: (result) {
          if (!_isCurrent || _state != VoicePhase.listening) return;
          setState(() => _words = result.recognizedWords);
          if (result.finalResult) _finish();
        },
      );
    } on Exception {
      if (_isCurrent) _show(VoicePhase.unavailable);
    }
  }

  void _show(VoicePhase state) {
    if (state != VoicePhase.listening) _deadline?.cancel();
    setState(() => _state = state);
  }

  void _speechError(String error) {
    if (!_isCurrent || _state != VoicePhase.listening) return;
    _finish(
      errorState: switch (error) {
        'error_language_not_supported' ||
        'error_language_unavailable' => VoicePhase.localeMissing,
        'error_no_match' || 'error_speech_timeout' => VoicePhase.noMatch,
        _ => VoicePhase.unavailable,
      },
    );
  }

  Future<void> _finish({VoicePhase? errorState}) async {
    if (!_isCurrent || _state != VoicePhase.listening) return;
    final route = errorState == null ? voiceRouteFor(_words) : null;
    _show(VoicePhase.finishing);
    try {
      // Release the recognizer and its timers before another listen can start.
      await _speech.cancel();
    } on Exception {
      // The platform may have already closed the session.
    }
    if (!_isCurrent) return;
    _show(errorState ?? (route == null ? VoicePhase.noMatch : VoicePhase.idle));
    if (route != null) _open(route);
  }

  void _open(String route) {
    final arguments = route == Routes.cropGuide ? voiceWheatCrop : null;
    if (widget.quickLaunch) {
      Navigator.pop<VoiceCommand>(context, (
        route: route,
        arguments: arguments,
      ));
      return;
    }
    Navigator.pushNamed(context, route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    final urdu = context.watch<LanguageState>().isUrdu;
    return VoicePanel(
      phase: _state,
      words: _words,
      onStart: () => _listen(urdu),
      onStop: _speech.stop,
      onOpen: _open,
    );
  }
}
