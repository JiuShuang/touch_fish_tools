import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  double _opacity = 0.8;
  double _fontSize = 16.0;
  Color _backgroundColor = Colors.white;
  bool _isDarkMode = false;

  // Auto scroll settings
  bool _isAutoScrollEnabled = false;
  double _autoScrollSpeed = 2.0; // Pixels per second
  bool _isBossMode = false;

  double get opacity => _opacity;
  double get fontSize => _fontSize;
  Color get backgroundColor => _backgroundColor;
  bool get isDarkMode => _isDarkMode;
  bool get isAutoScrollEnabled => _isAutoScrollEnabled;
  double get autoScrollSpeed => _autoScrollSpeed;
  bool get isBossMode => _isBossMode;

  AppSettings() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _opacity = prefs.getDouble('opacity') ?? 0.8;
    _fontSize = prefs.getDouble('fontSize') ?? 16.0;
    _backgroundColor = Color(
      prefs.getInt('backgroundColor') ?? Colors.white.value,
    );
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _isAutoScrollEnabled = prefs.getBool('isAutoScrollEnabled') ?? false;
    _autoScrollSpeed =
        prefs.getDouble('autoScrollSpeed') ??
        20.0; // Higher default for better experience
    notifyListeners();
  }

  Future<void> setOpacity(double value) async {
    _opacity = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('opacity', value);
    notifyListeners();
  }

  Future<void> setFontSize(double value) async {
    _fontSize = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', value);
    notifyListeners();
  }

  Future<void> setBackgroundColor(Color color) async {
    _backgroundColor = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('backgroundColor', color.value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    notifyListeners();
  }

  Future<void> setAutoScrollEnabled(bool value) async {
    _isAutoScrollEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAutoScrollEnabled', value);
    notifyListeners();
  }

  Future<void> setAutoScrollSpeed(double value) async {
    _autoScrollSpeed = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('autoScrollSpeed', value);
    notifyListeners();
  }

  void setBossMode(bool value) {
    _isBossMode = value;
    notifyListeners();
  }
}
