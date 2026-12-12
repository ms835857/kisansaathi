import '../../core/routes.dart';

const voiceListenFor = Duration(seconds: 8);
const voicePauseFor = Duration(seconds: 3);
const voiceResultTimeout = Duration(seconds: 12);
const voiceWheatCrop = 'wheat';

const voiceKeywords = {
  Routes.weather: ['mausam', 'موسم', 'weather'],
  Routes.mandi: ['rate', 'mandi', 'ریٹ', 'منڈی'],
  Routes.cropGuide: ['gandum', 'گندم', 'wheat'],
  Routes.scan: ['scan', 'bimari', 'بیماری'],
  Routes.experts: ['doctor', 'mahir', 'ماہر'],
  Routes.map: ['dukan', 'دکان', 'shop'],
};

String? voiceRouteFor(String words) {
  // Compare complete words so "rate" does not match "separate".
  final spoken = words.toLowerCase().split(RegExp(r'[\s,،.!?؟؛;:]+'));
  for (final command in voiceKeywords.entries) {
    if (command.value.any(spoken.contains)) return command.key;
  }
  return null;
}
