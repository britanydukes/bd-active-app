import 'package:flutter/material.dart';
import '../../services/auth/auth_service.dart';
import '../nutrition/nutrition_page.dart';
import '../profile/profile_page.dart';
import '../programs/programs_page.dart';
import '../progress/progress_page.dart';
import '../workouts/workouts_page.dart';
import 'dashboard_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  final AuthService _authService = AuthService();
  int _selectedIndex = 0;

  void _goToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openDrawerPage(Widget page) {
    Navigator.pop(context); // closes drawer
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardPage(
        onLogWorkoutTap: () => _goToTab(1),
        onLogNutritionTap: () => _goToTab(2),
        onViewProgramsTap: () => _openPage(const ProgramsPage()),
      ),
      const WorkoutsPage(),
      const NutritionPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: _selectedIndex == 0
            ? Image.asset(
                'assets/images/logo.PNG',
                height: 50,
                fit: BoxFit.contain,
              )
            : Text(
                _selectedIndex == 1 ? 'Workouts' : 'Nutrition',
              ),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            children: [
              Column(
                children: [
                  Image.asset(
                    'assets/images/logo.PNG',
                    height: 60,
                  ),
                  const SizedBox(height: 12),
                  
                ],
              ),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.folder_open_outlined),
                title: const Text('Programs'),
                onTap: () => _openDrawerPage(const ProgramsPage()),
              ),
              ListTile(
                leading: const Icon(Icons.show_chart_outlined),
                title: const Text('Progress'),
                onTap: () => _openDrawerPage(const ProgressPage()),
              ),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profile'),
                onTap: () => _openDrawerPage(const ProfilePage()),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () async {
                  Navigator.pop(context);
                  await _authService.logout();
                },
              ),
            ],
          ),
        ),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Nutrition',
          ),
        ],
      ),
    );
  }
}