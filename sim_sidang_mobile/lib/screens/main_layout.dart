import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../core/api_service.dart';
import 'bimbingan_screen.dart';
import 'dosen_screen.dart';
import 'dashboard_screen.dart';
import 'schedule_screen.dart';
import 'submission_screen.dart';
import 'profile_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  int _dashboardRefreshKey = 0;

  String? _role;

  @override
  void initState() {
    super.initState();
    _muatRole();
  }

  Future<void> _muatRole() async {
    var role = 'mahasiswa';
    try {
      final res = await ApiService.getDashboard();
      role = res['data']?['user']?['role'] ?? role;
    } catch (_) {}
    if (mounted) setState(() => _role = role);
  }

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _refreshDashboard() {
    setState(() => _dashboardRefreshKey++);
  }

  @override
  Widget build(BuildContext context) {
    if (_role == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isDosen = _role == 'dosen';
    final pages = isDosen
        ? [const DosenScreen(), ProfileScreen(onPeriodUpdated: _refreshDashboard)]
        : [
      DashboardScreen(
        key: ValueKey<int>(_dashboardRefreshKey),
        onSwitchTab: _switchTab,
      ),
      const ScheduleScreen(),
      const SubmissionScreen(),
      ProfileScreen(onPeriodUpdated: _refreshDashboard),
      const BimbinganScreen(isDosen: false),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: AppTheme.border, width: 1),
          ),
        ),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: _switchTab,
              backgroundColor: Colors.white,
              elevation: 0,
              indicatorColor: AppTheme.primary50,
              destinations: [
                if (isDosen)
                  const NavigationDestination(icon: Icon(Icons.school), label: 'Bimbingan'),
                if (!isDosen) ...const [
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded, color: AppTheme.primary700),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_today_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded, color: AppTheme.primary700),
                  label: 'Jadwal',
                ),
                NavigationDestination(
                  icon: Icon(Icons.upload_file_outlined),
                  selectedIcon: Icon(Icons.upload_file_rounded, color: AppTheme.primary700),
                  label: 'Pengajuan',
                ),
                ],
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded, color: AppTheme.primary700),
                  label: 'Profil',
                ),
                if (!isDosen)
                  const NavigationDestination(icon: Icon(Icons.school), label: 'Bimbingan'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}