import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/database_service.dart';
import 'scan_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;

  // The 3 main screens reachable from bottom nav
  final List<Widget> _tabs = const [
    _DashboardTab(),
    ScanScreen(),
    HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentTab,
        children: _tabs,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (index) => setState(() => _currentTab = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.radar), label: 'Scan'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
      ),
    );
  }
}

// Dashboard tab — now reads real stats from the database
class _DashboardTab extends StatefulWidget {
  const _DashboardTab();

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  int totalScans = 0;
  int threatsFound = 0;
  int networksSeen = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final sessions = await DatabaseService.getAllSessions();
    final allNetworks = await DatabaseService.getAllNetworks();
    final threats = await DatabaseService.getTotalThreatsCount();

    setState(() {
      totalScans = sessions.length;
      threatsFound = threats;
      networksSeen = allNetworks.length;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WiDefender')),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadStats,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Scan your surroundings for Wi-Fi threats',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: _statCard('Scans', totalScans.toString(), Icons.wifi_tethering)),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('Threats', threatsFound.toString(), Icons.warning_amber_rounded, color: AppColors.critical)),
                    const SizedBox(width: 12),
                    Expanded(child: _statCard('Networks', networksSeen.toString(), Icons.router_outlined)),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Switch to the Scan tab via the parent's bottom nav
                      final homeState = context.findAncestorStateOfType<_HomeScreenState>();
                      homeState?.setState(() => homeState._currentTab = 1);
                    },
                    icon: const Icon(Icons.radar),
                    label: const Text('Start Scan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: totalScans == 0
                      ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.wifi_off_rounded, size: 48, color: AppColors.textSecondary.withOpacity(0.4)),
                        const SizedBox(height: 12),
                        Text('No scans yet', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      ],
                    ),
                  )
                      : ListView(
                    children: [
                      Text(
                        'Pull down to refresh, or check History tab for all scans',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        children: [
          Icon(icon, color: color ?? AppColors.accent, size: 22),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}