import '../../core/routes.dart';

const voiceListenFor = Duration(seconds: 8);
const voicePauseFor = Duration(seconds: 3);
const voiceResultTimeout = Duration(seconds: 12);
const voiceUrduLocale = 'ur_PK';
const voiceWheatCrop = 'wheat';

const voiceKeywords = {
  Routes.weather: ['mausam', 'موسم', 'weather'],
  Routes.mandi: ['rate', 'rates', 'mandi', 'ریٹ', 'منڈی', 'نرخ'],
  Routes.cropGuide: ['gandum', 'گندم', 'wheat'],
  Routes.scan: ['scan', 'bimari', 'بیماری', 'اسکین', 'سکین', 'جانچ'],
  Routes.experts: ['doctor', 'mahir', 'ماہر', 'ماہرین', 'ڈاکٹر'],
  Routes.map: ['dukan', 'دکان', 'دکانیں', 'shop', 'نقشہ'],
};

String? voiceRouteFor(String words) {
  // Compare complete words so "rate" does not match "separate".
  final normalized = words
      .toLowerCase()
      .replaceAll(RegExp(r'[\u064b-\u065f\u0640]'), '')
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک');
  final spoken = normalized.split(RegExp(r'[\s,،.!?؟؛;:]+'));
  for (final command in voiceKeywords.entries) {
    if (command.value.any(spoken.contains)) return command.key;
  }
  return null;
}
