import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/language.dart';
import 'map_directions.dart';

Future<void> showMapPlaceDetails(
  BuildContext context,
  Map<String, Object?> place,
  LatLng? point,
) async {
  final phone = place['phone'] as String?;
  final name = tr(
    context,
    place['nameEn'] as String,
    place['nameUr'] as String,
    listen: false,
  );
  final source = Uri.tryParse(place['sourceUrl'] as String? ?? '');
  final String? action = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            place['type'] == 'expert'
                ? tr(
                    context,
                    'Agricultural advice office',
                    'زرعی مشورے کا دفتر',
                  )
                : tr(
                    context,
                    'Farm and garden supplies',
                    'زرعی اور باغبانی کا سامان',
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(tr(context, 'Address', 'پتہ')),
            subtitle: Text(
              tr(
                context,
                place['addressEn'] as String,
                place['addressUr'] as String,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              final address = tr(
                context,
                place['addressEn'] as String,
                place['addressUr'] as String,
                listen: false,
              );
              await Clipboard.setData(ClipboardData(text: address));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tr(
                      context,
                      'Address copied.',
                      'پتہ نقل ہو گیا۔',
                      listen: false,
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.copy),
            label: Text(tr(context, 'Copy address', 'پتہ نقل کریں')),
          ),
          if (phone != null)
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(
                tr(context, 'Published phone number', 'درج شدہ فون نمبر'),
              ),
              subtitle: Text(phone, textDirection: TextDirection.ltr),
              onTap: () => Navigator.pop(sheetContext, 'call'),
            ),
          if (place['servicesEn'] case final String services)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(
                tr(context, 'About this place', 'اس مقام کے بارے میں'),
              ),
              subtitle: Text(
                tr(context, services, place['servicesUr'] as String),
              ),
            ),
          if (point == null)
            ListTile(
              leading: const Icon(Icons.wrong_location_outlined),
              title: Text(
                tr(context, 'Map pin unavailable', 'نقشے پر مقام دستیاب نہیں'),
              ),
              subtitle: Text(
                tr(
                  context,
                  'Use the address or contact the listing.',
                  'پتہ استعمال کریں یا درج شدہ نمبر پر رابطہ کریں۔',
                ),
              ),
            ),
          if (point != null)
            FilledButton.icon(
              onPressed: () => Navigator.pop(sheetContext, 'route'),
              icon: const Icon(Icons.directions_car),
              label: Text(
                tr(context, 'Show driving route', 'گاڑی کا راستہ دکھائیں'),
              ),
            ),
          if (source?.scheme == 'https')
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(sheetContext, 'source'),
              icon: const Icon(Icons.public),
              label: Text(
                tr(
                  context,
                  'View shop or office listing',
                  'دکان یا دفتر کی فہرست دیکھیں',
                ),
              ),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  if (action == 'route' && point != null) {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ShopDirections(point: point, name: name),
      ),
    );
  } else if (action == 'call' && phone != null) {
    await openMapLink(
      context,
      Uri(scheme: 'tel', path: phone),
      tr(
        context,
        'Could not open the phone dialer.',
        'فون ڈائلر نہیں کھل سکا۔',
        listen: false,
      ),
    );
  } else if (action == 'source' && source != null) {
    await openMapLink(
      context,
      source,
      tr(
        context,
        'Could not open the listing.',
        'فہرست نہیں کھل سکی۔',
        listen: false,
      ),
    );
  }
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
