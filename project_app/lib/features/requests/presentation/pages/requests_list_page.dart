// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/injection_container.dart' as di;

import '../../../chats/presentation/pages/chats_page.dart';
import '../../../chats/presentation/pages/chat_room_page.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../manager/requests_list_cubit.dart';
import '../manager/requests_list_state.dart';
import '../../domain/entities/request_entity.dart';
import '../../data/models/request_dto.dart';
import 'request_details_page.dart';

class RequestsListScreen extends StatelessWidget {
  const RequestsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di.sl<RequestsListCubit>()..fetchMyRequests(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'قائمة طلباتي',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          elevation: 0,
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: BlocBuilder<RequestsListCubit, RequestsListState>(
            builder: (context, state) {
              if (state is RequestsListLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is RequestsListError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 50,
                      ),
                      const SizedBox(height: 10),
                      Text(state.message),
                      TextButton(
                        onPressed: () =>
                            context.read<RequestsListCubit>().fetchMyRequests(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              } else if (state is RequestsListLoaded) {
                if (state.requests.isEmpty) {
                  return const Center(child: Text("لا توجد طلبات سابقة."));
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<RequestsListCubit>().fetchMyRequests(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: state.requests.length,
                    itemBuilder: (context, index) {
                      final req = state.requests[index];
                      return _requestCard(context, req);
                    },
                  ),
                );
              }
              return const SizedBox();
            },
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 1,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: "الرئيسية",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment),
              label: "الطلبات",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: "المحادثات",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: "الملف الشخصي",
            ),
          ],
          onTap: (index) {
            if (index == 1) return;

            Widget nextScreen;
            switch (index) {
              case 0:
                nextScreen = const HomeScreen();
                break;
              case 2:
                nextScreen = const ChatsScreen();
                break;
              case 3:
                nextScreen = const ProfileScreen();
                break;
              default:
                return;
            }

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => nextScreen),
            );
          },
        ),
      ),
    );
  }

  Widget _requestCard(BuildContext context, dynamic req) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // دعم RequestEntity (من الـ Repository) و RequestDto على حد سواء
    final String id = (req is RequestEntity)
        ? req.id
        : (req.id?.toString() ?? '');
    final String title = (req is RequestEntity)
        ? req.title
        : (req.requestType ?? req.title ?? 'طلب عام');
    final String status = (req is RequestEntity)
        ? req.status
        : (req.status ?? 'Pending');

    Color statusColor;
    String statusText = status;

    switch (status) {
      case 'Approved':
        statusColor = Colors.green;
        statusText = 'تمت الموافقة';
        break;
      case 'Rejected':
        statusColor = Colors.red;
        statusText = 'مرفوض';
        break;
      case 'InProgress':
        statusColor = Colors.blue;
        statusText = 'قيد المعالجة';
        break;
      case 'Pending':
      default:
        statusColor = Colors.grey;
        statusText = 'قيد الانتظار';
        break;
    }

    return GestureDetector(
      onTap: () {
        final requestsCubit = context.read<RequestsListCubit>();

        // نحوّل لـ RequestDto إذا لزم لفتح صفحة التفاصيل
        final dto = (req is RequestEntity)
            ? RequestDto(
                id: req.id,
                title: req.title,
                status: req.status,
                createdAt: req.createdAt.toIso8601String(),
                description: req.description,
                adminComment: req.adminComment,
                documentUrl: req.documentUrl,
              )
            : req as RequestDto;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => RequestDetailsPage(request: dto),
          ),
        ).then((value) {
          if (value == true) {
            requestsCubit.fetchMyRequests();
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: colorScheme.outlineVariant),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.32)
                  : Colors.black.withOpacity(0.03),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(Icons.description_outlined, color: colorScheme.primary),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "رقم الطلب: REQ-$id",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // ─── زر المحادثة ───
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatRoomPage()),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(left: 8),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withOpacity(
                    isDark ? 0.18 : 0.1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_outline,
                  color: colorScheme.primary,
                  size: 18,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
