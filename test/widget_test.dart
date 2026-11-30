import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smk_puger_digital/core/app_theme.dart';
import 'package:smk_puger_digital/core/user_role.dart';
import 'package:smk_puger_digital/pages/auth/login_page.dart';
import 'package:smk_puger_digital/pages/auth/splash_screen.dart';
import 'package:smk_puger_digital/pages/guru/absensi_guru_page.dart';
import 'package:smk_puger_digital/pages/guru/guru_dashboard.dart';
import 'package:smk_puger_digital/pages/guru/input_modul_pdf_page.dart';
import 'package:smk_puger_digital/pages/guru/input_nilai_page.dart';
import 'package:smk_puger_digital/pages/guru/jadwal_mengajar_page.dart';
import 'package:smk_puger_digital/pages/guru/kelas_saya_page.dart';
import 'package:smk_puger_digital/pages/guru/monitoring_pkl_page.dart';
import 'package:smk_puger_digital/pages/guru/tugas_materi_page.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/akademik_pembelajaran_page.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/kepsek_dashboard.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/keuangan_layanan_page.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/kinerja_gtk_admin_page.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/laporan_persetujuan_page.dart';
import 'package:smk_puger_digital/pages/kepala_sekolah/ringkasan_kehadiran_page.dart';
import 'package:smk_puger_digital/pages/siswa/absensi_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/cbt_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/daftar_ulang_page.dart';
import 'package:smk_puger_digital/pages/siswa/ganti_sandi_page.dart';
import 'package:smk_puger_digital/pages/siswa/jadwal_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/magang_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/nilai_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/panduan_siswa_page.dart';
import 'package:smk_puger_digital/pages/siswa/siswa_dashboard.dart';
import 'package:smk_puger_digital/pages/tu/data_guru_page.dart';
import 'package:smk_puger_digital/pages/tu/data_siswa_page.dart';
import 'package:smk_puger_digital/pages/tu/jadwal_page.dart';
import 'package:smk_puger_digital/pages/tu/layanan_tu_page.dart';
import 'package:smk_puger_digital/pages/tu/manajemen_pengguna_page.dart';
import 'package:smk_puger_digital/pages/tu/master_akademik_tu_page.dart';
import 'package:smk_puger_digital/pages/tu/pengaturan_page.dart';
import 'package:smk_puger_digital/pages/tu/tu_dashboard.dart';
import 'package:smk_puger_digital/pages/wali_murid/akademik_belajar_page.dart';
import 'package:smk_puger_digital/pages/wali_murid/kehadiran_disiplin_page.dart';
import 'package:smk_puger_digital/pages/wali_murid/komunikasi_profil_page.dart';
import 'package:smk_puger_digital/pages/wali_murid/keuangan_transaksi_page.dart';
import 'package:smk_puger_digital/pages/wali_murid/wali_dashboard.dart';
import 'package:smk_puger_digital/widgets/academic_widgets.dart';

