import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/user_preferences_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/google_sign_in_button.dart';
import '../main_navigation.dart';

class LoginScreen extends StatefulWidget {
  final bool fromOnboarding;
  final VoidCallback? onNavigateToHome;

  const LoginScreen({
    super.key,
    this.fromOnboarding = false,
    this.onNavigateToHome,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _glowAnimation = Tween<double>(begin: 0.25, end: 0.45).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isLoading = true);
    final prefs = context.read<UserPreferencesProvider>();

    try {
      final credential = await _authService.signInWithGoogle();

      if (credential?.user != null) {
        final googleUser = credential!.user!;
        final currentName = prefs.preferences.name;
        final newName = (currentName.isEmpty || currentName == 'Athlete')
            ? (googleUser.displayName ?? 'Athlete')
            : currentName;

        await prefs.updatePreferences(
          name: newName,
          isOnboarded: true,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome, ${googleUser.displayName ?? 'Athlete'}!'),
              backgroundColor: AppTheme.darkCard,
            ),
          );
          if (widget.onNavigateToHome != null) {
            widget.onNavigateToHome!();
          } else {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
              (route) => false,
            );
          }
        }
      } else {
        // User canceled account picker or prompt was dismissed
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sign-in canceled. Tap again to retry or Continue as Guest.'),
              backgroundColor: AppTheme.darkCard,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign-in failed: $e'),
            backgroundColor: AppTheme.darkCard,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _continueAsGuest() async {
    final prefs = context.read<UserPreferencesProvider>();
    await prefs.updatePreferences(isOnboarded: true);
    if (mounted) {
      if (widget.onNavigateToHome != null) {
        widget.onNavigateToHome!();
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<UserPreferencesProvider>().preferences;
    final splitName = prefs.workoutSplitPreset.split('(').first.trim();
    final splitDays = prefs.weeklyWorkoutTarget;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // Ambient background gradients
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.primaryNeon.withOpacity(0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 120,
              left: -60,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.secondaryNeon.withOpacity(0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top bar (Back button if navigated from onboarding)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (Navigator.of(context).canPop())
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                          color: AppTheme.textSecondaryDark,
                          onPressed: () => Navigator.of(context).pop(),
                        )
                      else
                        const SizedBox(width: 40),
                      TextButton(
                        onPressed: _continueAsGuest,
                        child: const Text(
                          "SKIP",
                          style: TextStyle(
                            color: AppTheme.textSecondaryDark,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Center Focal Area: App Icon + Branding + Configured Split Pill
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated App Icon with Neon Halo
                      AnimatedBuilder(
                        animation: _animController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scaleAnimation.value,
                            child: Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryNeon.withOpacity(_glowAnimation.value),
                                    blurRadius: 32,
                                    spreadRadius: 6,
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.6),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                                border: Border.all(
                                  color: AppTheme.primaryNeon.withOpacity(0.4),
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(26),
                                child: Image.asset(
                                  AppConstants.appIcon,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: AppTheme.darkCard,
                                    child: const Center(
                                      child: Icon(
                                        Icons.fitness_center_rounded,
                                        color: AppTheme.primaryNeon,
                                        size: 48,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 28),

                      // App Title
                      Text(
                        AppConstants.appName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: 3.0,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Tagline
                      Text(
                        AppConstants.appTagline.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryNeon,
                          letterSpacing: 2.0,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Personalized Plan Confirmation Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.darkBorder,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryNeon,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "$splitName • $splitDays Days/Week Ready",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Bottom Action Area: Google Sign-In Button + Disclaimer
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Modern Google Sign-In Button
                      GoogleSignInButton(
                        isLoading: _isLoading,
                        text: "Sign in with Google",
                        onPressed: _handleGoogleSignIn,
                      ),
                      const SizedBox(height: 16),

                      // Guest / Offline Option
                      TextButton(
                        onPressed: _continueAsGuest,
                        child: const Text(
                          "Continue as Guest",
                          style: TextStyle(
                            color: AppTheme.textSecondaryDark,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Security / Privacy Note
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 13,
                            color: AppTheme.textSecondaryDark.withOpacity(0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Local & Private • Cloud Sync Ready",
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondaryDark.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
