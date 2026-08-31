import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_preferences_provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../main_navigation.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final TextEditingController _nameController = TextEditingController(text: 'Athlete');
  final TextEditingController _weightController = TextEditingController(text: '75.0');
  final TextEditingController _heightController = TextEditingController(text: '175.0');

  String _selectedWeightUnit = 'kg';
  String _selectedLengthUnit = 'cm';
  String _selectedGoal = AppConstants.fitnessGoals.first;
  int _weeklyTarget = 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppConstants.appName.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNeon,
                      letterSpacing: 1.5,
                    ),
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    child: const Text('SKIP', style: TextStyle(color: AppTheme.textSecondaryDark)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  children: [
                    _buildStep1(),
                    _buildStep2(),
                    _buildStep3(),
                  ],
                ),
              ),
              // Page Indicators & Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index ? AppTheme.primaryNeon : AppTheme.darkBorder,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < 2) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _finishOnboarding();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryNeon,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      _currentPage == 2 ? "GET STARTED" : "NEXT",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Welcome to MuscleMetric",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "Your local personal fitness operating system. Let's personalize your setup.",
          style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 15),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: "Your Name",
            filled: true,
            fillColor: AppTheme.darkCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 20),
        const Text("Preferred Units:", style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'kg', label: Text('KG')),
                  ButtonSegment(value: 'lbs', label: Text('LBS')),
                ],
                selected: {_selectedWeightUnit},
                onSelectionChanged: (val) => setState(() => _selectedWeightUnit = val.first),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'cm', label: Text('CM')),
                  ButtonSegment(value: 'inches', label: Text('IN')),
                ],
                selected: {_selectedLengthUnit},
                onSelectionChanged: (val) => setState(() => _selectedLengthUnit = val.first),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Body Baseline",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "Enter your starting metrics to accurately compute progress trends.",
          style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 15),
        ),
        const SizedBox(height: 32),
        TextField(
          controller: _weightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Current Body Weight ($_selectedWeightUnit)",
            filled: true,
            fillColor: AppTheme.darkCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: "Height (${_selectedLengthUnit == 'cm' ? 'cm' : 'inches'})",
            filled: true,
            fillColor: AppTheme.darkCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Set Your Focus",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          "Select your main objective and target weekly frequency.",
          style: TextStyle(color: AppTheme.textSecondaryDark, fontSize: 15),
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<String>(
          initialValue: _selectedGoal,
          decoration: InputDecoration(
            labelText: "Main Fitness Goal",
            filled: true,
            fillColor: AppTheme.darkCard,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: AppConstants.fitnessGoals
              .map((g) => DropdownMenuItem(value: g, child: Text(g)))
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedGoal = val);
          },
        ),
        const SizedBox(height: 24),
        Text("Weekly Workout Target: $_weeklyTarget Days/Week",
            style: const TextStyle(fontWeight: FontWeight.w600)),
        Slider(
          value: _weeklyTarget.toDouble(),
          min: 1,
          max: 7,
          divisions: 6,
          activeColor: AppTheme.primaryNeon,
          label: "$_weeklyTarget days",
          onChanged: (val) => setState(() => _weeklyTarget = val.toInt()),
        ),
      ],
    );
  }

  void _finishOnboarding() async {
    final prefs = context.read<UserPreferencesProvider>();
    await prefs.updatePreferences(
      name: _nameController.text.trim().isEmpty ? 'Athlete' : _nameController.text.trim(),
      weightUnit: _selectedWeightUnit,
      lengthUnit: _selectedLengthUnit,
      currentWeight: double.tryParse(_weightController.text) ?? 75.0,
      heightCm: double.tryParse(_heightController.text) ?? 175.0,
      mainGoal: _selectedGoal,
      weeklyWorkoutTarget: _weeklyTarget,
      isOnboarded: true,
    );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    }
  }
}
