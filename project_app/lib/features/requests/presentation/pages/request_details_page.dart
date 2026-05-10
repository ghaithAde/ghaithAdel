import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/models/request_dto.dart';

class RequestDetailsPage extends StatelessWidget {
  final RequestDto request;

  const RequestDetailsPage({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'تفاصيل الطلب',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── مسار الطلب (Timeline) ───
              const Text(
                "مسار الطلب",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: _buildTimeline(
                  request.status.isNotEmpty ? request.status : 'Pending',
                ),
              ),
              const SizedBox(height: 25),

              // ─── تفاصيل أخرى ───
              const Text(
                "بيانات الطلب",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildDetailRow("رقم الطلب", "REQ-${request.id}"),
                    const Divider(),
                    _buildDetailRow(
                      "نوع الطلب",
                      request.requestType ?? "غير محدد",
                    ),
                    const Divider(),
                    _buildDetailRow(
                      "تاريخ التقديم",
                      request.createdAt.isNotEmpty
                          ? request.createdAt.split('T')[0]
                          : "غير محدد",
                    ),
                    const Divider(),
                    _buildDetailRow(
                      "تفاصيل أخرى",
                      request.description ?? "لا يوجد",
                    ),
                  ],
                ),
              ),

              // ─── زر تحميل الوثيقة (يظهر فقط إذا تمت الموافقة ويوجد وثيقة) ───
              if (request.status.toLowerCase() == 'approved' &&
                  request.documentUrl != null &&
                  request.documentUrl!.isNotEmpty) ...[
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF43A047),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 3,
                    ),
                    onPressed: () => _downloadDocument(context, request.documentUrl!),
                    icon: const Icon(Icons.download_rounded, color: Colors.white, size: 24),
                    label: const Text(
                      "تحميل الوثيقة الرسمية",
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.left,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(String currentStatus) {
    int currentStep = 0;
    bool isErrorStep = false;

    switch (currentStatus) {
      case 'Pending':
        currentStep = 0;
        break;
      case 'InProgress':
        currentStep = 1;
        break;
      case 'ActionRequired':
      case 'Incomplete':
        currentStep = 1;
        isErrorStep = true;
        break;
      case 'Approved':
      case 'Rejected':
        currentStep = 2;
        break;
      default:
        currentStep = 0;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildTimelineStep(title: "تم الاستلام", isActive: currentStep >= 0, isCompleted: currentStep >= 1, icon: Icons.assignment_turned_in),
        _buildTimelineLine(isActive: currentStep >= 1),
        _buildTimelineStep(title: "قيد المراجعة", isActive: currentStep >= 1, isCompleted: currentStep >= 2, isWarning: isErrorStep, icon: isErrorStep ? Icons.warning_amber_rounded : Icons.search),
        _buildTimelineLine(isActive: currentStep >= 2),
        _buildTimelineStep(title: currentStatus == 'Rejected' ? "مرفوض" : "مكتمل", isActive: currentStep >= 2, isCompleted: currentStep >= 2, isError: currentStatus == 'Rejected', icon: currentStatus == 'Rejected' ? Icons.cancel : Icons.check_circle),
      ],
    );
  }

  Widget _buildTimelineStep({required String title, required bool isActive, required bool isCompleted, required IconData icon, bool isWarning = false, bool isError = false}) {
    Color stepColor = Colors.grey.shade300;
    Color iconColor = Colors.grey;

    if (isWarning) { stepColor = Colors.orange.shade100; iconColor = Colors.orange; }
    else if (isError) { stepColor = Colors.red.shade100; iconColor = Colors.red; }
    else if (isCompleted || isActive) { stepColor = Colors.blue.shade100; iconColor = Colors.blue; }

    return Column(
      children: [
        Container(
          width: 45, height: 45,
          decoration: BoxDecoration(color: stepColor, shape: BoxShape.circle, border: Border.all(color: iconColor, width: 2)),
          child: Icon(icon, color: iconColor, size: 22),
        ),
        const SizedBox(height: 8),
        Text(title, style: TextStyle(fontSize: 12, fontWeight: isActive ? FontWeight.bold : FontWeight.normal, color: isActive ? Colors.black87 : Colors.grey)),
      ],
    );
  }

  Widget _buildTimelineLine({required bool isActive}) {
    return Expanded(child: Container(height: 3, color: isActive ? Colors.blue : Colors.grey.shade300));
  }

  // ─── تحميل الوثيقة الفعلي ───
  Future<void> _downloadDocument(BuildContext context, String documentPath) async {
    final progress = ValueNotifier<double?>(null);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: value),
                const SizedBox(height: 16),
                const Text('جاري تحميل الوثيقة...'),
              ],
            );
          },
        ),
      ),
    );

    String? savePath;

    try {
      // بناء الرابط الكامل من المسار النسبي
      final fullUrl = DioClient.buildFileUrl(documentPath);
      final appDir = await getApplicationDocumentsDirectory();

      // استخراج اسم ملف آمن (إنجليزي فقط) من الرابط
      final uri = Uri.parse(fullUrl);
      final lastSegment = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.last
          : 'document_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final safeName = Uri.decodeComponent(lastSegment)
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final fileName = safeName.toLowerCase().endsWith('.pdf')
          ? safeName
          : '$safeName.pdf';

      savePath = '${appDir.path}${Platform.pathSeparator}$fileName';

      final token = await DioClient.getToken();
      final dio = Dio();

      await dio.download(
        fullUrl,
        savePath,
        options: Options(
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
        onReceiveProgress: (received, total) {
          if (total > 0) {
            progress.value = received / total;
          }
        },
      );

      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Expanded(child: Text('تم تحميل الوثيقة بنجاح ✅')),
          ]),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'فتح',
            textColor: Colors.white,
            onPressed: () => OpenFilex.open(savePath!),
          ),
        ),
      );
      await OpenFilex.open(savePath);
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text('فشل التحميل: $e')),
          ]),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      progress.dispose();
    }
  }
}
