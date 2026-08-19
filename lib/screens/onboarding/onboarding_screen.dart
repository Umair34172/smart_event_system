import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/app_colors.dart';

// ==================== ONBOARDING MODEL ====================

class OnboardingModel {
  final String image;
  final String title;
  final String description;

  OnboardingModel({
    required this.image,
    required this.title,
    required this.description,
  });
}

// ==================== ONBOARDING DATA ====================

final List<OnboardingModel> onboardingData = [
  OnboardingModel(
    image: "assets/images/onboarding1.png",
    title: "Discover Amazing Events",
    description:
    "Explore workshops, seminars, conferences and competitions happening around you.",
  ),
  OnboardingModel(
    image: "assets/images/onboarding2.png",
    title: "Easy QR Attendance",
    description:
    "Register for events and mark your attendance instantly with secure QR scanning.",
  ),
  OnboardingModel(
    image: "assets/images/onboarding3.png",
    title: "Earn Digital Certificates",
    description:
    "Receive verified certificates after attending events and verify them anytime.",
  ),
];

// ==================== ONBOARDING SCREEN ====================

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentPage = 0;

  // ==================== NEXT PAGE ====================

  void nextPage() {
    if (currentPage == onboardingData.length - 1) {
      finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  // ==================== FINISH ONBOARDING ====================

  Future<void> finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("onboarding", true);

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      "/login",
    );
  }

  // ==================== BUILD ====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ==================== SKIP BUTTON ====================
            Padding(
              padding: const EdgeInsets.only(
                top: 10,
                right: 20,
              ),
              child: Align(
                alignment: Alignment.topRight,
                child: TextButton(
                  onPressed: finishOnboarding,
                  child: const Text(
                    "Skip",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),

            // ==================== PAGE VIEW ====================
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingData.length,
                onPageChanged: (index) {
                  setState(() {
                    currentPage = index;
                  });
                },
                itemBuilder: (_, index) {
                  final item = onboardingData[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // ==================== PROFESSIONAL IMAGE CONTAINER ====================
                        Container(
                          height: 410,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(15),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: Image.asset(
                              item.image,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Title
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Description
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 45),
                      ],
                    ),
                  );
                },
              ),
            ),

            // ==================== PAGE INDICATOR ====================
            SmoothPageIndicator(
              controller: _pageController,
              count: onboardingData.length,
              effect: ExpandingDotsEffect(
                activeDotColor: AppColors.primary,
                dotHeight: 10,
                dotWidth: 10,
                expansionFactor: 4,
              ),
            ),

            const SizedBox(height: 25),

            // ==================== NEXT / GET STARTED BUTTON ====================
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: nextPage,
                  child: Text(
                    currentPage == onboardingData.length - 1
                        ? "Get Started"
                        : "Next",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}