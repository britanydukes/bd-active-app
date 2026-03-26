import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth/user_profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserProfileService _profileService = UserProfileService();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  final List<String> avatars = [
    'assets/images/avatars/avatar1.png',
    'assets/images/avatars/avatar2.png',
    'assets/images/avatars/avatar3.png',
    'assets/images/avatars/avatar4.png',
    'assets/images/avatars/avatar5.png',
    'assets/images/avatars/avatar6.png',
  ];

  final List<String> goals = [
    'Lose Weight',
    'Gain Weight',
    'Maintain Weight',
  ];

  Future<void> _showAvatarPicker(String currentAvatar) async {
    String selectedAvatar =
        currentAvatar.isNotEmpty ? currentAvatar : avatars.first;

    await showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose Avatar',
                    style: GoogleFonts.oswald(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: avatars.length,
                      itemBuilder: (context, index) {
                        final avatar = avatars[index];
                        final isSelected = selectedAvatar == avatar;

                        return GestureDetector(
                          onTap: () {
                            setSheetState(() {
                              selectedAvatar = avatar;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.transparent,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: CircleAvatar(
                              radius: 30,
                              backgroundImage: AssetImage(avatar),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (currentUser == null) return;

                        await _profileService.updateUserProfile(
                          uid: currentUser!.uid,
                          data: {'avatar': selectedAvatar},
                        );

                        if (mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Save Avatar'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<String?> _showWeightPicker({
    required String title,
    int initialValue = 150,
    String initialUnit = 'lbs',
  }) async {
    int selectedValue = initialValue;
    String selectedUnit = initialUnit;

    final valueController = FixedExtentScrollController(
      initialItem: initialValue - 50,
    );
    final unitController = FixedExtentScrollController(
      initialItem: initialUnit == 'lbs' ? 0 : 1,
    );

    return showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return Container(
          height: 320,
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
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context, '$selectedValue $selectedUnit');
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
                      flex: 2,
                      child: CupertinoPicker(
                        scrollController: valueController,
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          selectedValue = index + 50;
                        },
                        children: List.generate(
                          251,
                          (index) => Center(
                            child: Text(
                              '${index + 50}',
                              style: GoogleFonts.poppins(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: CupertinoPicker(
                        scrollController: unitController,
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          selectedUnit = index == 0 ? 'lbs' : 'kg';
                        },
                        children: [
                          Center(child: Text('lbs', style: GoogleFonts.poppins())),
                          Center(child: Text('kg', style: GoogleFonts.poppins())),
                        ],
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

  Future<String?> _showHeightPicker({
    String initialHeight = '5 ft 6 in',
  }) async {
    String selectedUnit = initialHeight.contains('cm') ? 'cm' : 'ft/in';
    int selectedCm = 170;
    int selectedFeet = 5;
    int selectedInches = 6;

    if (initialHeight.contains('cm')) {
      final cmMatch = RegExp(r'(\d+)').firstMatch(initialHeight);
      selectedCm = int.tryParse(cmMatch?.group(1) ?? '170') ?? 170;
    } else {
      final ftMatch = RegExp(r'(\d+)\s*ft').firstMatch(initialHeight);
      final inMatch = RegExp(r'(\d+)\s*in').firstMatch(initialHeight);
      selectedFeet = int.tryParse(ftMatch?.group(1) ?? '5') ?? 5;
      selectedInches = int.tryParse(inMatch?.group(1) ?? '6') ?? 6;
    }

    final unitController =
        FixedExtentScrollController(initialItem: selectedUnit == 'ft/in' ? 0 : 1);
    final cmController = FixedExtentScrollController(
      initialItem: (selectedCm - 100).clamp(0, 150),
    );
    final feetController = FixedExtentScrollController(
      initialItem: (selectedFeet - 3).clamp(0, 4),
    );
    final inchesController = FixedExtentScrollController(
      initialItem: selectedInches.clamp(0, 11),
    );

    return showModalBottomSheet<String>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              height: 340,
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
                      Text(
                        'Select Height',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final result = selectedUnit == 'cm'
                              ? '$selectedCm cm'
                              : '$selectedFeet ft $selectedInches in';
                          Navigator.pop(context, result);
                        },
                        child: const Text('Done'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: CupertinoPicker(
                      scrollController: unitController,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        setSheetState(() {
                          selectedUnit = index == 0 ? 'ft/in' : 'cm';
                        });
                      },
                      children: [
                        Center(child: Text('ft/in', style: GoogleFonts.poppins())),
                        Center(child: Text('cm', style: GoogleFonts.poppins())),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: selectedUnit == 'cm'
                        ? CupertinoPicker(
                            scrollController: cmController,
                            itemExtent: 40,
                            onSelectedItemChanged: (index) {
                              selectedCm = index + 100;
                            },
                            children: List.generate(
                              151,
                              (index) => Center(
                                child: Text(
                                  '${index + 100} cm',
                                  style: GoogleFonts.poppins(),
                                ),
                              ),
                            ),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: CupertinoPicker(
                                  scrollController: feetController,
                                  itemExtent: 40,
                                  onSelectedItemChanged: (index) {
                                    selectedFeet = index + 3;
                                  },
                                  children: List.generate(
                                    5,
                                    (index) => Center(
                                      child: Text(
                                        '${index + 3} ft',
                                        style: GoogleFonts.poppins(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: CupertinoPicker(
                                  scrollController: inchesController,
                                  itemExtent: 40,
                                  onSelectedItemChanged: (index) {
                                    selectedInches = index;
                                  },
                                  children: List.generate(
                                    12,
                                    (index) => Center(
                                      child: Text(
                                        '$index in',
                                        style: GoogleFonts.poppins(),
                                      ),
                                    ),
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
      },
    );
  }

  Future<void> _showEditProfileDialog(Map<String, dynamic> data) async {
    final firstNameController =
        TextEditingController(text: data['firstName'] ?? '');
    final lastNameController =
        TextEditingController(text: data['lastName'] ?? '');
    final dobController = TextEditingController(text: data['dob'] ?? '');
    final currentWeightController =
        TextEditingController(text: data['currentWeight'] ?? '');
    final goalWeightController =
        TextEditingController(text: data['goalWeight'] ?? '');
    final heightController = TextEditingController(text: data['height'] ?? '');

    String? selectedGoal = data['goal'];

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(
                'Edit Profile',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: firstNameController,
                      decoration: const InputDecoration(
                        labelText: 'First Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lastNameController,
                      decoration: const InputDecoration(
                        labelText: 'Last Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedGoal,
                      decoration: const InputDecoration(
                        labelText: 'Goal',
                        border: OutlineInputBorder(),
                      ),
                      items: goals.map((goal) {
                        return DropdownMenuItem(
                          value: goal,
                          child: Text(goal),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedGoal = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dobController,
                      readOnly: true,
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: DateTime.tryParse(dobController.text) ??
                              DateTime(2000),
                          firstDate: DateTime(1950),
                          lastDate: DateTime.now(),
                        );

                        if (pickedDate != null) {
                          dobController.text =
                              '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Date of Birth',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: currentWeightController,
                      readOnly: true,
                      onTap: () async {
                        final picked = await _showWeightPicker(
                          title: 'Current Weight',
                        );
                        if (picked != null) {
                          currentWeightController.text = picked;
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Current Weight',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: goalWeightController,
                      readOnly: true,
                      onTap: () async {
                        final picked = await _showWeightPicker(
                          title: 'Goal Weight',
                        );
                        if (picked != null) {
                          goalWeightController.text = picked;
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Goal Weight',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: heightController,
                      readOnly: true,
                      onTap: () async {
                        final picked = await _showHeightPicker(
                          initialHeight: heightController.text,
                        );
                        if (picked != null) {
                          heightController.text = picked;
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Height',
                        border: OutlineInputBorder(),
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
  if (firstNameController.text.trim().isEmpty ||
      lastNameController.text.trim().isEmpty ||
      selectedGoal == null ||
      dobController.text.trim().isEmpty ||
      currentWeightController.text.trim().isEmpty ||
      goalWeightController.text.trim().isEmpty ||
      heightController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please complete all fields.'),
      ),
    );
    return;
  }

  final fullName =
      '${firstNameController.text.trim()} ${lastNameController.text.trim()}';

  Navigator.of(dialogContext).pop();

  try {
    await _profileService.updateUserProfile(
      uid: currentUser!.uid,
      data: {
        'firstName': firstNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'fullName': fullName,
        'goal': selectedGoal,
        'dob': dobController.text.trim(),
        'currentWeight': currentWeightController.text.trim(),
        'goalWeight': goalWeightController.text.trim(),
        'height': heightController.text.trim(),
      },
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to update profile: $e'),
      ),
    );
  }
},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildProfileInfo({
    required IconData icon,
    required String label,
    required String value,
  }) {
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
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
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

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('No user logged in.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: StreamBuilder(
        stream: _profileService.getUserProfile(currentUser!.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          final fullName = data['fullName'] ?? '';
          final email = data['email'] ?? currentUser!.email ?? '';
          final goal = data['goal'] ?? '';
          final dob = data['dob'] ?? '';
          final currentWeight = data['currentWeight'] ?? '';
          final goalWeight = data['goalWeight'] ?? '';
          final height = data['height'] ?? '';
          final avatar = data['avatar'] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => _showAvatarPicker(avatar),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.black,
                        backgroundImage:
                            avatar.isNotEmpty ? AssetImage(avatar) : null,
                        child: avatar.isEmpty
                            ? const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 40,
                              )
                            : null,
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tap avatar to change',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  fullName,
                  style: GoogleFonts.oswald(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                _buildProfileInfo(
                  icon: Icons.flag_outlined,
                  label: 'Goal',
                  value: goal,
                ),
                _buildProfileInfo(
                  icon: Icons.cake_outlined,
                  label: 'Date of Birth',
                  value: dob,
                ),
                _buildProfileInfo(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Current Weight',
                  value: currentWeight,
                ),
                _buildProfileInfo(
                  icon: Icons.track_changes_outlined,
                  label: 'Goal Weight',
                  value: goalWeight,
                ),
                _buildProfileInfo(
                  icon: Icons.height_outlined,
                  label: 'Height',
                  value: height,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showEditProfileDialog(data),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Edit Profile'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}