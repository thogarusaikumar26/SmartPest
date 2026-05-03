import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLang = 'en';

  String get currentLang => _currentLang;

  LanguageProvider() {
    loadSavedLanguage();
  }

  void setLocale(String lang) async {
    _currentLang = lang;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    prefs.setString('language', lang);
  }

  void loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLang = prefs.getString('language') ?? 'en';
    notifyListeners();
  }
}