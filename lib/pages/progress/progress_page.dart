import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/app_data_provider.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  String _latestWorkoutDate(List<Map<String, String>> workouts) {
    if (workouts.isEmpty) return 'No workouts logged';
    return workouts.last['date'] ?? 'No date';
  }

  String _latestMealDate(List<Map<String, String>> meals) {
    if (meals.isEmpty) return 'No meals logged';
    return meals.last['date'] ?? 'No date';
  }

  @override
  Widget build(BuildContext context) {
    final appData = Provider.of<AppDataProvider>(context);
    final workouts = appData.workouts;
    final meals = appData.meals;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Progress',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Track your consistency and activity over time.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _ProgressCard(
                    title: 'Workouts Logged',
                    value: appData.workoutCount.toString(),
                    icon: Icons.fitness_center,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProgressCard(
                    title: 'Meals Logged',
                    value: appData.mealCount.toString(),
                    icon: Icons.restaurant_menu,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ProgressCard(
                    title: 'Calories Consumed',
                    value: appData.totalMealCalories.toString(),
                    icon: Icons.local_fire_department_outlined,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ProgressCard(
                    title: 'Programs Available',
                    value: appData.totalPrograms.toString(),
                    icon: Icons.folder_open_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Latest Activity',
              style: GoogleFonts.oswald(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 14),
            _ProgressInfoTile(
              icon: Icons.calendar_today_outlined,
              label: 'Latest Workout Date',
              value: _latestWorkoutDate(workouts),
            ),
            _ProgressInfoTile(
              icon: Icons.fastfood_outlined,
              label: 'Latest Meal Date',
              value: _latestMealDate(meals),
            ),
            _ProgressInfoTile(
              icon: Icons.show_chart_outlined,
              label: 'Workout Entries',
              value: '${appData.workoutCount} total entries',
            ),
            _ProgressInfoTile(
              icon: Icons.bar_chart_outlined,
              label: 'Nutrition Entries',
              value: '${appData.mealCount} total entries',
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _ProgressCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E5E5)),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.black, size: 22),
          const SizedBox(height: 14),
          Text(
            value,
            style: GoogleFonts.oswald(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProgressInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E5E5)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}