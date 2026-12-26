import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/state/akun_provider.dart';
import 'package:provider/provider.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final kunciForm = GlobalKey<FormState>();
  final email = TextEditingController();
  final sandi = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    sandi.dispose();
    super.dispose();
  }

  Future<void> daftar() async {
    if (!kunciForm.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final pesanLayar = ScaffoldMessenger.of(context);
    final galat = await context.read<AkunProvider>().daftar(
      email.text.trim(),
      sandi.text,
    );
    if (galat == null) {
      navigator.pop();
    } else {
      pesanLayar.showSnackBar(SnackBar(content: Text(galat)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final proses = context.select<AkunProvider, bool>((a) => a.proses);
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar akun')),
      body: Form(
        key: kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) =>
                  v == null || !v.contains('@') ? 'Email tidak valid' : null,
            ),
            TextFormField(
              controller: sandi,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Kata sandi'),
              validator: (v) =>
                  v == null || v.length < 6 ? 'Minimal 6 karakter' : null,
            ),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
              validator: (v) =>
                  v != sandi.text ? 'Kata sandi tidak sama' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: proses ? null : daftar,
              child: Text(proses ? 'Memproses...' : 'Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
