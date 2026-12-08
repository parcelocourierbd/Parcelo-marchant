import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:percelo_merchant/GlobalUtils/UI_Colors.dart';
import 'package:percelo_merchant/Merchant/Utils/MerchantBottomBar.dart';

import '../../../Network/MerchantNetwork.dart';
import '../../Models/quick_tech_notification_model.dart';


class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<QuickTechNotificationModel?> _notificationFuture;

  @override
  void initState() {
    super.initState();
    _notificationFuture = MerchantNetwork().getNotificationData();
  }

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM, yyyy • hh:mm a').format(date);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      bottomNavigationBar: MerchantBottomBar(),
      appBar: AppBar(
        leading: GestureDetector(
            onTap: (){
              Navigator.pop(context);
            },
            child: Icon(Icons.arrow_back,color: Colors.white,)),
        title: const Text(
          "Notifications",
          style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white),
        ),
        backgroundColor: UIColors.primaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<QuickTechNotificationModel?>(
        future: _notificationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: UIColors.primaryColor));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Something went wrong!",
                style: TextStyle(color: Colors.red[700], fontSize: 16),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("No notifications found."));
          }

          final notifications = snapshot.data!.notifications ?? [];

          if (notifications.isEmpty) {
            return const Center(
                child: Text("No notifications available right now."));
          }

          return RefreshIndicator(
            color: UIColors.primaryColor,
            onRefresh: () async {
              setState(() {
                _notificationFuture = MerchantNetwork().getNotificationData();
              });
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final n = notifications[index];
                final isUnread = (n.isRead ?? 0) == 0;

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: isUnread ? Colors.white : Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: UIColors.primaryColor.withValues(alpha: 0.15),
                      child: Icon(
                        Icons.notifications_active,
                        color: UIColors.primaryColor,
                      ),
                    ),
                    title: Text(
                      n.title ?? "No title",
                      style: TextStyle(
                        fontWeight:
                        isUnread ? FontWeight.bold : FontWeight.normal,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.description ?? "",
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatDate(n.createdAt ?? ""),
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    trailing: isUnread
                        ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    )
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
