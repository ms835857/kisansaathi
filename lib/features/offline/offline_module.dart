import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/farm_ui.dart';
import '../../core/language.dart';

Future<void> initOffline() async {}

class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  // Build once so changing locale does not restart network monitoring.
  late final _states = connectionStates();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _states,
    builder: (_, snapshot) => isOffline(snapshot.data)
        ? FarmNotice(
            tr(context, 'Offline mode', 'آف لائن موڈ'),
            detail: tr(
              context,
              'Saved information is available.',
              'محفوظ معلومات دستیاب ہیں۔',
            ),
            warning: true,
          )
        : const SizedBox.shrink(),
  );
}

Stream<List<ConnectivityResult>> connectionStates() async* {
  try {
    final connectivity = Connectivity();
    yield await connectivity.checkConnectivity();
    yield* connectivity.onConnectivityChanged;
  } on MissingPluginException {
    // Widget tests and hosts without Android have no status.
  } on PlatformException {
    // A failed check does not establish that the phone is offline.
  }
}

bool isOffline(List<ConnectivityResult>? connection) =>
    connection?.contains(ConnectivityResult.none) == true;
