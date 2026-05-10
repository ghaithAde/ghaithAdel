import 'package:flutter/material.dart';

import '../../../auth/presentation/pages/login_page.dart';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // 1. تعديل البيانات (الاسم والنصوص هنا يا غيث)
  final List<Map<String, String>> onboardingData = [
    {
      "image": "assets/images/onboarding1.png",
      "title": "أهلاً بك في الجامعة الإماراتية", // تعديل الاسم
      "desc": "بوابتك الذكية للوصول إلى كافة الخدمات الأكاديمية والطلابية المتطورة."
    },
    {
      "image": "assets/images/onboarding2.png",
      "title": "إدارة طلباتك بذكاء",
      "desc": "نظام متكامل يتيح لك تقديم ومتابعة معاملاتك مع عمادة شؤون الطلاب."
    },
    {
      "image": "assets/images/onboarding3.png",
      "title": "دعم أكاديمي مباشر",
      "desc": "تواصل مع المرشدين الأكاديميين وفريق الدعم الفني لحل أي استفسارات."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 4, // أعطينا مساحة أكبر للمحتوى
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (value) => setState(() => _currentIndex = value),
                itemCount: onboardingData.length,
                itemBuilder: (context, index) => _buildPageContent(index),
              ),
            ),

            Expanded(
              flex: 1,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(onboardingData.length, (index) => _buildDot(index)),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentIndex == onboardingData.length - 1) {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
                          } else {
                            _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        child: Text(
                          _currentIndex == onboardingData.length - 1 ? "ابدأ الآن" : "التالي",
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(int index) {
    // حل مشكلة الخط الأصفر: استخدمنا SingleChildScrollView
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(onboardingData[index]["image"]!, height: 250), // قللنا الارتفاع قليلاً للموازنة
            const SizedBox(height: 30),
            Text(
              onboardingData[index]["title"]!,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            Text(
              onboardingData[index]["desc"]!,
              style: const TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _currentIndex == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentIndex == index ? const Color(0xFF1E88E5) : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}