import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/pages/daftar_page.dart';
import 'package:kebiasaanku/state/akun_provider.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final kunciForm = GlobalKey<FormState>();
  final email = TextEditingController();
  final sandi = TextEditingController();

  @override
  void dispose() {
    email.dispose();
    sandi.dispose();
    super.dispose();
  }

  Future<void> masuk() async {
    if (!kunciForm.currentState!.validate()) return;
    final pesanLayar = ScaffoldMessenger.of(context);
    final galat = await context.read<AkunProvider>().masuk(
      email.text.trim(),
      sandi.text,
    );
    if (galat != null) {
      pesanLayar.showSnackBar(SnackBar(content: Text(galat)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final proses = context.select<AkunProvider, bool>((a) => a.proses);
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: Form(
        key: kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Image.asset('assets/logo.png', height: 120),
            const SizedBox(height: 24),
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
            const SizedBox(height: 24),
            FilledButton(
              onPressed: proses ? null : masuk,
              child: Text(proses ? 'Memproses...' : 'Masuk'),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DaftarPage()),
              ),
              child: const Text('Belum punya akun? Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}
