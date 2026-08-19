import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _textFadeAnimation;

  @override
  void initState() {
    super.initState();

    // Status Bar Style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    //  Main Animation Controller (3 seconds)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Logo Scale Animation (Zoom in)
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    // Logo Rotation Animation (360 spin)
    _rotateAnimation = Tween<double>(
      begin: 0.0,
      end: 360.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutQuad),
      ),
    );

    // text Slide Animation (Slides from left)
    _textSlideAnimation = Tween<double>(
      begin: -0.3,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    // Text Fade Animation
    _textFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.8, curve: Curves.easeIn),
      ),
    );

    //  Main Fade Animation (Appear)
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    _controller.forward();

    startApp();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ==================== START APP NAVIGATION ====================

  Future<void> startApp() async {
    await Future.delayed(const Duration(seconds: 3));

    final prefs = await SharedPreferences.getInstance();
    final seenOnboarding = prefs.getBool("onboarding") ?? false;
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;

    if (!seenOnboarding) {
      Navigator.pushReplacementNamed(context, "/onboarding");
      return;
    }

    if (user != null) {
      Navigator.pushReplacementNamed(context, "/home");
      return;
    }

    Navigator.pushReplacementNamed(context, "/login");
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A1A2E),     // Dark Blue/Black
              Color(0xFF16213E),     //  Dark Navy
              Color(0xFF0F3460),     //  Deep Blue
              Color(0xFF5B5FEF),     //  Purple Accent
            ],
            stops: [0.0, 0.3, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ==================== EXTRA SPACER TO PUSH DOWN ====================
                const SizedBox(height: 100),

                // ==================== ANIMATED LOGO ====================
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Transform.rotate(
                        angle: _rotateAnimation.value * 3.14159 / 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Animated Gradient Border (Easypaisa Style)
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  center: Alignment.center,
                                  colors: const [
                                    Color(0xFF00D4FF),
                                    Color(0xFF7B2FBE),
                                    Color(0xFFFF6B6B),
                                    Color(0xFFFFD93D),
                                    Color(0xFF00D4FF),
                                  ],
                                  stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
                                  transform: GradientRotation(
                                    _rotateAnimation.value * 3.14159 / 180,
                                  ),
                                ),
                              ),
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.15),
                                      blurRadius: 40,
                                      spreadRadius: 15,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Container(
                                    width: 90,   //  110 → 90
                                    height: 90,  //  110 → 90
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.15),
                                          blurRadius: 30,   //  40 → 30
                                          spreadRadius: 10, //  15 → 10
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 80,   //  100 → 80
                                        height: 80,  //  100 → 80
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: const Color(0xFF5B5FEF),
                                            width: 2,
                                          ),
                                        ),
                                        child: Center(
                                          child: Image.asset(
                                            "assets/images/logo2.png",
                                            width: 100,   //  80 → 70
                                            height: 100,  //  80 → 70
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ),
                            ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 35),

                // ==================== ANIMATED APP NAME ====================
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                        _textSlideAnimation.value * 200,
                        0,
                      ),
                      child: Opacity(
                        opacity: _textFadeAnimation.value,
                        child: Column(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFB0B0FF),
                                ],
                              ).createShader(bounds),
                              child: const Text(
                                "Smart Event",
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 20,
                                      color: Colors.black26,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              "Management System",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF9090D0),
                                letterSpacing: 4,
                              ),
                            ),
                            const SizedBox(height: 15),
                            //  Professional Underline
                            Container(
                              width: 150,
                              height: 2.5,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00D4FF),
                                    Color(0xFFFF6B6B),
                                    Color(0xFFFFD93D),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 55),

                // ==================== LOADING INDICATOR ====================
                const SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),

                const Spacer(),

                // ==================== FOOTER ====================
                const Padding(
                  padding: EdgeInsets.only(bottom: 25),
                  child: Column(
                    children: [
                      Text(
                        "Version 1.0.0",
                        style: TextStyle(
                          color: Color(0xFF7070AA),
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "© 2026 Smart Event Management",
                        style: TextStyle(
                          color: Color(0xFF505080),
                          fontSize: 11,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}