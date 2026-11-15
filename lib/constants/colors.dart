import 'package:flutter/material.dart';

// App-wide color palette — dark security-tool aesthetic
class AppColors {
  // Backgrounds
  static const Color background = Color.fromARGB(255, 73, 88, 109);
  static const Color surface = Color(0xFF161B22);
  static const Color surfaceLight = Color(0xFF21262D);

  // Text
  static const Color textPrimary = Color(0xFFE6EDF3);
  static const Color textSecondary = Color(0xFF8B949E);

  // Threat level colors
  static const Color critical = Color(0xFFE24B4A); // open networks, evil twins
  static const Color high = Color(0xFFEF9F27);      // WEP, hidden SSID
  static const Color medium = Color(0xFFF2C744);    // WPA (TKIP)
  static const Color safe = Color(0xFF3FB950);      // WPA2/WPA3

  // Accent
  static const Color accent = Color(0xFF58A6FF);
  static const Color border = Color(0xFF30363D);
}