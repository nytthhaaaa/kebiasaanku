import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/detail_page.dart';
import 'package:kebiasaanku/state/habit_provider.dart';
import 'package:provider/provider.dart';

class _IntegrationHabitProvider extends HabitProvider {
  _IntegrationHabitProvider(this.habit) {
    memuat = false;
  }

  final Habit habit;

  @override
  List<Habit> get data => [habit];

  @override
  Future<void> tandai(Habit ignored) async {
    final tanggal = kunci(hariIni());
    if (!habit.selesai.remove(tanggal)) {
      habit.selesai.add(tanggal);
    }
    notifyListeners();
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('tandai selesai memperbarui detail kebiasaan', (tester) async {
    final habit = Habit(
      nama: 'Baca buku',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
    )..id = 1;
    final provider = _IntegrationHabitProvider(habit);

    await tester.pumpWidget(
      ChangeNotifierProvider<HabitProvider>.value(
        value: provider,
        child: MaterialApp(home: DetailPage(habit: habit)),
      ),
    );

    expect(find.text('Tandai selesai hari ini'), findsOneWidget);
    await tester.tap(find.text('Tandai selesai hari ini'));
    await tester.pumpAndSettle();

    expect(find.text('Batalkan centang'), findsOneWidget);
  });
}
