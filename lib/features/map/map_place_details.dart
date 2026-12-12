import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/language.dart';

Future<void> showMapPlaceDetails(
  BuildContext context,
  Map<String, Object?> place,
  LatLng? point,
) async {
  final phone = place['phone'] as String?;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final callFailure = tr(
        dialogContext,
        'Could not open the phone dialer.',
        'فون ڈائلر نہیں کھل سکا۔',
      );
      final directionsFailure = tr(
        dialogContext,
        'Could not open directions.',
        'راستہ نہیں کھل سکا۔',
      );

      Future<void> open(Uri uri, String failure) async {
        // Leave the map visible so the user can see any launch error.
        Navigator.of(dialogContext).pop();
        await openMapLink(context, uri, failure);
      }

      return AlertDialog(
        scrollable: true,
        title: Text(
          tr(
            dialogContext,
            place['nameEn'] as String,
            place['nameUr'] as String,
          ),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                dialogContext,
                place['addressEn'] as String,
                place['addressUr'] as String,
              ),
            ),
            if (phone != null) Text(phone, textDirection: TextDirection.ltr),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(tr(dialogContext, 'Close', 'بند کریں')),
          ),
          if (phone != null)
            OutlinedButton(
              onPressed: () =>
                  open(Uri(scheme: 'tel', path: phone), callFailure),
              child: Text(tr(dialogContext, 'Call', 'کال کریں')),
            ),
          if (point != null)
            FilledButton(
              onPressed: () => open(
                // Use a coordinate search so the maps app can select the destination.
                Uri(
                  scheme: 'geo',
                  path: '0,0',
                  query: 'q=${point.latitude},${point.longitude}',
                ),
                directionsFailure,
              ),
              child: Text(tr(dialogContext, 'Directions', 'راستہ دیکھیں')),
            ),
        ],
      );
    },
  );
}

Future<void> openMapLink(BuildContext context, Uri uri, String failure) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } on PlatformException {
    // Android can fail when no installed app handles the link.
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure)));
}
