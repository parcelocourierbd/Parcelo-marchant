import 'package:flutter_test/flutter_test.dart';
import 'package:percelo_merchant/Merchant/Orders/address_detector.dart';

void main() {
  const sample =
      'নাম:গীতা মোবাইল নাম্বার:০১৩০৪০৯১৮৪৬৮ জেলা:রাজবাড়ী থানা:বালিয়াকান্দি গ্রাম:অভয়নগর';

  test('labelled Bangla message is split into fields', () {
    final p = AddressDetector.parse(sample);
    expect(p.name, 'গীতা');
    expect(p.phone, '01304091846');
    expect(p.district, 'রাজবাড়ী');
    expect(p.thana, 'বালিয়াকান্দি');
    expect(p.village, 'অভয়নগর');
  });

  test('Bangla and English spellings share a skeleton', () {
    expect(AddressDetector.skeleton('রাজবাড়ী'), AddressDetector.skeleton('Rajbari'));
    expect(AddressDetector.skeleton('বালিয়াকান্দি'), AddressDetector.skeleton('Baliakandi'));
    expect(AddressDetector.skeleton('ঢাকা'), AddressDetector.skeleton('Dhaka'));
  });

  test('district and thana are picked from API-style names', () {
    final districts = ['Dhaka City', 'Rajbari', 'Faridpur'];
    expect(AddressDetector.best<String>('রাজবাড়ী', districts, (e) => e, loose: true), 'Rajbari');
    expect(AddressDetector.best<String>('ঢাকা', districts, (e) => e, loose: true), 'Dhaka City');
    final thanas = ['Rajbari Sadar', 'Baliakandi', 'Goalanda'];
    expect(AddressDetector.best<String>('বালিয়াকান্দি', thanas, (e) => e, loose: true), 'Baliakandi');
  });

  test('unlabelled english address', () {
    final p = AddressDetector.parse('House 5, Road 2, Baliakandi, Rajbari');
    expect(AddressDetector.bestFromTokens<String>(p.tokens, ['Rajbari', 'Dhaka City'], (e) => e), 'Rajbari');
    expect(AddressDetector.bestFromTokens<String>(p.tokens, ['Baliakandi', 'Goalanda'], (e) => e), 'Baliakandi');
  });
}
