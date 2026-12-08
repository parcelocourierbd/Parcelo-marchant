import 'package:translator/translator.dart';

class TextTranslator {
  final GoogleTranslator _translator;

  TextTranslator(this._translator);

   Future<String> translateText(String text, {String from = 'en', String to = 'it'}) async {
    final translation = await _translator.translate(text, from: from, to: to);
    return translation.toString();
  }
}
