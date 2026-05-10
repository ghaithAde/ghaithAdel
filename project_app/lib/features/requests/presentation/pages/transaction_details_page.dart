import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

import '../manager/submit_request_cubit.dart';
import '../manager/submit_request_state.dart';
import '../widgets/request_attachments.dart';

class TransactionDetailsScreen extends StatefulWidget {
  final String requestType;
  const TransactionDetailsScreen({super.key, required this.requestType});

  @override
  State<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState extends State<TransactionDetailsScreen> {
  // الكنترولرز الأساسية
  final _nameController = TextEditingController();
  final _idController = TextEditingController();
  final _reasonController = TextEditingController();

  // كنترولرز كشف الدرجات
  final _levelController = TextEditingController();
  final _semesterTranscriptController = TextEditingController();

  // كنترولرز تغيير التخصص
  final _fromMajor = TextEditingController(); // read-only
  String? _selectedToMajor; // Dropdown

  final List<String> _availableMajors = [
    'علوم الحاسوب',
    'نظم المعلومات',
    'تقنية المعلومات',
    'الأمن السيبراني',
    'الذكاء الاصطناعي',
    'هندسة البرمجيات',
  ];

  // كنترولرز إيقاف قيد وإعادة قيد
  final _yearController = TextEditingController(text: "2025/2026");
  final _semesterController = TextEditingController(text: "الأول");

  final _returnYearController = TextEditingController(text: "2026/2027");
  final _lastSemesterController = TextEditingController(text: "الثاني");

  String _universityId = "";

  @override
  void initState() {
    super.initState();
    _loadUserAndStudentInfo();
  }

  Future<void> _loadUserAndStudentInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null && token.isNotEmpty) {
      try {
        Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
        _universityId = decodedToken['sub'] ?? '';

        // استدعاء جلب البيانات بعد معرفة الرقم الجامعي
        if (_universityId.isNotEmpty && mounted) {
          context.read<SubmitRequestCubit>().loadStudentInfo(_universityId);
        }
      } catch (e) {
        print('Error decoding token: $e');
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _idController.dispose();
    _reasonController.dispose();
    _levelController.dispose();
    _semesterTranscriptController.dispose();
    _yearController.dispose();
    _semesterController.dispose();
    _returnYearController.dispose();
    _lastSemesterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("نموذج ${widget.requestType}"),
        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            _buildStepIndicator(),
            Expanded(
              child: BlocConsumer<SubmitRequestCubit, SubmitRequestState>(
                listener: (context, state) {
                  if (state is StudentInfoError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.message),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state is StudentInfoLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is StudentInfoLoaded) {
                    final student = state.studentInfo;
                    _nameController.text = student['fullName'] ?? '';
                    _idController.text = student['universityId'] ?? '';
                    _fromMajor.text = student['department'] ?? '';
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildOfficialHeader(),
                        const SizedBox(height: 20),

                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 15,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.requestType == "كشف درجات") ...[
                                _buildSectionTitle(
                                  "تفاصيل كشف الدرجات",
                                  Icons.description_outlined,
                                ),
                                const Divider(),
                                const Text(
                                  "يرجى كتابة الغرض من طلب كشف الدرجات في حقل السبب أدناه.",
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ] else if (widget.requestType ==
                                  "تغيير تخصص") ...[
                                _buildSectionTitle(
                                  "تفاصيل التحويل",
                                  Icons.sync_alt,
                                ),
                                const Divider(),
                                _buildInput(
                                  "القسم الحالي",
                                  _fromMajor,
                                  Icons.logout,
                                  isReadOnly: true,
                                ),
                                const SizedBox(height: 15),
                                const Text(
                                  "إلى قسم:",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                DropdownButtonFormField<String>(
                                  value: _selectedToMajor,
                                  hint: const Text(
                                    "اختر القسم المراد الانتقال إليه",
                                  ),
                                  items: _availableMajors.map((major) {
                                    return DropdownMenuItem(
                                      value: major,
                                      child: Text(major),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedToMajor = val;
                                    });
                                  },
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                  ),
                                ),
                              ] else if (widget.requestType == "إيقاف قيد") ...[
                                _buildSectionTitle(
                                  "تفاصيل إيقاف القيد",
                                  Icons.pause_circle_outline,
                                ),
                                const Divider(),
                                _buildRegistrationDetailsArea(),
                              ] else if (widget.requestType == "إعادة قيد") ...[
                                _buildSectionTitle(
                                  "تفاصيل إعادة القيد",
                                  Icons.play_circle_outline,
                                ),
                                const Divider(),
                                _buildResumeEnrollmentArea(),
                              ] else ...[
                                _buildSectionTitle(
                                  "بيانات الطالب الأساسية",
                                  Icons.person_outline,
                                ),
                                const Divider(),
                                _buildInput(
                                  "اسم الطالب الرباعي",
                                  _nameController,
                                  Icons.badge_outlined,
                                  isReadOnly: true,
                                ),
                                _buildInput(
                                  "الرقم الأكاديمي",
                                  _idController,
                                  Icons.numbers,
                                  isNumber: true,
                                  isReadOnly: true,
                                ),
                              ],

                              const SizedBox(height: 25),
                              _buildSectionTitle("سبب الطلب", Icons.edit_note),
                              const Divider(),
                              const SizedBox(height: 10),
                              TextField(
                                controller: _reasonController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText:
                                      "يرجى كتابة سبب طلب ${widget.requestType}...",
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(15),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        _buildNextButton(context),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- دوال التصميم ---

  Widget _buildRegistrationDetailsArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                "العام الجامعي ",
                style: TextStyle(fontSize: 14),
              ),
              Expanded(child: _buildInlineInput("2025/2026", _yearController)),
              const Text(" م"),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Text("الفصل الدراسي "),
              Expanded(
                child: _buildInlineInput("الأول / الثاني", _semesterController),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResumeEnrollmentArea() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.teal.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text("سنة العودة للدراسة ", style: TextStyle(fontSize: 14)),
              Expanded(child: _buildInlineInput("2026/2027", _returnYearController)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Text("آخر فصل تمت دراسته "),
              Expanded(
                child: _buildInlineInput("الأول / الثاني", _lastSemesterController),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInput(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool isNumber = false,
    bool isReadOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: TextField(
        controller: controller,
        readOnly: isReadOnly,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        inputFormatters: isNumber
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 18, color: Colors.blue),
          labelStyle: const TextStyle(fontSize: 12),
          border: const UnderlineInputBorder(),
          fillColor: isReadOnly ? Colors.grey.shade100 : null,
          filled: isReadOnly,
        ),
      ),
    );
  }

  Widget _buildInlineInput(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 14,
        color: Colors.blue,
        fontWeight: FontWeight.bold,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 11, color: Colors.grey.shade400),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 5),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.blue),
        ),
      ),
    );
  }



  Widget _buildOfficialHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "الجمهورية اليمنية",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            Text(
              "الجامعة الإماراتية الدولية",
              style: TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
          ],
        ),
        Icon(Icons.account_balance, size: 40, color: Color(0xFF1E88E5)),
      ],
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      color: const Color(0xFF1E88E5),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.white70, size: 16),
          Text(
            " النوع  ",
            style: TextStyle(color: Colors.white70, fontSize: 11),
          ),
          Icon(Icons.circle, color: Colors.white, size: 16),
          Text(
            " البيانات  ",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
          Icon(Icons.circle_outlined, color: Colors.white54, size: 16),
          Text(
            " المرفقات ",
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: () {
          // بناء DynamicData بناءً على نوع الطلب
          Map<String, dynamic> dynamicData = {};

          if (widget.requestType == "كشف درجات" || widget.requestType == "إفادة") {
            // لا حاجة لبيانات ديناميكية، السبب فقط
            dynamicData = {};
          } else if (widget.requestType == "تغيير تخصص") {
            if (_selectedToMajor == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("يرجى اختيار القسم المراد الانتقال إليه"),
                ),
              );
              return;
            }
            dynamicData = {
              "currentDepartment": _fromMajor.text,
              "targetDepartment": _selectedToMajor,
            };
          } else if (widget.requestType == "إيقاف قيد") {
            dynamicData = {
              "academicYear": _yearController.text,
              "semester": _semesterController.text,
            };
          } else if (widget.requestType == "إعادة قيد") {
            dynamicData = {
              "returnYear": _returnYearController.text,
              "lastSemester": _lastSemesterController.text,
            };
          }

          if (_reasonController.text.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("يرجى إدخال سبب الطلب")),
            );
            return;
          }

          // طباعة التتبع
          print('=== الانتقال للمرفقات ===');
          print('نوع الطلب: ${widget.requestType}');
          print('البيانات الديناميكية: $dynamicData');

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RequestAttachmentsScreen(
                requestType: widget.requestType,
                reason: _reasonController.text.trim(),
                dynamicData: dynamicData, // تمرير البيانات
                universityId: _universityId, // تمرير الرقم الجامعي
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1E88E5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          "استمرار للمرفقات",
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
