/// DEMO DATA LAYER — the backend has no endpoints for return / reattempt /
/// schedule-delivery requests yet. The UI only talks to [RequestsRepo], so
/// when the API exists, write `ApiRequestsRepo implements RequestsRepo` and
/// change [RequestsRepo.instance]; no screen code needs to change.
class ReturnRequest {
  final String id;
  final String consignmentId;
  final String recipient;
  final String phone;
  final String address;
  final int amount;
  final DateTime expiresAt;
  ReturnRequest({
    required this.id,
    required this.consignmentId,
    required this.recipient,
    required this.phone,
    required this.address,
    required this.amount,
    required this.expiresAt,
  });
}

class ScheduledDelivery {
  final String id;
  final String consignmentId;
  final String recipient;
  final String phone;
  DateTime date;
  ScheduledDelivery({
    required this.id,
    required this.consignmentId,
    required this.recipient,
    required this.phone,
    required this.date,
  });
}

abstract class RequestsRepo {
  static RequestsRepo instance = DemoRequestsRepo();

  bool get isDemo;
  Future<List<ReturnRequest>> returns();
  Future<List<ScheduledDelivery>> scheduled();
  Future<void> acceptReturn(String id);
  Future<void> reprocess(String id);
  Future<void> reattempt(String id, DateTime date);
  Future<void> reschedule(String id, DateTime date);
}

class DemoRequestsRepo implements RequestsRepo {
  late final List<ReturnRequest> _returns;
  late final List<ScheduledDelivery> _scheduled;

  DemoRequestsRepo() {
    final now = DateTime.now();
    _returns = [
      ReturnRequest(id: 'r1', consignmentId: 'DEMO0001', recipient: 'Demo Customer A', phone: '01700000001', address: 'Demo address, Habiganj', amount: 310, expiresAt: now.add(const Duration(hours: 6, minutes: 24))),
      ReturnRequest(id: 'r2', consignmentId: 'DEMO0002', recipient: 'Demo Customer B', phone: '01700000002', address: 'Demo address, Dhaka', amount: 580, expiresAt: now.add(const Duration(hours: 11, minutes: 5))),
      ReturnRequest(id: 'r3', consignmentId: 'DEMO0003', recipient: 'Demo Customer C', phone: '01700000003', address: 'Demo address, Sylhet', amount: 1200, expiresAt: now.add(const Duration(hours: 1, minutes: 40))),
    ];
    _scheduled = [
      ScheduledDelivery(id: 's1', consignmentId: 'DEMO0004', recipient: 'Demo Customer D', phone: '01700000004', date: now.add(const Duration(days: 1))),
    ];
  }

  @override
  bool get isDemo => true;

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 300));

  @override
  Future<List<ReturnRequest>> returns() async {
    await _delay();
    return List.of(_returns);
  }

  @override
  Future<List<ScheduledDelivery>> scheduled() async {
    await _delay();
    return List.of(_scheduled);
  }

  ReturnRequest _take(String id) {
    final i = _returns.indexWhere((r) => r.id == id);
    return _returns.removeAt(i);
  }

  @override
  Future<void> acceptReturn(String id) async {
    await _delay();
    _take(id);
  }

  @override
  Future<void> reprocess(String id) async {
    await _delay();
    _take(id);
  }

  @override
  Future<void> reattempt(String id, DateTime date) async {
    await _delay();
    final r = _take(id);
    _scheduled.add(ScheduledDelivery(id: 's_$id', consignmentId: r.consignmentId, recipient: r.recipient, phone: r.phone, date: date));
  }

  @override
  Future<void> reschedule(String id, DateTime date) async {
    await _delay();
    _scheduled.firstWhere((s) => s.id == id).date = date;
  }
}
