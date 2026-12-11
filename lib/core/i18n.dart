import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Tiny EN/বাংলা switch for menus and main titles. Key = the English text.
/// Add a line to [_bn] to translate more; anything missing shows English.
class I18n {
  static final _box = GetStorage();
  static bool get isBn => _box.read('lang') == 'bn';

  static String tr(String key) => (isBn ? _bn[key] : null) ?? key;

  /// Saves the language and rebuilds the home screen.
  static Future<void> toggle() async {
    await _box.write('lang', isBn ? 'en' : 'bn');
    Get.offAllNamed('/merchant/home');
  }

  static const _bn = <String, String>{
    'Manage': 'ম্যানেজ',
    'Reports': 'রিপোর্ট',
    'Payment calendar': 'পেমেন্ট ক্যালেন্ডার',
    'Quick Links': 'কুইক লিংক',
    'Help Centers': 'সহায়তা কেন্দ্র',
    'Facebook Group': 'ফেসবুক গ্রুপ',
    'Create Store': 'স্টোর তৈরি',
    'Pricing Plan': 'প্রাইসিং প্ল্যান',
    'Operators': 'অপারেটর',
    'Coverage Area': 'কভারেজ এরিয়া',
    'Report Issue': 'সমস্যা জানান',
    'Payment Info': 'পেমেন্ট তথ্য',
    'Promo': 'প্রোমো',
    'Packaging Poly': 'প্যাকেজিং পলি',
    "Developer's API": 'ডেভেলপার এপিআই',
    'Log Out': 'লগ আউট',
    'Dashboard': 'ড্যাশবোর্ড',
    'Deliveries': 'ডেলিভারি',
    'Invoices': 'ইনভয়েস',
    'Requests': 'রিকোয়েস্ট',
    'Order': 'অর্ডার',
    'Stores': 'স্টোর',
    'Pricing': 'প্রাইসিং',
    'Coverage areas': 'কভারেজ এরিয়া',
    'Mission': 'মিশন',
    'All parcels': 'সব পার্সেল',
    'Track parcel': 'পার্সেল ট্র্যাক',
    'Pickups': 'পিকআপ',
    'Payments': 'পেমেন্ট',
    'Help center': 'সহায়তা কেন্দ্র',
    'Settings': 'সেটিংস',
    'Log out': 'লগ আউট',
    'View profile': 'প্রোফাইল দেখুন',
    'My account': 'আমার অ্যাকাউন্ট',
    'Orders': 'অর্ডার',
    'Create new order': 'নতুন অর্ডার',
    'Delivery details': 'ডেলিভারির তথ্য',
    'Recipient': 'প্রাপক',
    'Parcel': 'পার্সেল',
    'Cost of delivery': 'ডেলিভারি খরচ',
    'Save order': 'অর্ডার সেভ করুন',
    'Cancel': 'বাতিল',
    'Upcoming payment': 'আসন্ন পেমেন্ট',
    'Amount paid': 'পরিশোধিত টাকা',
    'In review': 'রিভিউতে',
    'Last invoice': 'শেষ ইনভয়েস',
    'Total orders': 'মোট অর্ডার',
    'Filters': 'ফিল্টার',
    'Summary': 'সারসংক্ষেপ',
    'All': 'সব',
    'Active': 'চলমান',
    'Risky': 'ঝুঁকিপূর্ণ',
    'No entry': 'নো এন্ট্রি',
    'Completed': 'সম্পন্ন',
    'Delivered': 'ডেলিভারড',
    'Pending': 'পেন্ডিং',
    'Returned / Cancelled': 'ফেরত / বাতিল',
    'Return': 'রিটার্ন',
    'Scheduled': 'নির্ধারিত',
    'Reprocess': 'রিপ্রসেস',
    'Reattempt': 'আবার চেষ্টা',
    'Accept return': 'ফেরত গ্রহণ',
    'Add store': 'স্টোর যোগ',
    'Edit': 'এডিট',
    'Delete': 'মুছুন',
    'Make default': 'ডিফল্ট করুন',
    'Default': 'ডিফল্ট',
    'Need help?': 'সাহায্য লাগবে?',
    'Call hotline': 'হটলাইনে কল',
    'Open support form': 'সাপোর্ট ফর্ম',
  };
}
