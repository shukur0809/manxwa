import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui';
import 'home_screen.dart';

// OPTIMIZED AUTH CONTROLLER
class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  
  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final errorMessage = ''.obs;
  
  @override
  void onReady() {
    super.onReady();
  }
  
  Future<void> signInWithGoogle() async {
    if (isLoading.value) return;
    
    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      await _googleSignIn.signOut();
      
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        isLoading.value = false;
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        final user = userCredential.user!;
        
        await Future.wait([
          _saveUserData(user),
          Future.delayed(const Duration(milliseconds: 100)),
        ]);
        
        isLoggedIn.value = true;
        
        Get.offAll(() => const HomeScreen(), 
          transition: Transition.fadeIn,
          duration: const Duration(milliseconds: 300),
        );
        
        Future.delayed(const Duration(milliseconds: 400), () {
          Get.snackbar(
            'Muvaffaqiyat',
            'Xush kelibsiz ${user.displayName ?? ""}',
            backgroundColor: Colors.grey.shade900,
            colorText: Colors.white,
            snackPosition: SnackPosition.TOP,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
            duration: const Duration(seconds: 2),
            isDismissible: true,
          );
        });
      }
      
    } catch (e) {
      errorMessage.value = 'Xatolik: ${e.toString()}';
      
      Get.snackbar(
        'Xatolik',
        'Qaytadan urinib ko\'ring',
        backgroundColor: Colors.red.shade900,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 2),
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> _saveUserData(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setString('user_email', user.email ?? ''),
        prefs.setString('user_name', user.displayName ?? ''),
        prefs.setString('user_photo', user.photoURL ?? ''),
        prefs.setBool('is_logged_in', true),
      ]);
    } catch (e) {
      print('Preferences save error: $e');
    }
  }
  
  Future<void> signOut() async {
    if (isLoading.value) return;
    
    try {
      isLoading.value = true;
      
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
        _clearUserData(),
      ]);
      
      isLoggedIn.value = false;
      
      Get.offAll(() => const LoginScreen(),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 300),
      );
      
      Future.delayed(const Duration(milliseconds: 400), () {
        Get.snackbar(
          'Xayr',
          'Akkauntdan chiqdingiz',
          backgroundColor: Colors.grey.shade900,
          colorText: Colors.white,
          snackPosition: SnackPosition.TOP,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
          duration: const Duration(seconds: 2),
        );
      });
      
    } catch (e) {
      errorMessage.value = 'Chiqishda xatolik: ${e.toString()}';
      print('Sign out error: $e');
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> _clearUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.remove('user_email'),
        prefs.remove('user_name'),
        prefs.remove('user_photo'),
        prefs.remove('is_logged_in'),
      ]);
    } catch (e) {
      print('Preferences clear error: $e');
    }
  }
}

// MANHWA LOGIN SCREEN
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.put(AuthController());
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.height < 700;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1a1a1a),
              Color(0xFF2d2d2d),
              Color(0xFF1a1a1a),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle pattern background
            ...List.generate(3, (index) {
              return Positioned(
                top: size.height * (0.15 + index * 0.25),
                left: size.width * (index.isEven ? -0.1 : 0.8),
                child: _FloatingElement(
                  delay: index * 2,
                ),
              );
            }),
            
            // Main Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size.width * 0.1,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: isSmallScreen ? 30 : 40),
                        
                        // Manhwa Book Logo
                        _ManhwaLogo(size: isSmallScreen ? 90 : 110),
                        
                        SizedBox(height: isSmallScreen ? 30 : 40),
                        
                        // Title
                        const Text(
                          'MANHWA',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 6,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Line
                        Container(
                          width: 50,
                          height: 3,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Subtitle
                        Text(
                          'O\'qish Platformasi',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 12 : 13,
                            color: Colors.grey.shade400,
                            letterSpacing: 3,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        
                        SizedBox(height: isSmallScreen ? 50 : 70),
                        
                        // Glass Login Button
                        Obx(() => authController.isLoading.value
                            ? _LoadingButton()
                            : _GlassLoginButton(
                                onTap: authController.signInWithGoogle,
                                isSmallScreen: isSmallScreen,
                              ),
                        ),
                        
                        SizedBox(height: isSmallScreen ? 30 : 40),
                        
                        // Privacy Text
                        _PrivacyText(),
                        
                        SizedBox(height: isSmallScreen ? 30 : 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Floating elements
class _FloatingElement extends StatelessWidget {
  final int delay;
  
  const _FloatingElement({required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(seconds: 5 + delay),
      curve: Curves.easeInOut,
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 25 * (value > 0.5 ? 1 - value : value)),
          child: Opacity(
            opacity: 0.03,
            child: Container(
              width: 100,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Manhwa Book Logo
class _ManhwaLogo extends StatelessWidget {
  final double size;
  
  const _ManhwaLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.2),
            blurRadius: 25,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Book pages effect
          Positioned(
            left: 8,
            child: Container(
              width: size - 16,
              height: size - 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            left: 12,
            child: Container(
              width: size - 24,
              height: size - 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          // Main icon
          Icon(
            Icons.auto_stories_rounded,
            size: size * 0.5,
            color: Colors.black,
          ),
        ],
      ),
    );
  }
}

// Loading Button
class _LoadingButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.white.withOpacity(0.25),
              width: 2,
            ),
          ),
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

// Glass Login Button
class _GlassLoginButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isSmallScreen;
  
  const _GlassLoginButton({
    required this.onTap,
    required this.isSmallScreen,
  });

  @override
  State<_GlassLoginButton> createState() => _GlassLoginButtonState();
}

class _GlassLoginButtonState extends State<_GlassLoginButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                vertical: widget.isSmallScreen ? 16 : 20,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.white.withOpacity(0.25),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.g_mobiledata_rounded,
                      color: Color(0xFF2d2d2d),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Google orqali kirish',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Privacy Text
class _PrivacyText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        'Kirish orqali siz Foydalanish shartlariga rozilik bildirasiz',
        style: TextStyle(
          fontSize: 11,
          color: Colors.grey.shade500,
          height: 1.4,
          letterSpacing: 0.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}