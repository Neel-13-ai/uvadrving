import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uva_admin_app/core/constants/app_colors.dart';
import 'package:uva_admin_app/core/widgets/confirmation_dialog.dart';
import 'package:uva_admin_app/features/auth/providers/auth_provider.dart';
import 'package:uva_admin_app/features/gallery/presentation/gallery_tab.dart';
import 'package:uva_admin_app/features/pricing/presentation/pricing_tab.dart';
import 'package:uva_admin_app/features/students/presentation/students_tab.dart';
import 'dashboard_overview_tab.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // Cache screen instances to preserve element state, scroll positions, and hot reload consistency
    _screens = [
      DashboardOverviewTab(
        onNavigateTab: _onTabSelected,
        onLogout: _handleLogout,
      ),
      PricingTab(onLogout: _handleLogout),
      GalleryTab(onLogout: _handleLogout),
      StudentsTab(onLogout: _handleLogout),
    ];
  }

  void _onTabSelected(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _handleBackPress() async {
    // If on a secondary tab, return to Dashboard first
    if (_currentIndex != 0) {
      setState(() {
        _currentIndex = 0;
      });
      return;
    }

    // If on Dashboard, ask for confirmation before exiting
    final shouldExit = await ConfirmationDialog.show(
      context: context,
      title: 'Exit App',
      message: 'Are you sure you want to exit UVA Admin?',
      confirmText: 'Exit',
      cancelText: 'Cancel',
      isDestructive: false,
    );

    if (shouldExit && mounted) {
      SystemNavigator.pop();
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Sign Out',
      message: 'Are you sure you want to end your administrative session?',
      confirmText: 'Sign Out',
      isDestructive: false,
    );

    if (confirmed) {
      await ref.read(authStateProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(
                Icons.dashboard_rounded,
                color: AppColors.primary,
              ),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.attach_money_outlined),
              selectedIcon: Icon(
                Icons.attach_money_rounded,
                color: AppColors.primary,
              ),
              label: 'Pricing',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_library_outlined),
              selectedIcon: Icon(
                Icons.photo_library_rounded,
                color: AppColors.primary,
              ),
              label: 'Gallery',
            ),
            NavigationDestination(
              icon: Icon(Icons.school_outlined),
              selectedIcon: Icon(
                Icons.school_rounded,
                color: AppColors.primary,
              ),
              label: 'Students',
            ),
          ],
        ),
      ),
    );
  }
}
