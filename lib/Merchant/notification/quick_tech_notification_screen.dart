import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../Network/MerchantNetwork.dart';
import '../../Models/quick_tech_notification_model.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';
import '../../core/notif_read.dart';

/// Notifications. Tapping one opens that parcel's tracking page.
/// The API has no parcel field, so the tracking code is read out of the
/// notification text (title, then description).
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late Future<QuickTechNotificationModel?> _future;
  List<Notifications> _all = [];

  // Letters + digits (CN123.., SFR26..) or a long run of digits.
  static final _code = RegExp(r'(?<![A-Za-z0-9])(?=[A-Za-z0-9]*\d)[A-Za-z0-9]{8,}(?![A-Za-z0-9])');

  @override
  void initState() {
    super.initState();
    _future = MerchantNetwork().getNotificationData();
  }

  Future<void> _reload() async {
    final f = MerchantNetwork().getNotificationData();
    setState(() => _future = f);
    await f;
  }

  String? _trackingCode(Notifications n) {
    for (final text in [n.title, n.description]) {
      final m = _code.firstMatch(text ?? '');
      if (m != null) return m.group(0);
    }
    return null;
  }

  String _when(String? s) {
    final d = DateTime.tryParse(s ?? '');
    return d == null ? (s ?? '') : DateFormat('dd MMM, yyyy • hh:mm a').format(d);
  }

  void _open(Notifications n) {
    setState(() => NotifRead.markRead(n, _all));
    final code = _trackingCode(n);
    if (code == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('This notification is not linked to a parcel')));
      return;
    }
    Get.toNamed('/merchant/parcel/details/$code');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => NotifRead.markAll(_all)),
            icon: const Icon(Icons.done_all, color: Colors.white, size: 18),
            label: const Text('Mark all read', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: FutureBuilder<QuickTechNotificationModel?>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || snap.data == null) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Could not load notifications.'),
                TextButton(onPressed: _reload, child: const Text('Retry')),
              ]),
            );
          }
          final items = snap.data!.notifications ?? [];
          _all = items;
          if (items.isEmpty) {
            return const EmptyState(icon: Icons.notifications_none, message: 'No notifications yet');
          }
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppTokens.gap),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _tile(items[i]),
            ),
          );
        },
      ),
    );
  }

  Widget _tile(Notifications n) {
    final unread = NotifRead.isUnread(n);
    final linked = _trackingCode(n) != null;
    return AppCard(
      onTap: () => _open(n),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: unread ? AppTokens.primarySoft : AppTokens.bg,
          child: Icon(Icons.local_shipping_outlined,
              color: unread ? AppTokens.primary : AppTokens.textMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n.title ?? 'Notification',
                style: TextStyle(fontSize: 15, fontWeight: unread ? FontWeight.w700 : FontWeight.w500)),
            if ((n.description ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(n.description!, style: const TextStyle(fontSize: 14, color: AppTokens.text)),
            ],
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Text(_when(n.createdAt),
                    style: const TextStyle(fontSize: 12, color: AppTokens.textMuted)),
              ),
              if (linked)
                const Text('Track', style: TextStyle(color: AppTokens.primary, fontWeight: FontWeight.w600)),
              if (linked) const Icon(Icons.chevron_right, size: 18, color: AppTokens.primary),
            ]),
          ]),
        ),
        if (unread)
          Container(
            margin: const EdgeInsets.only(left: 8, top: 6),
            width: 10,
            height: 10,
            decoration: const BoxDecoration(color: AppTokens.danger, shape: BoxShape.circle),
          ),
      ]),
    );
  }
}
