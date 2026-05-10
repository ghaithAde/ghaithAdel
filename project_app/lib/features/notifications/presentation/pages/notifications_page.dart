import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/injection_container.dart';
import '../../../../core/network/dio_client.dart';
import '../manager/notifications_cubit.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NotificationsCubit>()..loadNotifications(),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            try {
              final dio = sl<DioClient>();
              await dio.post('Notifications/test-push');
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'تم طلب الإشعار التجريبي بنجاح! راقب الإشعارات.',
                    ),
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('خطأ: ${e.toString()}')));
              }
            }
          },
          backgroundColor: const Color(0xFF1E88E5),
          child: const Icon(Icons.campaign, color: Colors.white),
        ),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: BlocBuilder<NotificationsCubit, NotificationsState>(
                  builder: (context, state) {
                    if (state is NotificationsLoading) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (state is NotificationsError) {
                      return Center(child: Text(state.message));
                    } else if (state is NotificationsLoaded) {
                      if (state.notifications.isEmpty) {
                        return _buildEmptyState();
                      }
                      return RefreshIndicator(
                        onRefresh: () => context
                            .read<NotificationsCubit>()
                            .loadNotifications(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(20),
                          itemCount: state.notifications.length,
                          itemBuilder: (context, index) {
                            final notification = state.notifications[index];
                            return _buildNotificationCard(
                              context,
                              notification,
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 80,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 15),
          const Text(
            "لا توجد إشعارات جديدة",
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF1E88E5),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            'الإشعارات',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(BuildContext context, dynamic notification) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = _getIconColor(notification.title);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: notification.isRead
            ? colorScheme.surface
            : colorScheme.primary.withOpacity(isDark ? 0.18 : 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.28)
                : Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          if (!notification.isRead) {
            context.read<NotificationsCubit>().markAsRead(notification.id);
          }
        },
        contentPadding: const EdgeInsets.all(15),
        leading: CircleAvatar(
          backgroundColor: iconColor.withOpacity(0.1),
          child: Icon(_getIcon(notification.title), color: iconColor),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.bold,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Text(
              notification.message,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  notification.createdAt.toString().split('.')[0],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
                if (notification.attachmentUrl != null)
                  TextButton.icon(
                    onPressed: () =>
                        _openAttachment(notification.attachmentUrl),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      "تحميل الوثيقة",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon(String title) {
    if (title.contains("قبول")) return Icons.check_circle_outline;
    if (title.contains("رفض")) return Icons.cancel_outlined;
    if (title.contains("استكمال")) return Icons.info_outline;
    return Icons.notifications_none;
  }

  Color _getIconColor(String title) {
    if (title.contains("قبول")) return Colors.green;
    if (title.contains("رفض")) return Colors.red;
    if (title.contains("استكمال")) return Colors.orange;
    return Colors.blue;
  }

  Future<void> _openAttachment(String? url) async {
    if (url == null) return;
    // إذا كان الرابط يبدأ بـ /Documents/ قم بإضافة الـ Base URL إذا لزم الأمر
    // لكن هنا نفترض أن السيرفر يرسل الرابط كاملاً أو يتم التعامل معه في الـ DioClient
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
