import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../services/auth/auth_service.dart';
import '../../services/auth/user_profile_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthService _authService = AuthService();
  final UserProfileService _profileService = UserProfileService();

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController currentWeightController = TextEditingController();
  final TextEditingController goalWeightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? selectedGoal;
  bool isLoading = false;

  String selectedAvatar = 'assets/images/avatars/avatar1.png';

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

  Future<void> _pickDob() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      dobController.text =
          '${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}';
    }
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
                    style: const TextStyle(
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
                          (index) => Center(child: Text('${index + 50}')),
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
                        children: const [
                          Center(child: Text('lbs')),
                          Center(child: Text('kg')),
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

  Future<String?> _showHeightPicker() async {
    String selectedUnit = 'ft/in';
    int selectedCm = 170;
    int selectedFeet = 5;
    int selectedInches = 6;

    final unitController = FixedExtentScrollController(initialItem: 0);
    final cmController = FixedExtentScrollController(initialItem: 70);
    final feetController = FixedExtentScrollController(initialItem: 2);
    final inchesController = FixedExtentScrollController(initialItem: 6);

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
                      const Text(
                        'Select Height',
                        style: TextStyle(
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
                      children: const [
                        Center(child: Text('ft/in')),
                        Center(child: Text('cm')),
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
                              (index) =>
                                  Center(child: Text('${index + 100} cm')),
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
                                    (index) =>
                                        Center(child: Text('${index + 3} ft')),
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
                                    (index) =>
                                        Center(child: Text('$index in')),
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

  Future<void> _register() async {
    if (firstNameController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty ||
        selectedGoal == null ||
        dobController.text.trim().isEmpty ||
        currentWeightController.text.trim().isEmpty ||
        goalWeightController.text.trim().isEmpty ||
        heightController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      final userCredential = await _authService.register(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final firstName = firstNameController.text.trim();
      final lastName = lastNameController.text.trim();
      final fullName = '$firstName $lastName';

      await _profileService.createUserProfile(
        uid: userCredential.user!.uid,
        email: emailController.text.trim(),
        fullName: fullName,
        firstName: firstName,
        lastName: lastName,
        goal: selectedGoal!,
        dob: dobController.text.trim(),
        currentWeight: currentWeightController.text.trim(),
        goalWeight: goalWeightController.text.trim(),
        height: heightController.text.trim(),
        avatar: selectedAvatar,
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registration failed: $e')),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onTap,
    bool readOnly = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      onTap: onTap,
      readOnly: readOnly,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Image.asset(
                'assets/images/logo.PNG',
                height: 70,
              ),
              const SizedBox(height: 24),
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose Avatar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: avatars.length,
                  itemBuilder: (context, index) {
                    final avatar = avatars[index];
                    final isSelected = selectedAvatar == avatar;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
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
                          radius: 28,
                          backgroundImage: AssetImage(avatar),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              _textField(firstNameController, 'First Name'),
              const SizedBox(height: 12),
              _textField(lastNameController, 'Last Name'),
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
                  setState(() {
                    selectedGoal = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              _textField(
                dobController,
                'Date of Birth',
                readOnly: true,
                onTap: _pickDob,
              ),
              const SizedBox(height: 12),
              _textField(
                currentWeightController,
                'Current Weight',
                readOnly: true,
                onTap: () async {
                  final picked =
                      await _showWeightPicker(title: 'Current Weight');
                  if (picked != null) {
                    currentWeightController.text = picked;
                  }
                },
              ),
              const SizedBox(height: 12),
              _textField(
                goalWeightController,
                'Goal Weight',
                readOnly: true,
                onTap: () async {
                  final picked = await _showWeightPicker(title: 'Goal Weight');
                  if (picked != null) {
                    goalWeightController.text = picked;
                  }
                },
              ),
              const SizedBox(height: 12),
              _textField(
                heightController,
                'Height',
                readOnly: true,
                onTap: () async {
                  final picked = await _showHeightPicker();
                  if (picked != null) {
                    heightController.text = picked;
                  }
                },
              ),
              const SizedBox(height: 12),
              _textField(
                emailController,
                'Email',
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _textField(
                passwordController,
                'Password',
                obscureText: true,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Register'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}