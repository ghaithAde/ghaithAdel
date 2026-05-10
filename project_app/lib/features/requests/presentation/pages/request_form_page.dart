// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/injection_container.dart';
import '../manager/submit_request_cubit.dart';
import '../pages/transaction_details_page.dart';

class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({super.key});

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  String selectedType = ""; // المتغير اللي يحفظ اختيارك

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'نوع المعاملة',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            _buildStepHeader(1), // المرحلة الأولى: المعلومات
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ما هي المعاملة التي تريدها؟",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "اختر نوع الطلب للبدء في تعبئة الاستمارة الرسمية للجامعة",
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 35),

                    // شبكة الأزرار الأربعة
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 1.2,
                      children: [
                        _buildTypeCard(
                          "إفادة",
                          Icons.feed_outlined,
                          Colors.orange,
                        ),
                        _buildTypeCard(
                          "تغيير تخصص",
                          Icons.sync_alt,
                          Colors.green,
                        ),
                        _buildTypeCard(
                          "إيقاف قيد",
                          Icons.pause_circle_outline,
                          Colors.red,
                        ),
                        _buildTypeCard(
                          "إعادة قيد",
                          Icons.play_circle_outline,
                          Colors.teal,
                        ),
                        _buildTypeCard(
                          "كشف درجات",
                          Icons.description_outlined,
                          Colors.purple,
                        ),
                      ],
                    ),

                    const SizedBox(height: 60),

                    // زر الانتقال للاستمارة
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: selectedType.isEmpty
                            ? null
                            : () {
                                // ننتقل للصفحة الذكية ونرسل لها "نوع الطلب"
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BlocProvider(
                                      create: (_) => sl<SubmitRequestCubit>(),
                                      child: TransactionDetailsScreen(
                                        requestType: selectedType,
                                      ),
                                    ),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                          disabledBackgroundColor: Colors.grey.shade300,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          selectedType.isEmpty
                              ? "اختر نوع المعاملة"
                              : "التالي: تعبئة الاستمارة",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت البطاقة بتصميم تفاعلي
  Widget _buildTypeCard(String title, IconData icon, Color color) {
    bool isSelected = selectedType == title;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => setState(() => selectedType = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(isDark ? 0.18 : 0.05)
              : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : colorScheme.outlineVariant,
            width: 2.5,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              )
            else
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.28)
                    : Colors.black.withOpacity(0.02),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.1)
                    : colorScheme.surfaceContainerHighest.withOpacity(
                        0.45,
                      ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 30,
                color: isSelected ? color : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: isSelected ? color : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader(int currentStep) {
    return Container(
      color: const Color(0xFF1E88E5),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stepItem("المراجعة", currentStep >= 3),
          _stepItem("المرفقات", currentStep >= 2),
          _stepItem("المعلومات", currentStep >= 1),
        ],
      ),
    );
  }

  Widget _stepItem(String title, bool active) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: active ? Colors.white : Colors.white54,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: 3,
          width: 80,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white24,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ],
    );
  }
}
