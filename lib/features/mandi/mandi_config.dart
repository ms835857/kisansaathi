const String mandiRatesAssetPath = 'assets/mandi/rates.json';
const String mandiUnitEn = 'PKR per 40 kg';
const String mandiUnitUr = 'روپے فی 40 کلوگرام';

// Supported crops and cities live in one map so dropdowns and voice arguments match.
const Map<String, (String en, String ur)> mandiCrops = {
  'wheat': ('Wheat', 'گندم'),
  'tomato': ('Tomato', 'ٹماٹر'),
  'potato': ('Potato', 'آلو'),
  'corn': ('Corn', 'مکئی'),
};

const Map<String, (String en, String ur)> mandiCities = {
  'Islamabad': ('Islamabad', 'اسلام آباد'),
  'Lahore': ('Lahore', 'لاہور'),
  'Multan': ('Multan', 'ملتان'),
};
