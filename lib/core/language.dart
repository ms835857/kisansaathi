import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LanguageState extends ChangeNotifier {
  bool isUrdu = false;

  void setUrdu(bool value) {
    isUrdu = value;
    notifyListeners();
  }
}

// Use inside build so the widget updates when the language changes.
String tr(BuildContext context, String en, String ur) =>
    context.watch<LanguageState>().isUrdu ? ur : en;
