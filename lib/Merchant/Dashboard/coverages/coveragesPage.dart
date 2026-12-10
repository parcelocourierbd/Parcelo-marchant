import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../design/app_theme.dart';
import '../../../design/widgets.dart';
import 'controller/coverages_controller.dart';

class CoveragesPage extends StatefulWidget {
  const CoveragesPage({super.key});

  @override
  State<CoveragesPage> createState() => _CoveragesPageState();
}

class _CoveragesPageState extends State<CoveragesPage> {
  final CoveragesController _c = Get.put(CoveragesController());
  final _query = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTokens.bg,
      appBar: AppBar(
        backgroundColor: AppTokens.primary,
        foregroundColor: Colors.white,
        title: const Text('Coverage areas', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.gap, AppTokens.gap, AppTokens.gap, 8),
          child: TextField(
            onChanged: (v) => _query.value = v.trim().toLowerCase(),
            decoration: const InputDecoration(
              hintText: 'Search area or district',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: Obx(() {
            if (_c.isLoading.value) return const Center(child: CircularProgressIndicator());
            final q = _query.value;
            final list = _c.coverageList.where((a) {
              if (q.isEmpty) return true;
              return (a.area ?? '').toLowerCase().contains(q) ||
                  (a.district ?? '').toLowerCase().contains(q) ||
                  (a.postCode ?? '').toString().contains(q);
            }).toList();
            if (list.isEmpty) {
              return const EmptyState(icon: Icons.map_outlined, message: 'No coverage area found');
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppTokens.gap, 4, AppTokens.gap, AppTokens.gap),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final a = list[i];
                return AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    const CircleAvatar(
                      radius: 18,
                      backgroundColor: AppTokens.primarySoft,
                      child: Icon(Icons.location_on_outlined, size: 20, color: AppTokens.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${a.area ?? ''}, ${a.district ?? ''}',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('Post code: ${a.postCode ?? '-'}',
                            style: const TextStyle(color: AppTokens.textMuted, fontSize: 13)),
                      ]),
                    ),
                  ]),
                );
              },
            );
          }),
        ),
      ]),
    );
  }
}
