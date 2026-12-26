import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/models/quote.dart';
import 'package:kebiasaanku/services/quote_service.dart';

class KartuKutipan extends StatefulWidget {
  const KartuKutipan({super.key});

  @override
  State<KartuKutipan> createState() => _KartuKutipanState();
}

class _KartuKutipanState extends State<KartuKutipan>
    with AutomaticKeepAliveClientMixin {
  final service = QuoteService();
  late Future<Quote> kutipan = service.ambil();

  @override
  bool get wantKeepAlive => true;

  void muatUlang() {
    setState(() {
      kutipan = service.ambil();
    });
  }

  Future<void> bagikan(Quote q) async {
    var pesan = 'Gagal mengirim kutipan';
    try {
      if (await service.bagikan(q)) pesan = 'Kutipan terkirim (simulasi)';
    } catch (_) {}
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Quote>(
          future: kutipan,
          builder: (context, hasil) {
            if (hasil.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (hasil.hasError) {
              return Column(
                children: [
                  const Text('Kutipan gagal dimuat. Periksa internetmu.'),
                  TextButton(
                    onPressed: muatUlang,
                    child: const Text('Coba lagi'),
                  ),
                ],
              );
            }
            final q = hasil.data!;
            if (q.isi.isEmpty) return const Text('Belum ada kutipan');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.isi,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 4),
                Text(q.penulis),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: 'Kutipan baru',
                      icon: const Icon(Icons.refresh),
                      onPressed: muatUlang,
                    ),
                    IconButton(
                      tooltip: 'Kirim',
                      icon: const Icon(Icons.send),
                      onPressed: () => bagikan(q),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
