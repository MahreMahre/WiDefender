import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../models/threat_level.dart';
import '../services/threat_engine.dart';
import '../services/wifi_scanner.dart';
import '../services/location_service.dart';
import 'map_screen.dart';
import '../models/scan_session.dart';
import '../models/wifi_network.dart';
import '../services/database_service.dart';
import 'network_detail_screen.dart';
import '../services/report_service.dart';
import 'package:share_plus/share_plus.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  bool isScanning = false;
  bool hasScanned = false;
  String? errorMessage;
  List<AnalyzedNetwork> results = [];

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _runScan() async {
    setState(() {
      isScanning = true;
      hasScanned = false;
      errorMessage = null;
      results = [];
    });

    try {
      final position = await LocationService.getCurrentLocation();
      if (position == null) {
        throw Exception('Location permission is required to scan');
      }

      final rawNetworks = await WifiScannerService.scan();
      final analyzed = ThreatEngine.analyze(rawNetworks);

      final threatsFound = analyzed.where((n) => n.threatLevel != ThreatLevel.safe).length;
      final sessionId = await DatabaseService.insertSession(
        ScanSession(
          timestamp: DateTime.now().toIso8601String(),
          latitude: position.latitude,
          longitude: position.longitude,
          totalFound: analyzed.length,
          threatsFound: threatsFound,
        ),
      );

      final networksToSave = analyzed.map((network) {
        return WifiNetwork(
          sessionId: sessionId,
          ssid: network.ssid,
          bssid: network.bssid,
          signalDbm: network.signalDbm,
          encryption: network.encryption,
          threatLevel: network.threatLevel.toStorageString(),
          isEvilTwin: network.isEvilTwin,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }).toList();
      await DatabaseService.insertNetworks(networksToSave);

      setState(() {
        results = analyzed;
        isScanning = false;
        hasScanned = true;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        isScanning = false;
      });
    }
  }

  bool get _hasEvilTwin => results.any((n) => n.isEvilTwin);
  int get _threatCount => results.where((n) => n.threatLevel != ThreatLevel.safe).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Scan')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isScanning) _buildPulseRings(),
                        Icon(
                          isScanning ? Icons.wifi_tethering : Icons.wifi,
                          size: 56,
                          color: AppColors.accent,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.critical, fontSize: 13),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isScanning ? null : _runScan,
                      child: Text(isScanning ? 'Scanning...' : 'Start Scan'),
                    ),
                  ),
                ],
              ),
            ),

            if (_hasEvilTwin)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.critical.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.critical, width: 0.5),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_rounded, color: AppColors.critical, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Evil twin detected — duplicate network name found',
                        style: TextStyle(color: AppColors.critical, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 12),

            Expanded(
              child: hasScanned
                  ? ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: results.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _networkTile(results[index]),
              )
                  : Center(
                child: Text(
                  isScanning ? 'Scanning nearby networks...' : 'Press Start Scan to begin',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
            ),

            if (hasScanned)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text('${results.length} networks', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        Text('$_threatCount threats', style: TextStyle(color: AppColors.critical, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final position = await LocationService.getCurrentLocation();
                          if (position == null || !mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MapScreen(
                                networks: results,
                                scanLat: position.latitude,
                                scanLng: position.longitude,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_outlined, size: 18),
                        label: const Text('View on Map'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final position = await LocationService.getCurrentLocation();
                          if (position == null || !mounted) return;
                          final file = await ReportService.generateReport(
                            networks: results,
                            scanTime: DateTime.now(),
                            latitude: position.latitude,
                            longitude: position.longitude,
                          );
                          await Share.shareXFiles([XFile(file.path)], text: 'Wi-Fi Threat Report');
                        },
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                        label: const Text('Export PDF Report'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPulseRings() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: List.generate(3, (i) {
            final delay = i * 0.33;
            final progress = (_pulseController.value + delay) % 1.0;
            return Opacity(
              opacity: (1 - progress).clamp(0.0, 1.0),
              child: Container(
                width: 60 + (progress * 80),
                height: 60 + (progress * 80),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 1.5),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _networkTile(AnalyzedNetwork network) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NetworkDetailScreen(network: network)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: network.isEvilTwin ? AppColors.critical : AppColors.border,
            width: network.isEvilTwin ? 1 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.wifi, color: network.threatLevel.color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(network.ssid, style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    '${network.encryption} · ${network.signalDbm} dBm',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                  ),
                ],
              ),
            ),
            _threatBadge(network.threatLevel),
          ],
        ),
      ),
    );
  }

  Widget _threatBadge(ThreatLevel level) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: level.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        level.label,
        style: TextStyle(color: level.color, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}