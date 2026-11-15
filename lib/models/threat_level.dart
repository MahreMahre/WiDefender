import 'package:flutter/material.dart';
import '../constants/colors.dart';

// Central place for threat level logic — used across scan engine and UI
enum ThreatLevel { critical, high, medium, safe }

extension ThreatLevelExtension on ThreatLevel {
  // Display label shown in UI badges
  String get label {
    switch (this) {
      case ThreatLevel.critical:
        return 'CRITICAL';
      case ThreatLevel.high:
        return 'HIGH';
      case ThreatLevel.medium:
        return 'MEDIUM';
      case ThreatLevel.safe:
        return 'SAFE';
    }
  }

  // Color used for badges, markers, and indicators
  Color get color {
    switch (this) {
      case ThreatLevel.critical:
        return AppColors.critical;
      case ThreatLevel.high:
        return AppColors.high;
      case ThreatLevel.medium:
        return AppColors.medium;
      case ThreatLevel.safe:
        return AppColors.safe;
    }
  }

  // Convert a string from the database back into a ThreatLevel
  static ThreatLevel fromString(String value) {
    switch (value) {
      case 'critical':
        return ThreatLevel.critical;
      case 'high':
        return ThreatLevel.high;
      case 'medium':
        return ThreatLevel.medium;
      default:
        return ThreatLevel.safe;
    }
  }

  // Convert ThreatLevel back to string for database storage
  String toStorageString() {
    return name; // enum's built-in name property: "critical", "high", etc.
  }
}