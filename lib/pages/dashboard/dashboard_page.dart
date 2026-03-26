import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth/user_profile_service.dart';

class DashboardPage extends StatelessWidget {
  final VoidCallback onLogWorkoutTap;
  final VoidCallback onLogNutritionTap;
  final VoidCallback onViewProgramsTap;

  const DashboardPage({
    super.key,
    required this.onLogWorkoutTap,
    required this.onLogNutritionTap,
    required this.onViewProgramsTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final profileService = UserProfileService();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StreamBuilder(
              stream: profileService.getUserProfile(user!.uid),
              builder: (context, snapshot) {
                final data =
                    snapshot.data?.data() as Map<String, dynamic>? ?? {};
                final firstName = data['firstName'] ?? 'User';
                final avatar = data['avatar'] ?? '';

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hey $firstName 👋',
                          style: GoogleFonts.oswald(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Let’s build consistency today.',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.black,
                      backgroundImage:
                          avatar.isNotEmpty ? AssetImage(avatar) : null,
                      child: avatar.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 26,
                            )
                          : null,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _FirestoreWorkoutCard(userId: user.uid),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _FirestoreCaloriesCard(userId: user.uid),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FirestoreMealsCard(userId: user.uid),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: _StatCard(
                    title: 'Programs',
                    value: '3',
                    subtitle: 'Available',
                    icon: Icons.folder_open_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(
              'Quick Actions',
              style: GoogleFonts.oswald(
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            _ActionCard(
              title: 'Log Workout',
              subtitle: 'Track your training session for the day',
              icon: Icons.add_chart,
              onTap: onLogWorkoutTap,
            ),
            const SizedBox(height: 12),
            _ActionCard(
              title: 'Log Nutrition',
              subtitle: 'Record meals and monitor your intake',
              icon: Icons.note_alt_outlined,
              onTap: onLogNutritionTap,
            ),
            const SizedBox(height: 12),
            _ActionCard(
              title: 'View Programs',
              subtitle: 'Access your assigned workout programs',
              icon: Icons.folder_copy_outlined,
              onTap: onViewProgramsTap,
            ),
            const SizedBox(height: 28),
            Text(
              'Recent Activity',
              style: GoogleFonts.oswald(
                fontSize: 22,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            _RecentWorkoutActivity(userId: user.uid),
            const SizedBox(height: 10),
            _RecentMealActivity(userId: user.uid),
          ],
        ),
      ),
    );
  }
}

class _FirestoreWorkoutCard extends StatelessWidget {
  final String userId;

  const _FirestoreWorkoutCard({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('workouts')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        String value = '0';
        if (snapshot.hasData) {
          value = snapshot.data!.docs.length.toString();
        }

        return _StatCard(
          title: 'Workouts',
          value: value,
          subtitle: 'Logged',
          icon: Icons.fitness_center,
        );
      },
    );
  }
}

class _FirestoreMealsCard extends StatelessWidget {
  final String userId;

  const _FirestoreMealsCard({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('meals')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        String value = '0';
        if (snapshot.hasData) {
          value = snapshot.data!.docs.length.toString();
        }

        return _StatCard(
          title: 'Meals',
          value: value,
          subtitle: 'Logged',
          icon: Icons.restaurant_menu,
        );
      },
    );
  }
}

class _FirestoreCaloriesCard extends StatelessWidget {
  final String userId;

  const _FirestoreCaloriesCard({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('meals')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        int totalCalories = 0;

        if (snapshot.hasData) {
          for (final doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            totalCalories +=
                int.tryParse(data['calories']?.toString() ?? '0') ?? 0;
          }
        }

        return _StatCard(
          title: 'Calories',
          value: totalCalories.toString(),
          subtitle: 'Consumed',
          icon: Icons.local_fire_department_outlined,
        );
      },
    );
  }
}

class _RecentWorkoutActivity extends StatelessWidget {
  final String userId;

  const _RecentWorkoutActivity({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('workouts')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return _emptyActivityCard('No recent workout activity.');
        }

        final docs = snapshot.data!.docs;

        final workouts = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'title': data['title']?.toString() ?? 'Workout',
            'subtitle':
                '${data['category'] ?? ''} • ${data['duration'] ?? ''} • ${data['date'] ?? ''}',
          };
        }).toList();

        return Column(
          children: workouts.take(2).map((workout) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ActivityTile(
                title: workout['title'] ?? 'Workout',
                subtitle: workout['subtitle'] ?? '',
                icon: Icons.fitness_center,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _RecentMealActivity extends StatelessWidget {
  final String userId;

  const _RecentMealActivity({required this.userId});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('meals')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data!.docs.isEmpty) {
          return _emptyActivityCard('No recent meal activity.');
        }

        final docs = snapshot.data!.docs;

        final meals = docs.map((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return {
            'title': data['title']?.toString() ?? 'Meal',
            'subtitle':
                '${data['type'] ?? ''} • ${data['calories'] ?? ''} kcal • ${data['date'] ?? ''}',
          };
        }).toList();

        return Column(
          children: meals.take(2).map((meal) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ActivityTile(
                title: meal['title'] ?? 'Meal',
                subtitle: meal['subtitle'] ?? '',
                icon: Icons.restaurant_menu,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

Widget _emptyActivityCard(String text) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xFFE5E5E5)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 14,
        color: Colors.black54,
      ),
    ),
  );
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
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
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.oswald(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _ActivityTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.black54,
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