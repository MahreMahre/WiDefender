import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../models/threat_level.dart';
import '../services/threat_engine.dart';

class NetworkDetailScreen extends StatelessWidget {
  final AnalyzedNetwork network;

  const NetworkDetailScreen({super.key, required this.network});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Network Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Threat level hero section
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: network.threatLevel.color.withOpacity(0.15),
                        border: Border.all(color: network.threatLevel.color, width: 2),
                      ),
                      child: Icon(
                        _iconForThreat(network.threatLevel),
                        color: network.threatLevel.color,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      network.threatLevel.label,
                      style: TextStyle(
                        color: network.threatLevel.color,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Text(network.ssid, style: const TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),

              // Technical data table
              _sectionLabel('Technical Details'),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Column(
                  children: [
                    _dataRow('SSID', network.ssid),
                    _dataRow('BSSID (MAC)', network.bssid),
                    _dataRow('Signal Strength', '${network.signalDbm} dBm'),
                    _dataRow('Encryption', network.encryption, isLast: true),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Evil twin warning section
              if (network.isEvilTwin) ...[
                _sectionLabel('Evil Twin Detected'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.critical.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.critical, width: 0.5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_rounded, color: AppColors.critical, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Another network is broadcasting the same name (SSID) with a different MAC address. This is a classic evil twin attack pattern — an attacker may be impersonating this network to intercept your traffic.',
                          style: TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Plain-English explanation
              _sectionLabel('Why this rating?'),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Text(
                  _explanationFor(network),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
      ),
    );
  }

  Widget _dataRow(String label, String value, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  IconData _iconForThreat(ThreatLevel level) {
    switch (level) {
      case ThreatLevel.critical:
        return Icons.dangerous_outlined;
      case ThreatLevel.high:
        return Icons.warning_amber_rounded;
      case ThreatLevel.medium:
        return Icons.info_outline;
      case ThreatLevel.safe:
        return Icons.verified_user_outlined;
    }
  }

  // Plain-English explanation based on what triggered this threat level
  String _explanationFor(AnalyzedNetwork network) {
    if (network.isEvilTwin) {
      return 'This network shares a name with another nearby network but has a different hardware address. Attackers do this to trick devices into auto-connecting to a fake access point, allowing them to intercept traffic in what\'s called a man-in-the-middle attack.';
    }
    switch (network.encryption) {
      case 'Open':
        return 'This network has no encryption at all. Anyone within range can intercept data sent over it, including passwords and personal information, using freely available tools.';
      case 'WEP':
        return 'WEP encryption was broken over a decade ago. It can be cracked in minutes using widely available software, making it effectively no safer than an open network.';
      case 'WPA':
        return 'This network uses outdated WPA (TKIP) encryption, which has known vulnerabilities. It\'s significantly weaker than the current WPA2/WPA3 standards.';
      case 'WPA2':
        return 'This network uses WPA2 encryption, the current widely-adopted standard. No practical attacks exist against properly configured WPA2 networks.';
      case 'WPA3':
        return 'This network uses WPA3, the latest and most secure Wi-Fi encryption standard, offering forward secrecy and stronger protection than WPA2.';
      default:
        return 'Unable to determine the exact security configuration of this network.';
    }
  }
}