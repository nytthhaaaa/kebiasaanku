import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:kebiasaanku/models/quote.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuoteService {
  static const _batas = Duration(seconds: 8);
  static const _kunci = 'kutipan_terakhir';

  // GET. Kalau gagal atau offline, pakai kutipan terakhir yang tersimpan.
  Future<Quote> ambil() async {
    final p = await SharedPreferences.getInstance();
    try {
      final r = await http
          .get(Uri.parse('https://dummyjson.com/quotes/random'))
          .timeout(_batas);
      if (r.statusCode != 200) throw Exception('Status ${r.statusCode}');
      final asli = Quote.fromJson(jsonDecode(r.body));
      final q = Quote(isi: await _terjemahkan(asli.isi), penulis: asli.penulis);
      await p.setString(_kunci, jsonEncode(q.toJson()));
      return q;
    } catch (_) {
      final lama = p.getString(_kunci);
      if (lama == null) rethrow;
      return Quote.fromJson(jsonDecode(lama));
    }
  }

  // Inggris ke Indonesia. Kalau gagal, kembalikan teks aslinya.
  Future<String> _terjemahkan(String teks) async {
    try {
      final alamat = Uri.https('api.mymemory.translated.net', '/get', {
        'q': teks,
        'langpair': 'en|id',
      });
      final r = await http.get(alamat).timeout(_batas);
      final j = jsonDecode(r.body);
      if (r.statusCode != 200 || '${j['responseStatus']}' != '200') return teks;
      return j['responseData']['translatedText'] as String;
    } catch (_) {
      return teks;
    }
  }

  // POST simulasi: JSONPlaceholder tidak benar-benar menyimpan data.
  Future<bool> bagikan(Quote q) async {
    final r = await http
        .post(
          Uri.parse('https://jsonplaceholder.typicode.com/posts'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(q.toJson()),
        )
        .timeout(_batas);
    return r.statusCode == 201;
  }
}