import 'package:flutter/material.dart';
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
  ConsumerState<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _currentIndex = 0;

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Sign Out',
      message: 'Are you sure you want to end your administrative session?',
      confirmText: 'Sign Out',
      isDestructive: true,
    );

    if (confirmed) {
      await ref.read(authStateProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardOverviewTab(onNavigateTab: _onTabSelected),
      const PricingTab(),
      const GalleryTab(),
      const StudentsTab(),
    ];

    return Scaffold(
      drawer: _buildAppDrawer(),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.attach_money_outlined),
            selectedIcon: Icon(Icons.attach_money_rounded, color: AppColors.primary),
            label: 'Pricing',
          ),
          NavigationDestination(
            icon: Icon(Icons.photo_library_outlined),
            selectedIcon: Icon(Icons.photo_library_rounded, color: AppColors.primary),
            label: 'Gallery',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school_rounded, color: AppColors.primary),
            label: 'Students',
          ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer() {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                (user?.fullName ?? user?.userName ?? 'A')[0].toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
            accountName: Text(
              user?.fullName ?? user?.userName ?? 'Admin',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(
              '@${user?.userName ?? 'admin'} â€¢ Administrator',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Dashboard Overview'),
            selected: _currentIndex == 0,
            onTap: () {
              Navigator.of(context).pop();
              _onTabSelected(0);
            },
          ),
          ListTile(
            leading: const Icon(Icons.attach_money_outlined),
            title: const Text('Course Pricing'),
            selected: _currentIndex == 1,
            onTap: () {
              Navigator.of(context).pop();
              _onTabSelected(1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Photo Gallery'),
            selected: _currentIndex == 2,
            onTap: () {
              Navigator.of(context).pop();
              _onTabSelected(2);
            },
          ),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Students & Testimonials'),
            selected: _currentIndex == 3,
            onTap: () {
              Navigator.of(context).pop();
              _onTabSelected(3);
            },
          ),
          const Divider(),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: AppColors.error),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold),
            ),
            onTap: () {
              Navigator.of(context).pop();
              _handleLogout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
