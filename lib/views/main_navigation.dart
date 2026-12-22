import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'workout/workout_list_screen.dart';
import 'analytics/analytics_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;
  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  void _onTabSelected(int index) {
    if (index >= 0 && index < _screens.length) {
      setState(() => _currentIndex = index);
    }
  }

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, 2);
    _screens = [
      DashboardScreen(onTabSelected: _onTabSelected),
      const WorkoutListScreen(),
      const AnalyticsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.surfaceContainerLow.withValues(alpha: 0.95)
              : AppTheme.lightSurface.withValues(alpha: 0.95),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: isDark ? AppTheme.primaryVolt : AppTheme.primaryLight,
              unselectedItemColor: isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              selectedLabelStyle: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
              unselectedLabelStyle: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
              ),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined, size: 24),
                  activeIcon: Icon(Icons.grid_view_rounded, size: 24),
                  label: 'DASHBOARD',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle_outline_rounded, size: 24),
                  activeIcon: Icon(Icons.add_circle_rounded, size: 24),
                  label: 'LOG',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.insights_outlined, size: 24),
                  activeIcon: Icon(Icons.insights_rounded, size: 24),
                  label: 'INSIGHTS',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
