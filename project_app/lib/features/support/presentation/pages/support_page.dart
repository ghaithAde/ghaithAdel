// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import '../../../chats/presentation/pages/chats_page.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'الدعم الفني',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(
                Icons.headset_mic,
                size: 80,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                "كيف يمكننا مساعدتك؟",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                "فريق الدعم الفني بالجامعة الإماراتية متاح لخدمتك",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 40),

              // 👈 إضافة أمر الانتقال هنا
              _supportItem(
                "الدردشة المباشرة",
                Icons.chat_outlined,
                Colors.blue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChatsScreen(),
                    ),
                  );
                },
              ),

              _supportItem(
                "اتصل بنا",
                Icons.phone_in_talk_outlined,
                Colors.green,
              ),
              _supportItem(
                "الأسئلة الشائعة",
                Icons.help_outline,
                Colors.orange,
              ),
              _supportItem(
                "البريد الإلكتروني",
                Icons.alternate_email,
                Colors.purple,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 👈 تعديل الدالة لتستقبل أمر الضغط (onTap)
  Widget _supportItem(
    String title,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: Colors.grey.shade200,
        ), // إضافة إطار خفيف لجمال التصميم
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: Colors.grey,
        ),
        onTap: onTap, // 👈 تفعيل أمر الانتقال هنا
      ),
    );
  }
}
