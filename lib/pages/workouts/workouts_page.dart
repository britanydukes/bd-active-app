import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorkoutsPage extends StatefulWidget {
  const WorkoutsPage({super.key});

  @override
  State<WorkoutsPage> createState() => _WorkoutsPageState();
}

class _WorkoutsPageState extends State<WorkoutsPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Map<String, List<String>> workoutOptions = {
    'Strength': [
      'Upper Body',
      'Lower Body',
      'Full Body',
      'Push Day',
      'Pull Day',
      'Leg Day',
      'Core',
      'Glutes',
    ],
    'Cardio': [
      'Running',
      'Walking',
      'Cycling',
      'HIIT',
      'Stair Climber',
      'Rowing',
      'Jump Rope',
      'Swimming',
    ],
    'Recovery': [
      'Yoga',
      'Stretching',
      'Mobility',
      'Foam Rolling',
      'Breathwork',
      'Active Recovery Walk',
    ],
  };

  User? get currentUser => _auth.currentUser;
  


  String _formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  String _formatDuration(int hours, int minutes) {
    if (hours == 0) {
      return '$minutes mins';
    } else if (minutes == 0) {
      return '$hours hr';
    } else {
      return '$hours hr $minutes mins';
    }
  }

  Map<String, int> _parseDuration(String duration) {
    int hours = 0;
    int minutes = 0;

    final hourMatch = RegExp(r'(\d+)\s*hr').firstMatch(duration);
    final minuteMatch = RegExp(r'(\d+)\s*mins?').firstMatch(duration);

    if (hourMatch != null) {
      hours = int.tryParse(hourMatch.group(1) ?? '0') ?? 0;
    }

    if (minuteMatch != null) {
      minutes = int.tryParse(minuteMatch.group(1) ?? '0') ?? 0;
    }

    return {
      'hours': hours,
      'minutes': minutes,
    };
  }

  Future<String?> _showDurationPicker({
    required BuildContext context,
    int initialHours = 0,
    int initialMinutes = 30,
  }) async {
    int selectedHours = initialHours;
    int selectedMinutes = initialMinutes;

    return showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return Container(
          height: 300,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const Text(
                    'Select Duration',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (selectedHours == 0 && selectedMinutes == 0) {
                        selectedMinutes = 1;
                      }
                      Navigator.pop(
                        context,
                        _formatDuration(selectedHours, selectedMinutes),
                      );
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: initialHours,
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          selectedHours = index;
                        },
                        children: List.generate(
                          6,
                          (index) => Center(child: Text('$index hr')),
                        ),
                      ),
                    ),
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: FixedExtentScrollController(
                          initialItem: initialMinutes,
                        ),
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          selectedMinutes = index;
                        },
                        children: List.generate(
                          60,
                          (index) => Center(child: Text('$index min')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showWorkoutDialog({Map<String, String>? workout}) async {
  final bool isEditing = workout != null;
  final existingWorkout = workout;

  final titleController = TextEditingController(
    text: existingWorkout?['title'] ?? '',
  );

  String? selectedCategory = existingWorkout?['category'];
  String? selectedSpecific = existingWorkout?['specific'];
  String? selectedDuration = existingWorkout?['duration'];
  DateTime? selectedDate = existingWorkout != null
      ? DateTime.tryParse(existingWorkout['date'] ?? '')
      : null;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final specificOptions = selectedCategory == null
              ? <String>[]
              : workoutOptions[selectedCategory] ?? <String>[];

          return AlertDialog(
            title: Text(isEditing ? 'Edit Workout' : 'Add Workout'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Workout Title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: workoutOptions.keys.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setDialogState(() {
                        selectedCategory = value;
                        selectedSpecific = null;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedSpecific,
                    decoration: const InputDecoration(
                      labelText: 'Specific Type',
                      border: OutlineInputBorder(),
                    ),
                    items: specificOptions.map((option) {
                      return DropdownMenuItem<String>(
                        value: option,
                        child: Text(option),
                      );
                    }).toList(),
                    onChanged: selectedCategory == null
                        ? null
                        : (value) {
                            setDialogState(() {
                              selectedSpecific = value;
                            });
                          },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      int initialHours = 0;
                      int initialMinutes = 30;

                      if (selectedDuration != null) {
                        final parsed = _parseDuration(selectedDuration!);
                        initialHours = parsed['hours'] ?? 0;
                        initialMinutes = parsed['minutes'] ?? 30;
                      }

                      final pickedDuration = await _showDurationPicker(
                        context: dialogContext,
                        initialHours: initialHours,
                        initialMinutes: initialMinutes,
                      );

                      if (pickedDuration != null) {
                        setDialogState(() {
                          selectedDuration = pickedDuration;
                        });
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Duration',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        selectedDuration ?? 'Select duration',
                        style: TextStyle(
                          color: selectedDuration == null
                              ? Colors.black54
                              : Colors.black,
                        ),
                      ),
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
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
               onPressed: () async {
  final finalTitle = titleController.text.trim();
  final finalCategory =
      selectedCategory ?? existingWorkout?['category'];
  final finalSpecific =
      selectedSpecific ?? existingWorkout?['specific'];
  final finalDuration =
      selectedDuration ?? existingWorkout?['duration'];
  final finalDate = selectedDate != null
      ? _formatDate(selectedDate!)
      : existingWorkout?['date'];

  if (finalTitle.isEmpty ||
      finalCategory == null ||
      finalSpecific == null ||
      finalDuration == null ||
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

  final workoutData = {
    'userId': currentUser!.uid,
    'title': finalTitle,
    'category': finalCategory,
    'specific': finalSpecific,
    'duration': finalDuration,
    'date': finalDate,
    'createdAt': Timestamp.now(),
  };

  Navigator.of(dialogContext).pop();

  try {
    if (isEditing) {
      await _firestore
          .collection('workouts')
          .doc(existingWorkout!['id'])
          .update(workoutData);
    } else {
      await _firestore.collection('workouts').add(workoutData);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to save workout: $e'),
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

  Future<void> _deleteWorkout(String docId) async {
    try {
      await _firestore.collection('workouts').doc(docId).delete();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete workout: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text('Please log in to view workouts.'),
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
              'Workout Log',
              style: GoogleFonts.oswald(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Track and manage your training sessions.',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('workouts')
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
        'Error loading workouts: ${snapshot.error}',
        style: GoogleFonts.inter(fontSize: 14),
      ),
    ),
  );
}

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No workouts logged yet.',
                        style: GoogleFonts.inter(fontSize: 16),
                      ),
                    );
                  }

                  final workouts = docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return {
                      'id': doc.id,
                      'title': data['title']?.toString() ?? '',
                      'category': data['category']?.toString() ?? '',
                      'specific': data['specific']?.toString() ?? '',
                      'duration': data['duration']?.toString() ?? '',
                      'date': data['date']?.toString() ?? '',
                    };
                  }).toList();

                  return ListView.builder(
                    itemCount: workouts.length,
                    itemBuilder: (context, index) {
                      final workout = workouts[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showWorkoutDialog(workout: workout),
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
                                  Icons.fitness_center,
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
                                      workout['title'] ?? '',
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${workout['category']} • ${workout['specific']}',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${workout['duration']} • ${workout['date']}',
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
                                onPressed: () => _deleteWorkout(workout['id']!),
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
        onPressed: () => _showWorkoutDialog(),
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}