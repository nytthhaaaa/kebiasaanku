import 'package:material_ui/material_ui.dart';
import 'package:kebiasaanku/pages/home_page.dart';
import 'package:kebiasaanku/pages/login_page.dart';
import 'package:kebiasaanku/state/akun_provider.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final masuk = context.select<AkunProvider, bool>((a) => a.user != null);
    return masuk ? const HomePage() : const LoginPage();
  }
}
