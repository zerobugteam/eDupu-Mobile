import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/app_colors.dart';
import '../../services/cbt_modul_store.dart';
import '../../services/exam_security.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';
import 'jadwal_siswa_page.dart';

class CbtSiswaPage extends StatefulWidget {
  const CbtSiswaPage({super.key});

  @override
  State<CbtSiswaPage> createState() => _CbtSiswaPageState();
}

class _CbtSiswaPageState extends State<CbtSiswaPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final CbtModulStore _store = CbtModulStore.instance;
  final SchoolDataStore _schoolStore = SchoolDataStore.instance;
  String _searchModul = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _store.addListener(_onStoreChanged);
    _schoolStore.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _schoolStore.removeListener(_onStoreChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  void _bukaDialogTokenCbt(CbtExamPacket packet) {
    if (packet.terkunci) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ujian terkunci karena melebihi batas 3 kali kesempatan pelanggaran. Hubungi Wali Kelas.',
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final tokenCtrl = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              title: Text('Masuk CBT • ${packet.mapel}'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      packet.judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Aturan Ketat Ujian CBT:',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              color: Color(0xFF92400E),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '• Wajib memasukkan Token resmi CBT dari TU atau Wali Kelas.\n'
                            '• Ujian terbuka Layar Penuh (Fullscreen) tanpa bisa membuka tab lain.\n'
                            '• Diberi maksimal ${packet.maxPelanggaran} kali kesempatan pelanggaran (sisa: ${packet.sisaKesempatan}x).',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF92400E),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: tokenCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: InputDecoration(
                        labelText: 'Token CBT: ${packet.mapel}',
                        hintText:
                            'Contoh Token: ${_schoolStore.getTokenCbt(mapel: packet.mapel, kelas: packet.kelas)}',
                        prefixIcon: const Icon(Icons.vpn_key_rounded),
                        errorText: errorMsg,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    final input = tokenCtrl.text.trim().toUpperCase();
                    final tokenResmi = _schoolStore.getTokenCbt(
                      mapel: packet.mapel,
                      kelas: packet.kelas,
                    );
                    final tokenValid =
                        input == packet.tokenWaliKelas.toUpperCase() ||
                            input == tokenResmi.toUpperCase();
                    if (!tokenValid) {
                      setDialogState(() {
                        errorMsg =
                            'Token tidak valid untuk ${packet.mapel} (${packet.kelas}). Masukkan token resmi: $tokenResmi';
                      });
                      return;
                    }
                    Navigator.pop(ctx);
                    Navigator.of(this.context).push(
                      MaterialPageRoute(
                        builder: (_) => _CbtLockedExamScreen(packet: packet),
                      ),
                    );
                  },
                  icon: const Icon(Icons.fullscreen_rounded, size: 18),
                  label: const Text('Mulai CBT Layar Penuh'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _bukaPreviewModul(ModulBelajarItem modul) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(modul.judul),
          content: SizedBox(
            width: 560,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      AcademicStatusBadge(
                        status: 'Sudah Diunggah',
                        compact: true,
                      ),
                      Chip(
                        label: Text(
                          modul.kategori,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${modul.mataPelajaran} • Kelas ${modul.kelas}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Berkas PDF: ${modul.namaFile} (${modul.tanggalUpload})',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                  const Divider(height: 20),
                  Text(
                    modul.ringkasanIsi,
                    style: const TextStyle(fontSize: 13.5, height: 1.45),
                  ),
                  if (modul.pdfBytes != null) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 320,
                      child: PdfPreview(
                        build: (_) async => modul.pdfBytes!,
                        canChangeOrientation: false,
                        canChangePageFormat: false,
                        allowPrinting: true,
                        allowSharing: false,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _unggahPdfPengumpulanModul(ModulBelajarItem modul) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final picked = result.files.first;
      _store.kumpulkanPdfModul(
        modulId: modul.id,
        namaFile: picked.name,
        bytes: picked.bytes,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'PDF pengumpulan "${picked.name}" untuk ${modul.judul} berhasil diunggah.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih file PDF pengumpulan.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _unggahPdfPengumpulanTugas(TugasSiswaItem tugas) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final picked = result.files.first;
      _schoolStore.kumpulkanTugas(
        tugas.id,
        'PDF Pengumpulan: ${picked.name} • Menunggu Penilaian Guru',
        namaFilePdf: picked.name,
        pdfBytes: picked.bytes,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tugas "${tugas.judul}" dikumpulkan dengan PDF "${picked.name}".',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih file PDF pengumpulan.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    final horizPad = isMobile ? 12.0 : 20.0;
    final modulTersaring = _store.daftarModul.where((m) {
      final q = _searchModul.trim().toLowerCase();
      if (q.isEmpty) return true;
      return m.judul.toLowerCase().contains(q) ||
          m.mataPelajaran.toLowerCase().contains(q) ||
          m.kategori.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        // Tab Header Pinned & Modern
        Padding(
          padding: EdgeInsets.fromLTRB(
            horizPad,
            isMobile ? 8 : 12,
            horizPad,
            8,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TabBar(
                  controller: _tabController,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.muted,
                  indicatorColor: AppColors.primary,
                  isScrollable: isMobile,
                  indicatorWeight: 3,
                  labelStyle: TextStyle(
                    fontSize: isMobile ? 12 : 13,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: const [
                    Tab(
                      icon: Icon(Icons.calendar_month_rounded, size: 18),
                      text: 'Jadwal Pembelajaran',
                    ),
                    Tab(
                      icon: Icon(Icons.vpn_key_rounded, size: 18),
                      text: 'Ujian CBT (Token Wali)',
                    ),
                    Tab(
                      icon: Icon(Icons.menu_book_rounded, size: 18),
                      text: 'Materi & Modul',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Smooth Expanded TabBarView (Native Scroll)
        Expanded(
          child: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: JADWAL PEMBELAJARAN TERPADU
          const JadwalPelajaranPage(embedded: true),

          // TAB 2: DAFTAR CBT
          ListView.separated(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(horizPad, 8, horizPad, 100),
            itemCount: _store.daftarCbt.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final packet = _store.daftarCbt[i];
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: AcademicSectionCard(
                    title: packet.judul,
                    subtitle:
                        '${packet.mapel} • ${packet.kelas} • ${packet.durasiMenit} Menit',
                    icon: Icons.quiz_rounded,
                    accentColor:
                        packet.terkunci ? AppColors.danger : AppColors.primary,
                    trailing: AcademicStatusBadge(
                      status: packet.statusSoal,
                      compact: true,
                    ),
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AcademicStatusBadge(
                            status: 'Kesempatan: ${packet.sisaKesempatan}/${packet.maxPelanggaran}',
                            toneOverride: packet.sisaKesempatan <= 1
                                ? AcademicTone.danger
                                : AcademicTone.info,
                            iconOverride: Icons.shield_outlined,
                            compact: true,
                          ),
                          if (packet.acakSoal)
                            const AcademicStatusBadge(
                              status: 'Soal Diacak',
                              compact: true,
                            ),
                          if (packet.namaFilePdf != null)
                            AcademicStatusBadge(
                              status: 'PDF: ${packet.namaFilePdf}',
                              toneOverride: AcademicTone.success,
                              iconOverride: Icons.picture_as_pdf_rounded,
                              compact: true,
                            ),
                          if (packet.nilaiTerakhir != null)
                            AcademicStatusBadge(
                              status: 'Nilai: ${packet.nilaiTerakhir}',
                              toneOverride: packet.nilaiTerakhir! >= 75
                                  ? AcademicTone.success
                                  : AcademicTone.warning,
                              compact: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          const Text(
                            'Wajib token dari Wali Kelas • Dilarang pindah tab',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.muted,
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: packet.terkunci
                                ? null
                                : () => _bukaDialogTokenCbt(packet),
                            icon: const Icon(Icons.vpn_key_rounded, size: 16),
                            label: Text(
                              packet.terkunci
                                  ? 'Terkunci'
                                  : packet.selesai
                                      ? 'Ulangi CBT'
                                      : 'Masukkan Token',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // TAB 3: MATERI, BANK SOAL & TUGAS SISWA
          ListView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(horizPad, 8, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        onChanged: (v) => setState(() => _searchModul = v),
                        decoration: InputDecoration(
                          hintText:
                              'Cari modul PDF atau bank soal latihan dari guru...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          isDense: true,
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (modulTersaring.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: Text(
                              'Belum ada modul atau soal yang sesuai.',
                              style: TextStyle(color: AppColors.muted),
                            ),
                          ),
                        )
                      else
                        for (final m in modulTersaring)
                          Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.picture_as_pdf_rounded,
                                      color: Colors.redAccent,
                                      size: 28,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.judul,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          Text(
                                            '${m.mataPelajaran} • ${m.kelas} • ${m.namaFile}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                if (m.namaFilePengumpulan != null) ...[
                                  Text(
                                    'PDF Pengumpulan: ${m.namaFilePengumpulan} (${m.waktuPengumpulan ?? 'Terunggah'})',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                ],
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                  children: [
                                    AcademicStatusBadge(
                                      status: m.namaFilePengumpulan != null
                                          ? 'Selesai'
                                          : 'Sudah Diunggah',
                                      compact: true,
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        OutlinedButton.icon(
                                          onPressed: () =>
                                              _bukaPreviewModul(m),
                                          icon: const Icon(
                                            Icons.menu_book_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                              'Buka Modul / Soal'),
                                        ),
                                        FilledButton.icon(
                                          onPressed: () =>
                                              _unggahPdfPengumpulanModul(m),
                                          icon: const Icon(
                                            Icons.picture_as_pdf_rounded,
                                            size: 16,
                                          ),
                                          label: Text(
                                            m.namaFilePengumpulan != null
                                                ? 'Ganti PDF Pengumpulan'
                                                : 'Unggah PDF Pengumpulan',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      const Divider(height: 24),
                      const Text(
                        'Tugas Pembelajaran Siswa',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      for (final t in _schoolStore.daftarTugas)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      t.judul,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: AcademicStatusBadge(
                                      status: t.status,
                                      compact: true,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${t.mapel} • ${t.kelas} • Tenggat: ${t.tenggat}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.deskripsi,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.muted,
                                ),
                              ),
                              if (t.catatanPengumpulan != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  t.catatanPengumpulan!,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    FilledButton.icon(
                                      onPressed: () =>
                                          _unggahPdfPengumpulanTugas(t),
                                      icon: const Icon(
                                        Icons.picture_as_pdf_rounded,
                                        size: 16,
                                      ),
                                      label: Text(
                                        t.namaFilePdfPengumpulan != null
                                            ? 'Ganti PDF Pengumpulan'
                                            : 'Unggah PDF Pengumpulan',
                                      ),
                                    ),
                                    if (t.status != 'Selesai')
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          _schoolStore.kumpulkanTugas(
                                            t.id,
                                            'Dikumpulkan via Portal Murid • Menunggu Penilaian Guru',
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Tugas "${t.judul}" berhasil dikumpulkan.',
                                              ),
                                              backgroundColor:
                                                  AppColors.success,
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.upload_file_rounded,
                                          size: 16,
                                        ),
                                        label: const Text('Tandai Selesai'),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  ],
);
  }
}

class _CbtLockedExamScreen extends StatefulWidget {
  final CbtExamPacket packet;

  const _CbtLockedExamScreen({required this.packet});

  @override
  State<_CbtLockedExamScreen> createState() => _CbtLockedExamScreenState();
}

class _CbtLockedExamScreenState extends State<_CbtLockedExamScreen>
    with WidgetsBindingObserver {
  final CbtModulStore _store = CbtModulStore.instance;
  final Map<int, int> _jawaban = {};
  late final List<CbtQuestion> _soalTersusun;
  late int _sisaDetik;
  Timer? _countdownTimer;
  VoidCallback? _detachWebGuard;
  DateTime? _lastViolationTime;
  bool _sudahSelesai = false;

  @override
  void initState() {
    super.initState();
    _soalTersusun = List<CbtQuestion>.from(widget.packet.daftarSoal);
    if (widget.packet.acakSoal) {
      _soalTersusun.shuffle();
    }
    _sisaDetik = widget.packet.durasiMenit * 60;
    WidgetsBinding.instance.addObserver(this);
    enterExamFullscreen();
    _detachWebGuard = attachWebTabGuard(_handleSecurityViolation);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _sudahSelesai) return;
      if (_sisaDetik <= 1) {
        _kumpulkanUjian(otomatis: true);
      } else {
        setState(() => _sisaDetik -= 1);
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _detachWebGuard?.call();
    WidgetsBinding.instance.removeObserver(this);
    exitExamFullscreen();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _handleSecurityViolation();
    }
  }

  void _handleSecurityViolation() {
    if (!mounted || _sudahSelesai) return;
    final now = DateTime.now();
    if (_lastViolationTime != null &&
        now.difference(_lastViolationTime!).inMilliseconds < 1200) {
      return;
    }
    _lastViolationTime = now;

    final terkunci = _store.catatPelanggaranCbt(widget.packet.id);
    if (terkunci) {
      _kumpulkanUjian(karenaPelanggaran: true);
      return;
    }

    setState(() {});
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.danger),
            SizedBox(width: 8),
            Text('Peringatan Pelanggaran CBT'),
          ],
        ),
        content: Text(
          'Sistem mendeteksi perpindahan tab / keluar dari layar penuh!\n\n'
          'Pelanggaran tercatat: ${widget.packet.pelanggaran} dari ${widget.packet.maxPelanggaran} kali kesempatan.\n'
          'Sisa kesempatan Anda: ${widget.packet.sisaKesempatan} kali lagi sebelum ujian dikunci otomatis.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              enterExamFullscreen();
            },
            child: const Text('Kembali ke Layar Penuh'),
          ),
        ],
      ),
    );
  }

  int _hitungSkor() {
    final soal = _soalTersusun;
    if (soal.isEmpty) return 100;
    int benar = 0;
    for (int i = 0; i < soal.length; i++) {
      if (_jawaban[i] == soal[i].indeksBenar) {
        benar += 1;
      }
    }
    return ((benar / soal.length) * 100).round();
  }

  void _kumpulkanUjian({
    bool otomatis = false,
    bool karenaPelanggaran = false,
  }) {
    if (_sudahSelesai) return;
    _sudahSelesai = true;
    _countdownTimer?.cancel();
    final skor = _hitungSkor();
    _store.selesaikanCbt(
      widget.packet.id,
      skor,
      karenaPelanggaran: karenaPelanggaran,
    );
    exitExamFullscreen();

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(
          karenaPelanggaran
              ? 'Ujian Dikunci (${widget.packet.maxPelanggaran}x Pelanggaran)'
              : otomatis
                  ? 'Waktu Ujian Habis'
                  : 'Ujian CBT Selesai',
        ),
        content: Text(
          karenaPelanggaran
              ? 'Anda telah mencapai batas ${widget.packet.maxPelanggaran} kali pelanggaran keluar layar penuh/pindah tab. Jawaban dikumpulkan otomatis dengan skor: $skor.'
              : 'Jawaban CBT Anda berhasil disimpan.\nNilai Sementara: $skor',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pop();
            },
            child: const Text('Tutup & Kembali'),
          ),
        ],
      ),
    );
  }

  void _bukaNaskahPdfCbt() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.picture_as_pdf_rounded,
                        color: Colors.redAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.packet.namaFilePdf ?? 'Naskah Soal CBT.pdf',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                Expanded(
                  child: widget.packet.pdfBytes != null
                      ? PdfPreview(
                          build: (_) async => widget.packet.pdfBytes!,
                          canChangeOrientation: false,
                          canChangePageFormat: false,
                          allowPrinting: false,
                          allowSharing: false,
                        )
                      : Center(
                          child: Text(
                            'Naskah PDF "${widget.packet.namaFilePdf}" dilampirkan oleh guru sebagai referensi soal CBT pada lembar ini.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String get _formatWaktu {
    final m = (_sisaDetik ~/ 60).toString().padLeft(2, '0');
    final s = (_sisaDetik % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final soal = _soalTersusun;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleSecurityViolation();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFF0F294A),
          foregroundColor: Colors.white,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.packet.judul,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Mode Layar Penuh Terkunci • Sisa Kesempatan: ${widget.packet.sisaKesempatan}/${widget.packet.maxPelanggaran}',
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _formatWaktu,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Pengawasan Aktif: Pelanggaran ${widget.packet.pelanggaran}/${widget.packet.maxPelanggaran} • Dilarang pindah tab atau keluar fullscreen',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFB91C1C),
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (widget.packet.namaFilePdf != null)
                                OutlinedButton.icon(
                                  onPressed: _bukaNaskahPdfCbt,
                                  icon: const Icon(Icons.picture_as_pdf_rounded,
                                      size: 16, color: Colors.redAccent),
                                  label: const Text('Lihat PDF Soal'),
                                ),
                              TextButton(
                                onPressed: _handleSecurityViolation,
                                child: const Text('Uji Peringatan Tab'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (int i = 0; i < soal.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Soal ${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              soal[i].pertanyaan,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Column(
                              children: [
                                for (int j = 0; j < soal[i].pilihan.length; j++)
                                  RadioListTile<int>(
                                    value: j,
                                    groupValue: _jawaban[i],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _jawaban[i] = val);
                                      }
                                    },
                                    contentPadding: EdgeInsets.zero,
                                    dense: true,
                                    title: Text(
                                      soal[i].pilihan[j],
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 6),
                    FilledButton.icon(
                      onPressed: () => _kumpulkanUjian(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: AppColors.success,
                      ),
                      icon: const Icon(Icons.task_alt_rounded),
                      label: const Text('Selesai & Kumpulkan Jawaban CBT'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
