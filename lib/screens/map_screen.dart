import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../constants/colors.dart';
import '../models/threat_level.dart';
import '../services/threat_engine.dart';
import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  // Pass in the analyzed networks from a completed scan
  final List<AnalyzedNetwork> networks;
  // Pass in the GPS coordinates where the scan happened
  final double scanLat;
  final double scanLng;

  const MapScreen({
    super.key,
    required this.networks,
    required this.scanLat,
    required this.scanLng,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // Filter state — which threat levels are currently visible
  Set<ThreatLevel> visibleLevels = ThreatLevel.values.toSet();

  AnalyzedNetwork? selectedNetwork;

  @override
  Widget build(BuildContext context) {
    final center = LatLng(widget.scanLat, widget.scanLng);
    final visibleNetworks = widget.networks
        .where((n) => visibleLevels.contains(n.threatLevel))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Threat Map')),
      body: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: center,
              initialZoom: 17,
            ),
            children: [
              // OpenStreetMap tile layer — no API key needed
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.wifi_threat_map',
              ),
              // Your current location marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.accent,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                  // One marker per detected network, color-coded by threat level
                  ...visibleNetworks.map((network) {
                    // Slight random-ish offset so markers don't all stack on one point
                    final offset = network.bssid.hashCode % 100 / 100000;
                    return Marker(
                      point: LatLng(
                        widget.scanLat + offset,
                        widget.scanLng + (network.bssid.hashCode % 50 / 100000),
                      ),
                      width: 36,
                      height: 36,
                      child: GestureDetector(
                        onTap: () => setState(() => selectedNetwork = network),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: network.threatLevel.color,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.wifi, color: Colors.white, size: 16),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // Filter chips — top of screen, floating over the map
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ThreatLevel.values.map((level) {
                  final isActive = visibleLevels.contains(level);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(level.label, style: const TextStyle(fontSize: 11)),
                      selected: isActive,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            visibleLevels.add(level);
                          } else {
                            visibleLevels.remove(level);
                          }
                        });
                      },
                      selectedColor: level.color.withOpacity(0.3),
                      checkmarkColor: level.color,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(color: level.color.withOpacity(0.5)),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Bottom sheet — shown when a marker is tapped
          if (selectedNetwork != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _networkBottomSheet(selectedNetwork!),
            ),
        ],
      ),
    );
  }

  Widget _networkBottomSheet(AnalyzedNetwork network) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  network.ssid,
                  style: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                onPressed: () => setState(() => selectedNetwork = null),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${network.encryption} · ${network.signalDbm} dBm',
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: network.threatLevel.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              network.threatLevel.label,
              style: TextStyle(color: network.threatLevel.color, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}