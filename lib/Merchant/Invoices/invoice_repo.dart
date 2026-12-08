import '../../Models/PaymentModel.dart';
import '../../Network/MerchantNetwork.dart';

class InvoiceLine {
  final String trackingCode;
  final String recipient;
  final double cod;
  final double fee;
  final double receivable;
  InvoiceLine(this.trackingCode, this.recipient, this.cod, this.fee, this.receivable);
}

/// Totals for one payment ("invoice"), computed from the existing
/// GET api/merchant/parcel/payments/{paymentId} endpoint — the same maths the
/// old Payments screen used. The API has no paid/processing flag, so none is shown.
class InvoiceSummary {
  final PaymentModel payment;
  final List<InvoiceLine> lines;
  InvoiceSummary(this.payment, this.lines);

  double get collected => lines.fold(0, (s, l) => s + l.cod);
  double get fee => lines.fold(0, (s, l) => s + l.fee);
  double get receivable => lines.fold(0, (s, l) => s + l.receivable);
}

class InvoiceRepo {
  InvoiceRepo._();
  static final InvoiceRepo instance = InvoiceRepo._();

  final Map<int, Future<InvoiceSummary>> _cache = {};

  static double _num(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString().replaceAll(RegExp(r'[^\d.-]'), '')) ?? 0;
  }

  Future<List<PaymentModel>> page(int offset) => MerchantNetwork().getPayments(offset);

  Future<InvoiceSummary> summary(PaymentModel p) {
    final id = p.id ?? -1;
    return _cache.putIfAbsent(id, () async {
      try {
        final parcels = await MerchantNetwork().getParcelPayments(id.toString());
        final lines = parcels
            .map((x) => InvoiceLine(
                  x.trackingCode ?? '-',
                  x.recipientName ?? '-',
                  _num(x.cod),
                  _num(x.codCharge) + _num(x.deliveryCharge),
                  _num(x.merchantAmount),
                ))
            .toList();
        return InvoiceSummary(p, lines);
      } catch (e) {
        _cache.remove(id); // allow retry
        rethrow;
      }
    });
  }

  void clear() => _cache.clear();
}
