import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../../Network/MerchantNetwork.dart';

/// POST api/merchant/profile/update (same endpoint the old Settings page
/// used), but returns the result instead of opening dialogs and popping
/// screens, so the new Profile page can stay open after a save.
class ProfileRepo {
  static Future<({bool ok, String message})> update(Map<String, String> fields) async {
    try {
      final url = Uri.parse('${MerchantNetwork.rootUrl}api/merchant/profile/update');
      final req = http.MultipartRequest('POST', url);
      req.fields['id'] = GetStorage().read('storageUser')?.toString() ?? '';
      fields.forEach((k, v) {
        if (v.trim().isNotEmpty) req.fields[k] = v.trim();
      });
      req.headers['Accept'] = 'application/json';
      final res = await http.Response.fromStream(await req.send());
      final data = json.decode(res.body);
      final ok = data is Map && data['success'] == true;
      final msg = (data is Map ? data['message'] : null)?.toString() ??
          (ok ? 'Saved' : 'Could not save');
      return (ok: ok, message: msg);
    } catch (_) {
      return (ok: false, message: 'Something went wrong. Please try again.');
    }
  }
}
