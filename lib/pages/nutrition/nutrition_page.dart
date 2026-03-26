import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key});

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> mealTypes = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
  ];

  User? get currentUser => _auth.currentUser;

  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> _showMealDialog({Map<String, String>? meal}) async {
    final bool isEditing = meal != null;
    final existingMeal = meal;

    final titleController = TextEditingController(
      text: existingMeal?['title'] ?? '',
    );
    final caloriesController = TextEditingController(
      text: existingMeal?['calories'] ?? '',
    );
    final proteinController = TextEditingController(
      text: existingMeal?['protein'] ?? '',
    );
    final carbsController = TextEditingController(
      text: existingMeal?['carbs'] ?? '',
    );
    final fatsController = TextEditingController(
      text: existingMeal?['fats'] ?? '',
    );

    String? selectedMealType = existingMeal?['type'];
    DateTime? selectedDate = existingMeal != null
        ? DateTime.tryParse(existingMeal['date'] ?? '')
        : null;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Meal' : 'Add Meal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Meal Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedMealType,
                      decoration: const InputDecoration(
                        labelText: 'Meal Type',
                        border: OutlineInputBorder(),
                      ),
                      items: mealTypes.map((type) {
                        return DropdownMenuItem<String>(
                          value: type,
                          child: Text(type),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedMealType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: caloriesController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Calories',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: proteinController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Protein (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: carbsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Carbs (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fatsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Fats (g)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );

                        if (pickedDate != null) {
                          setDialogState(() {
                            selectedDate = pickedDate;
                          });
                        }
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          border: OutlineInputBorder(),
                        ),
                        child: Text(
                          selectedDate == null
                              ? 'Select date'
                              : _formatDate(selectedDate!),
                          style: TextStyle(
                            color: selectedDate == null
                                ? Colors.black54
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
  final finalTitle = titleController.text.trim();
  final finalType = selectedMealType ?? existingMeal?['type'];
  final finalCalories = caloriesController.text.trim().isNotEmpty
      ? caloriesController.text.trim()
      : existingMeal?['calories'];
  final finalProtein = proteinController.text.trim().isNotEmpty
      ? proteinController.text.trim()
      : existingMeal?['protein'];
  final finalCarbs = carbsController.text.trim().isNotEmpty
      ? carbsController.text.trim()
      : existingMeal?['carbs'];
  final finalFats = fatsController.text.trim().isNotEmpty
      ? fatsController.text.trim()
      : existingMeal?['fats'];
  final finalDate = selectedDate != null
      ? _formatDate(selectedDate!)
      : existingMeal?['date'];

  if (finalTitle.isEmpty ||
      finalType == null ||
      finalCalories == null ||
      finalProtein == null ||
      finalCarbs == null ||
      finalFats == null ||
      finalDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please complete all fields.'),
      ),
    );
    return;
  }

  if (currentUser == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No user logged in.'),
      ),
    );
    return;
  }

  final mealData = {
    'userId': currentUser!.uid,
    'title': finalTitle,
    'type': finalType,
    'calories': finalCalories,
    'protein': finalProtein,
    'carbs': finalCarbs,
    'fats': finalFats,
    'date': finalDate,
    'createdAt': Timestamp.now(),
  };

  Navigator.of(dialogContext).pop();

  try {
    if (isEditing) {
      await _firestore
          .collection('meals')
          .doc(existingMeal!['id'])
          .update(mealData);
    } else {
      await _firestore.collection('meals').add(mealData);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to save meal: $e'),
      ),
    );
  }
},
                  child: Text(isEditing ? 'Update' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteMeal(String docId) async {
    try {
      await _firestore.collection('meals').doc(docId).delete();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete meal: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view nutrition logs.'),
        ),
      );
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Nutrition Log',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Track meals and monitor your daily intake.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('meals')
                    .where('userId', isEqualTo: currentUser!.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Error loading meals: ${snapshot.error}',
                          style: GoogleFonts.inter(fontSize: 14),
                        ),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No meals logged yet.',
                        style: GoogleFonts.inter(fontSize: 16),
                      ),
                    );
                  }

                  final meals = docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return {
                      'id': doc.id,
                      'title': data['title']?.toString() ?? '',
                      'type': data['type']?.toString() ?? '',
                      'calories': data['calories']?.toString() ?? '',
                      'protein': data['protein']?.toString() ?? '',
                      'carbs': data['carbs']?.toString() ?? '',
                      'fats': data['fats']?.toString() ?? '',
                      'date': data['date']?.toString() ?? '',
                    };
                  }).toList();

                  return ListView.builder(
                    itemCount: meals.length,
                    itemBuilder: (context, index) {
                      final meal = meals[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showMealDialog(meal: meal),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFFE5E5E5),
                            ),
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
                                child: const Icon(
                                  Icons.restaurant_menu,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal['title'] ?? '',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${meal['type']} • ${meal['calories']} kcal',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'P: ${meal['protein']}g • C: ${meal['carbs']}g • F: ${meal['fats']}g',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.black45,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      meal['date'] ?? '',
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.black45,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tap to edit',
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: Colors.black38,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _deleteMeal(meal['id']!),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMealDialog(),
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}