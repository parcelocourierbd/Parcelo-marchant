import 'package:flutter/material.dart';
import '../../Models/MerchantDashboardModel.dart';
import '../../Network/MerchantNetwork.dart';
import '../../core/i18n.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';

/// Monthly goals. Progress is REAL (from the dashboard report API, monthly
/// filter). The reward text is informational only: there is no claim API.
class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key});

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _Mission {
  final String title;
  final String reward;
  final int target;
  final int Function(MerchantDashboardModel) progress;
  const _Mission(this.title, this.reward, this.target, this.progress);
}

class _MissionScreenState extends State<MissionScreen> {
  // Edit targets/rewards here.
  static final _missions = <_Mission>[
    _Mission('Place 50 orders this month', 'Reward set by Parcelo', 50, (d) => d.placepercel ?? 0),
    _Mission('Get 40 deliveries this month', 'Reward set by Parcelo', 40, (d) => d.deliveredParcel ?? 0),
    _Mission('Place 200 orders this month', 'Reward set by Parcelo', 200, (d) => d.placepercel ?? 0),
  ];

  MerchantDashboardModel? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await MerchantNetwork().getMerchantDashboardData(type: 'monthly', startDate: '', endDate: '');
    if (mounted) setState(() {
      _data = d;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(title: Text(I18n.tr('Mission'))),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _data == null
                ? Center(child: TextButton(onPressed: _load, child: const Text('Could not load. Retry')))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(AppTokens.gap),
                      children: [
                        for (final m in _missions) ...[
                          _card(m),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _card(_Mission m) {
    final p = m.progress(_data!);
    final done = p >= m.target;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(m.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
          if (done) const StatusChip('Completed', tone: ChipTone.success),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (p / m.target).clamp(0, 1).toDouble(),
            minHeight: 10,
            backgroundColor: AppTokens.border,
            color: AppTokens.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text('$p / ${m.target}', style: const TextStyle(color: AppTokens.textMuted)),
        const SizedBox(height: 4),
        Text(m.reward, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12)),
      ]),
    );
  }
}
