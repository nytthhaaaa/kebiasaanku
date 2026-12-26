import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/detail_page.dart';
import 'package:kebiasaanku/pages/pengaturan_page.dart';
import 'package:kebiasaanku/state/habit_provider.dart';
import 'package:kebiasaanku/state/pengaturan_state.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HabitProvider extends HabitProvider {
  _HabitProvider(this._data);

  List<Habit> _data;

  @override
  List<Habit> get data => List.unmodifiable(_data);

  void gantiData(List<Habit> data) {
    _data = data;
    notifyListeners();
  }
}

void main() {
  testWidgets('detail menampilkan ringkasan kebiasaan dan streak', (
    tester,
  ) async {
    final habit = Habit(
      nama: 'Baca buku',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
      selesai: {kunci(hariIni())},
    )..id = 1;
    final provider = _HabitProvider([habit]);

    await tester.pumpWidget(
      ChangeNotifierProvider<HabitProvider>(
        create: (_) => provider,
        child: MaterialApp(home: DetailPage(habit: habit)),
      ),
    );

    expect(find.text('Baca buku'), findsOneWidget);
    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('Total selesai'), findsOneWidget);
    expect(find.text('${hariIni().day}'), findsOneWidget);

    final versiTerbaru = Habit(
      nama: 'Belajar bahasa',
      warna: 0,
      hari: {1, 2, 3, 4, 5, 6, 7},
      selesai: {kunci(hariIni())},
    )..id = habit.id;
    provider.gantiData([versiTerbaru]);
    await tester.pumpAndSettle();

    expect(find.text('Belajar bahasa'), findsOneWidget);
    expect(find.text('Baca buku'), findsNothing);
  });

  testWidgets('pengaturan menampilkan preferensi dan tombol keluar', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = PengaturanState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: PengaturanPage()),
      ),
    );

    expect(find.text('Tema gelap'), findsOneWidget);
    expect(find.text('Pengingat harian'), findsOneWidget);
    expect(find.text('Notifikasi push'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);
  });

  testWidgets('mengubah tema gelap menyimpan preferensi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = PengaturanState();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: state,
        child: const MaterialApp(home: PengaturanPage()),
      ),
    );
    await tester.tap(find.byType(SwitchListTile).first);
    await tester.pumpAndSettle();

    expect(state.temaGelap, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('tema_gelap'), isTrue);
  });

  testWidgets('aksi keluar meminta konfirmasi sebelum dijalankan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var keluar = false;

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => PengaturanState(),
        child: MaterialApp(
          home: PengaturanPage(
            onKeluar: () async {
              keluar = true;
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Keluar dari akun?'), findsOneWidget);
    expect(keluar, isFalse);
    await tester.tap(find.text('Keluar').last);
    await tester.pumpAndSettle();

    expect(keluar, isTrue);
  });
}