void main() {
  testWidgets(
      'SplashScreen menampilkan logo SMK berdiri tegak dengan loading lalu ke LoginPage',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(duration: Duration(milliseconds: 200)),
      ),
    );
    expect(
      find.ancestor(
        of: find.byType(Image),
        matching: find.byType(RotationTransition),
      ),
      findsNothing,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('SMKS PUGER JEMBER'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets(
      'LoginPage responsif di mobile sempit (360x740) dan desktop (1280x800)',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    expect(UserRole.values.length, 5);
    expect(find.byType(AcademicPageBackground), findsOneWidget);
    expect(find.text('SMKS PUGER JEMBER'), findsOneWidget);
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);

    tester.view.physicalSize = const Size(360, 740);
    await tester.pumpAndSettle();
    expect(find.text('SMKS PUGER JEMBER'), findsOneWidget);
    expect(find.text('Masuk sebagai (Hak Akses)'), findsNothing);
    expect(find.byIcon(Icons.person_outline), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(find.byIcon(Icons.login_rounded), findsNothing);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Semua 5 dashboard peran responsif di desktop (1280x820) dan mobile APK (360x740)',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);

    for (final page in const <Widget>[
      SiswaDashboard(),
      GuruDashboard(),
      TuDashboard(),
      KepsekDashboard(),
      WaliDashboard(),
    ]) {
      tester.view.physicalSize = const Size(1280, 820);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.pump();
      expect(find.byType(AcademicPageBackground), findsOneWidget);
      expect(find.byType(AcademicHeroBanner), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(tester.takeException(), isNull);

      tester.view.physicalSize = const Size(360, 740);
      await tester.pump();
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets(
      'Pengguna dapat kembali ke Beranda tanpa login ulang & konfirmasi keluar tampil',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(const MaterialApp(home: SiswaDashboard()));
    await tester.pumpAndSettle();

    // Pindah ke tab Jadwal & CBT melalui BottomNavigationBar
    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Jadwal & CBT'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Beranda'), findsWidgets);

    // Kembali langsung ke Beranda lewat tombol header tanpa logout
    await tester.tap(find.text('Beranda').first);
    await tester.pumpAndSettle();
    expect(find.byType(AcademicHeroBanner), findsOneWidget);

    // Tombol Keluar di pojok kanan atas AppBar dihapus; logout berada di menu Lainnya
    expect(find.byTooltip('Keluar'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Lainnya'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Keluar dari Akun'));
    await tester.tap(find.text('Keluar dari Akun'));
    await tester.pumpAndSettle();
    expect(find.text('Keluar dari Sesi?'), findsOneWidget);
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byType(SiswaDashboard), findsOneWidget);

    // Tombol Beranda di kanan atas AcademicSubPageScaffold telah dihapus
    await tester.pumpWidget(
      const MaterialApp(
        home: AcademicSubPageScaffold(
          title: 'Halaman Uji',
          body: Center(child: Text('Isi Halaman')),
        ),
      ),
    );
    expect(find.text('Beranda'), findsNothing);
    expect(find.byIcon(Icons.home_rounded), findsNothing);
  });

  testWidgets(
      'Jadwal tergabung dengan CBT dan halaman modul responsif tanpa overflow di mobile (360x740)',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    for (final page in const <Widget>[
      CbtSiswaPage(),
      AbsensiPage(autoOpenCamera: false),
      AbsensiGuruPage(autoOpenCamera: false),
      JadwalMengajarPage(),
      InputModulPdfPage(),
      TugasMateriPage(),
      LaporanPersetujuanPage(),
      LayananTuPage(),
      MasterAkademikTuPage(),
      NilaiSemesterPage(),
      InputNilaiPage(),
      ManajemenPenggunaPage(),
      AkademikPembelajaranPage(
        periode: 'Semester Ganjil 2026/2027',
        rombel: 'Semua Rombel',
      ),
      AkademikBelajarPage(
        namaAnak: 'Ahmad Fauzi Pratama',
        kelasAnak: 'XI AKL 1',
        rataRataNilai: '85,4',
        tugasAktif: '2 Tugas Aktif',
      ),
      KehadiranDisiplinPage(
        namaAnak: 'Ahmad Fauzi Pratama',
        kelasAnak: 'XI AKL 1',
        statusHariIni: 'Hadir',
        jamMasukPulang: 'Masuk 06:48 WIB',
        catatanSikap: 'Baik',
      ),
      KomunikasiProfilPage(
        namaAnak: 'Ahmad Fauzi Pratama',
        nisnAnak: '0084129910',
        kelasAnak: 'XI AKL 1',
        jurusanAnak: 'AKL',
        waliKelas: 'Yogiswara, S.E., Gr.',
      ),
    ]) {
      await tester.pumpWidget(MaterialApp(home: Scaffold(body: page)));
      await tester.pump();
      expect(find.byType(AcademicStatusBadge), findsWidgets);
      expect(
        tester.takeException(),
        isNull,
        reason: 'Layout overflow on ${page.runtimeType}',
      );
    }

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CbtSiswaPage())));
    await tester.pumpAndSettle();
    expect(find.byType(TabBarView), findsOneWidget);
    await tester.ensureVisible(find.text('Materi & Modul'));
    await tester.tap(find.text('Materi & Modul'));
    await tester.pumpAndSettle();
    expect(find.text('Unggah PDF Pengumpulan'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: GantiSandiPage(showAppBar: true)));
    await tester.pumpAndSettle();
    expect(find.text('Ganti Kata Sandi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AbsensiPage(autoOpenCamera: false)),
      ),
    );
    await tester.pump();
    expect(find.text('Absen Datang'), findsOneWidget);
    expect(find.text('Absen Pulang'), findsNothing);
    expect(find.text('Kamera'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'DataSiswaPage menyaring data siswa dan WaliDashboard mengunci data sebelum verifikasi NISN',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    // 1. DataSiswaPage tampil & dapat memfilter berdasarkan NISN
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: DataSiswaPage())));
    await tester.pumpAndSettle();
    expect(find.text('Ahmad Zeki Saputra'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '0084129910');
    await tester.pumpAndSettle();
    expect(find.text('Ahmad Zeki Saputra'), findsOneWidget);
    expect(find.text('Dewi Lestari'), findsNothing);
    expect(tester.takeException(), isNull);

    // 2. WaliDashboard mengunci data siswa & pelanggaran sebelum verifikasi NISN
    await tester.pumpWidget(const MaterialApp(home: WaliDashboard()));
    await tester.pumpAndSettle();
    expect(find.text('Data Siswa & Catatan Pelanggaran Terkunci'), findsOneWidget);
    expect(find.text('Terlambat Apel Pagi (07:10 WIB)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'PengaturanPage terpecah per tab tanpa overflow di mobile (360x740)',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    for (final section in PengaturanSection.values) {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: PengaturanPage(initialSection: section))),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'Seluruh subhalaman, tab, dan dialog CBT dengan keyboard aman di mobile APK (360x740)',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    for (final page in const <Widget>[
      MagangPage(initialTab: 0),
      MagangPage(initialTab: 1),
      DaftarUlangPage(initialTab: 0),
      DaftarUlangPage(initialTab: 1),
      KelasSayaPage(),
      MonitoringPklPage(),
      JadwalPelajaranPage(),
      PanduanSiswaPage(),
      JadwalPage(),
      DataGuruPage(),
      KeuanganTransaksiPage(
        nisn: '0084129910',
        namaAnak: 'Ahmad Zeki Saputra',
        kelasAnak: 'XI AKL 1',
        tagihanSpp: 'Belum Lunas',
        saldoUangSaku: 'Rp 150.000',
      ),
      RingkasanKehadiranPage(
        periode: 'Semester Ganjil 2026/2027',
        rombel: 'Semua Rombel',
      ),
      KeuanganLayananPage(
        periode: 'Semester Ganjil 2026/2027',
        rombel: 'Semua Rombel',
      ),
      KinerjaGtkAdminPage(
        periode: 'Semester Ganjil 2026/2027',
        rombel: 'Semua Rombel',
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: page),
        ),
      );
      await tester.pumpAndSettle();
      final err = tester.takeException();
      expect(
        err,
        isNull,
        reason: 'Mobile APK overflow on $page: $err',
      );
    }

    // Pastikan Absensi tidak memalsukan status Dalam Area Sekolah sebelum GPS tervalidasi
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: AbsensiPage(autoOpenCamera: false)),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Dalam Area Sekolah'), findsNothing);
    expect(tester.takeException(), isNull);

    // Uji dialog Token CBT saat keyboard terbuka (viewInsets bottom 290) + pesan error
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              size: const Size(360, 740),
              viewInsets: const EdgeInsets.only(bottom: 290),
            ),
            child: const Scaffold(body: CbtSiswaPage()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ujian CBT (Token Wali)'));
    await tester.tap(find.text('Ujian CBT (Token Wali)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Masukkan Token').first);
    await tester.tap(find.text('Masukkan Token').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mulai CBT Layar Penuh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Token tidak valid'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Beranda Siswa & Guru ringkas tanpa Data Pribadi dan hanya 5 role aktif',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;

    expect(UserRole.values.length, 5);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SiswaDashboard(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menu Cepat Belajar'), findsOneWidget);
    expect(find.text('Data Pribadi'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Lainnya'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil Saya (Data Pribadi & Akademik)'));
    await tester.pumpAndSettle();
    expect(find.text('Data Pribadi'), findsOneWidget);
    expect(find.text('Data Akademik & PKL'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: AppTheme.light,
        home: const GuruDashboard(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Menu Cepat Mengajar'), findsOneWidget);
    expect(find.text('Dashboard Guru'), findsOneWidget);
    expect(find.text('Wali Kelas Aktif'), findsNothing);
    expect(find.text('NIP / ID Guru'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
