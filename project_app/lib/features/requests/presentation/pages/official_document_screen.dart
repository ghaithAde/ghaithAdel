import 'package:flutter/material.dart';
import '../../../home/presentation/pages/home_page.dart';

class OfficialDocumentScreen extends StatelessWidget {
  final Map<String, dynamic> documentData;
  final String requestType;

  const OfficialDocumentScreen({
    super.key,
    required this.documentData,
    required this.requestType,
  });

  @override
  Widget build(BuildContext context) {
    final String docNumber = documentData['documentNumber'] ?? 'غير متوفر';
    final String issueDate = documentData['issueDate'] ?? 'غير متوفر';
    final String officialText = documentData['officialText'] ?? 'نص الوثيقة غير متاح.';

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: const Text('معاينة الوثيقة الرسمية'),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
              (route) => false,
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // الإطار الكلاسيكي للوثيقة
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.blueGrey.shade800, width: 3),
              ),
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.blueGrey.shade800, width: 1),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // الترويسة
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "الجامعة الإماراتية الدولية",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF1E88E5),
                                ),
                              ),
                              const Text("عمادة شؤون الطلاب"),
                              Text(
                                "نظام الخدمات الإلكترونية",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          const Icon(
                            Icons.account_balance,
                            size: 50,
                            color: Color(0xFF1E88E5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Divider(color: Colors.blueGrey.shade800, thickness: 2),
                      const SizedBox(height: 20),

                      // عنوان الوثيقة
                      Center(
                        child: Text(
                          _getDocumentTitle(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),

                      // معلومات الإصدار
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("رقم المرجع: $docNumber", style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("تاريخ الإصدار: $issueDate", style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // النص الرسمي
                      Text(
                        officialText,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.8, // تباعد الأسطر لتبدو كالوثيقة
                        ),
                        textAlign: TextAlign.justify,
                      ),
                      const SizedBox(height: 50),

                      // التذييل والتوقيع
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text("عميد شؤون الطلاب", style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 10),
                              Container(
                                width: 100,
                                height: 2,
                                color: Colors.blueGrey,
                              ),
                              const SizedBox(height: 5),
                              const Text(
                                "وثيقة إلكترونية معتمدة",
                                style: TextStyle(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),

            // أزرار الإجراءات
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('جاري تجهيز ملف الـ PDF للتحميل...')),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                    label: const Text(
                      "تحميل PDF",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.home, color: Colors.white),
                    label: const Text(
                      "الرئيسية",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _getDocumentTitle() {
    if (requestType.contains("إيقاف")) return "قرار إيقاف قيد مؤقت";
    if (requestType.contains("إعادة") || requestType.contains("فتح")) return "قرار إعادة قيد طالب";
    if (requestType.contains("تخصص")) return "قرار اعتماد تغيير تخصص";
    if (requestType.contains("درجات")) return "إفادة كشف درجات مصدق";
    return "إفادة قيد طالب";
  }
}
