// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../pages/request_review_page.dart'; // 👈 المكتبة اللي بتفتح المعرض

class RequestAttachmentsScreen extends StatefulWidget {
  final String requestType;
  final String reason;
  final Map<String, dynamic>? dynamicData;
  final String universityId;

  const RequestAttachmentsScreen({
    super.key,
    required this.requestType,
    required this.reason,
    this.dynamicData,
    required this.universityId,
  });

  @override
  State<RequestAttachmentsScreen> createState() =>
      _RequestAttachmentsScreenState();
}

class _RequestAttachmentsScreenState extends State<RequestAttachmentsScreen> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker(); // 👈 مُعرف لاختيار الصور

  // --- دالة فتح معرض الصور ---
  Future<void> _pickImage() async {
    // نطلب من الجوال يفتح المعرض
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path); // حفظ مسار الصورة المختارة
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          "إرفاق المستندات",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            _buildStepHeader(2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "نوع المعاملة: ${widget.requestType}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "إرفاق صورة للمستندات المطلوبة (إن وجدت) - خطوة اختيارية:",
                    ),
                    const SizedBox(height: 30),

                    // المربع اللي بيتحول لشكل الصورة بعد الاختيار 👈
                    _buildUploadBox(),

                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed: () {
                          // تم إزالة التحقق ليكون الرفع اختيارياً
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => RequestReviewScreen(
                                requestType: widget.requestType,
                                reason: widget.reason,
                                selectedImage: _selectedImage,
                                dynamicData: widget.dynamicData,
                                universityId: widget.universityId,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                        ),
                        child: const Text(
                          "استمرار للمراجعة",
                          style: TextStyle(
                            color: Colors.white,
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

  // --- تحديث مربع الرفع ليعرض الصورة المختارة ---
  Widget _buildUploadBox() {
    return InkWell(
      onTap: _pickImage, // 👈 عند الضغط يفتح المعرض
      child: Container(
        width: double.infinity,
        height: 250,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blue.withOpacity(0.3), width: 2),
        ),
        child: _selectedImage == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 50,
                    color: Colors.blue,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "اضغط هنا لاختيار صورة من المعرض",
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.file(
                  _selectedImage!, // عرض الصورة اللي اخترناها
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
      ),
    );
  }

  Widget _buildStepHeader(int currentStep) {
    return Container(
      color: const Color(0xFF1E88E5),
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          _stepItem("المراجعة", currentStep >= 3),
          _stepItem("المرفقات", currentStep >= 2),
          _stepItem("المعلومات", currentStep >= 1),
        ],
      ),
    );
  }

  Widget _stepItem(String title, bool active) {
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 3,
            margin: const EdgeInsets.symmetric(horizontal: 5),
            color: active ? Colors.white : Colors.white24,
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              color: active ? Colors.white : Colors.white54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
