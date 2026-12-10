import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Network/MerchantNetwork.dart';
import '../../core/secure_store.dart';
import '../../design/app_theme.dart';
import '../../design/widgets.dart';

/// Menu pages whose backend API does not exist yet. Everything on them is
/// sample data and every screen says so (DemoDataBanner). Swap the lists
/// for API calls once the endpoints exist.

Widget _frame(String title, List<Widget> children) => Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(padding: const EdgeInsets.all(AppTokens.gap), children: children),
      ),
    );

void _toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Future<void> openLink(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

// ---------------------------------------------------------------- operators
class OperatorsScreen extends StatelessWidget {
  const OperatorsScreen({super.key});

  static const _ops = [
    ('Operator 1', 'Dhaka North', '01700000001'),
    ('Operator 2', 'Dhaka South', '01700000002'),
    ('Operator 3', 'Chattogram', '01700000003'),
    ('Operator 4', 'Sylhet', '01700000004'),
  ];

  @override
  Widget build(BuildContext context) {
    return _frame('Operators', [
      const DemoDataBanner(),
      const SizedBox(height: 12),
      for (final o in _ops)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Row(children: [
              const CircleAvatar(
                  backgroundColor: AppTokens.primarySoft,
                  child: Icon(Icons.support_agent, color: AppTokens.primary)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(o.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('${o.$2}  •  ${o.$3}', style: const TextStyle(color: AppTokens.textMuted)),
                ]),
              ),
              IconButton(
                icon: const Icon(Icons.call, color: AppTokens.primary),
                onPressed: () => openLink('tel:${o.$3}'),
              ),
            ]),
          ),
        ),
    ]);
  }
}

// -------------------------------------------------------------------- promo
class PromoScreen extends StatelessWidget {
  const PromoScreen({super.key});

  static const _promos = [
    ('WELCOME10', '10% off delivery charge on your first 20 parcels', 'Valid till 31 Dec'),
    ('FREEPICK', 'Free pickup for orders above 10 parcels a day', 'Valid till 31 Jan'),
    ('COD0', 'No COD fee on parcels under ৳1000', 'Valid till 15 Jan'),
  ];

  @override
  Widget build(BuildContext context) {
    return _frame('Promo', [
      const DemoDataBanner(),
      const SizedBox(height: 12),
      for (final p in _promos)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(8)),
                  child: Text(p.$1,
                      style: const TextStyle(
                          color: AppTokens.primaryDark, fontWeight: FontWeight.w800, letterSpacing: 1)),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: p.$1));
                    _toast(context, 'Code copied');
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy'),
                ),
              ]),
              const SizedBox(height: 6),
              Text(p.$2),
              const SizedBox(height: 4),
              Text(p.$3, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
            ]),
          ),
        ),
    ]);
  }
}

// ----------------------------------------------------------- packaging poly
class PackagingPolyScreen extends StatefulWidget {
  const PackagingPolyScreen({super.key});

  @override
  State<PackagingPolyScreen> createState() => _PackagingPolyScreenState();
}

class _PackagingPolyScreenState extends State<PackagingPolyScreen> {
  static const _items = [
    ('Poly bag 8×10 in', 'Pack of 100', 180),
    ('Poly bag 10×12 in', 'Pack of 100', 240),
    ('Poly bag 12×15 in', 'Pack of 100', 320),
    ('Parcelo branded bag', 'Pack of 100', 450),
  ];
  final _qty = <int, int>{};

  @override
  Widget build(BuildContext context) {
    final total = _qty.entries.fold<int>(0, (s, e) => s + _items[e.key].$3 * e.value);
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Packaging Poly')),
        body: ListView(padding: const EdgeInsets.all(AppTokens.gap), children: [
          const DemoDataBanner(),
          const SizedBox(height: 12),
          for (var i = 0; i < _items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                        color: AppTokens.primarySoft, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.shopping_bag_outlined, color: AppTokens.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_items[i].$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text('${_items[i].$2}  •  ৳${_items[i].$3}',
                          style: const TextStyle(color: AppTokens.textMuted)),
                    ]),
                  ),
                  IconButton(
                    onPressed: (_qty[i] ?? 0) > 0
                        ? () => setState(() => _qty[i] = (_qty[i] ?? 0) - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('${_qty[i] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  IconButton(
                    onPressed: () => setState(() => _qty[i] = (_qty[i] ?? 0) + 1),
                    icon: const Icon(Icons.add_circle_outline, color: AppTokens.primary),
                  ),
                ]),
              ),
            ),
        ]),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.gap),
            child: ElevatedButton(
              onPressed: total == 0
                  ? null
                  : () => _toast(context, 'Demo only: ordering is not connected yet. Total ৳$total'),
              child: Text(total == 0 ? 'Choose a pack' : 'Request  •  ৳$total'),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ developer API
/// Real data: the merchant's own API token and the endpoints this app uses.
class DeveloperApiScreen extends StatefulWidget {
  const DeveloperApiScreen({super.key});

  @override
  State<DeveloperApiScreen> createState() => _DeveloperApiScreenState();
}

class _DeveloperApiScreenState extends State<DeveloperApiScreen> {
  bool _show = false;

  static const _endpoints = [
    ('POST', 'api/merchant/api-parcel/create', 'Create a parcel'),
    ('GET', 'api/parcel/track/{code}', 'Track a parcel'),
    ('GET', 'api/merchant/parcels/{offset}', 'List your parcels'),
    ('POST', 'api/merchant/delivery-charge/calculate', 'Delivery charge'),
    ('GET', 'api/merchant/balance', 'Balance'),
  ];

  @override
  Widget build(BuildContext context) {
    final token = SecureStore.apiToken;
    final shown = token.isEmpty
        ? 'No token on this device. Log in again.'
        : (_show ? token : '•' * 24);
    return _frame("Developer's API", [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Your API token', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SelectableText(shown, style: const TextStyle(fontFamily: 'monospace')),
          const SizedBox(height: 8),
          Row(children: [
            TextButton.icon(
              onPressed: token.isEmpty ? null : () => setState(() => _show = !_show),
              icon: Icon(_show ? Icons.visibility_off : Icons.visibility, size: 18),
              label: Text(_show ? 'Hide' : 'Show'),
            ),
            TextButton.icon(
              onPressed: token.isEmpty
                  ? null
                  : () {
                      Clipboard.setData(ClipboardData(text: token));
                      _toast(context, 'Token copied');
                    },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy'),
            ),
          ]),
          const Text('Keep it private. Anyone with this token can act on your account.',
              style: TextStyle(color: AppTokens.danger, fontSize: 12.5)),
        ]),
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Base URL', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          SelectableText(MerchantNetwork.rootUrl),
        ]),
      ),
      const SizedBox(height: 12),
      const Padding(
        padding: EdgeInsets.only(left: 4, bottom: 8),
        child: Text('Endpoints used by this app', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      for (final e in _endpoints)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            child: Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: e.$1 == 'GET' ? AppTokens.infoSoft : AppTokens.primarySoft,
                    borderRadius: BorderRadius.circular(6)),
                child: Text(e.$1,
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: e.$1 == 'GET' ? AppTokens.info : AppTokens.primaryDark)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.$2, style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5)),
                  Text(e.$3, style: const TextStyle(color: AppTokens.textMuted, fontSize: 12.5)),
                ]),
              ),
            ]),
          ),
        ),
    ]);
  }
}
