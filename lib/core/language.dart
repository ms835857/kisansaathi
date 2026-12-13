import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LanguageState extends ChangeNotifier {
  bool isUrdu = false;

  void setUrdu(bool value) {
    isUrdu = value;
    notifyListeners();
  }
}

// Build listens for language changes. Tap handlers read the current language.
String tr(BuildContext context, String en, String ur, {bool listen = true}) =>
    Provider.of<LanguageState>(context, listen: listen).isUrdu ? ur : en;
