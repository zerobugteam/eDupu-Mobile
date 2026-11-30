import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../services/cbt_modul_store.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class JadwalItem {
  final String hari;
  final String jam;
  final String mataPelajaran;
  final String kelas;
  final String ruang;
  final String agendaDeadline;
  final String status;

  const JadwalItem({
    required this.hari,
    required this.jam,
    required this.mataPelajaran,
    required this.kelas,
    required this.ruang,
    required this.agendaDeadline,
    required this.status,
  });
}

class SoalUjianItem {
  final String id;
  final String jenis;
  final String mapel;
  final String kelas;
  String statusSoal;
  String? namaFilePdf;

  SoalUjianItem({
    required this.id,
    required this.jenis,
    required this.mapel,
    required this.kelas,
    required this.statusSoal,
    this.namaFilePdf,
  });
}

class PklItem {
  final String nama;
  final String dudi;
  final String pembimbing;
  final String status;

  PklItem(
      {required this.nama,
      required this.dudi,
      required this.pembimbing,
      required this.status});
}

class JadwalMengajarPage extends StatefulWidget {
  const JadwalMengajarPage({super.key});

  @override
  State<JadwalMengajarPage> createState() => _JadwalMengajarPageState();
}

class _JadwalMengajarPageState extends State<JadwalMengajarPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedHari = 'Senin';
  final List<String> _daftarHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat'
  ];

  final List<JadwalItem> _semuaJadwal = [
    const JadwalItem(
      hari: 'Senin',
      jam: '07:00 - 09:30 WIB',
      mataPelajaran: 'Akuntansi Keuangan',
      kelas: 'XI AKL 1',
      ruang: 'Lab. Akuntansi Digital AKL',
      agendaDeadline: 'Batas Kumpul Tugas Modul 2 (Besok)',
      status: 'Selesai',
    ),
    const JadwalItem(
      hari: 'Selasa',
      jam: '07:00 - 09:30 WIB',
      mataPelajaran: 'Komputer Akuntansi (MYOB & Accurate)',
      kelas: 'XI AKL 1',
      ruang: 'Lab. Akuntansi Digital AKL',
      agendaDeadline: 'Upload Soal UTS Semester Ganjil',
      status: 'Berlangsung',
    ),
  ];

  final CbtModulStore _store = CbtModulStore.instance;

  final List<PklItem> _dudiList = [
    PklItem(
        nama: 'Ahmad Zeki S.',
        dudi: 'Koperasi Jasa Keuangan & BPR Puger Jember',
        pembimbing: 'Yogiswara, S.E., Gr.',
        status: 'Aktif / Jurnal Terisi'),
    PklItem(
        nama: 'Dewi Lestari',
        dudi: 'Biro Perjalanan Wisata Nusantara Jember',
        pembimbing: 'Lalitya Nindita Sahenda, S.Par.',
        status: 'Aktif / Jurnal Terisi'),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _store.addListener(_onStoreUpdate);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreUpdate);
    _tabController.dispose();
    super.dispose();
  }

  void _onStoreUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _unggahPdfSoal(CbtExamPacket soal) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final picked = result.files.first;
        _store.unggahPdfCbt(
          cbtId: soal.id,
          namaFilePdf: picked.name,
          bytes: picked.bytes,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF soal CBT "${picked.name}" diunggah & siap diakses via token ${soal.tokenWaliKelas}.',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memilih file PDF.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  String _buatTokenAcak() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    final suffix = List.generate(4, (_) => chars[rand.nextInt(chars.length)])
        .join();
    return 'PUGER-$suffix';
  }

  void _dialogBuatSoal(BuildContext context) {
    final judulCtrl = TextEditingController();
    String kelasTerpilih = 'XI AKL 1';
    final tokenCtrl = TextEditingController(
      text: SchoolDataStore.instance.getTokenCbtKelas(kelasTerpilih),
    );
    String jenisTerpilih = 'Soal Pembelajaran / Kuis CBT';
    String mapelTerpilih = 'Akuntansi Keuangan';
    String? namaPdf;
    Uint8List? bytesPdf;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              title: const Text('Buat Soal CBT & Upload PDF'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: judulCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Judul Ujian CBT / Topik',
                          hintText: 'Contoh: CBT Evaluasi Neraca Lajur',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: jenisTerpilih,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Evaluasi CBT',
                        ),
                        items: const [
                          'Soal Pembelajaran / Kuis CBT',
                          'Pembuatan Soal UTS CBT',
                          'Pembuatan Soal UAS CBT',
                        ]
                            .map((s) =>
                                DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setDialogState(() => jenisTerpilih = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: mapelTerpilih,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Mata Pelajaran',
                        ),
                        selectedItemBuilder: (context) => const [
                          'Akuntansi Keuangan',
                          'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
                          'Komputer Akuntansi (MYOB & Accurate)',
                          'Teknologi Perkantoran & Kearsipan Digital',
                          'Perencanaan & Pengelolaan Perjalanan Wisata',
                          'Pengolahan & Penyajian Makanan Kontinental',
                        ]
                            .map((m) => Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    m,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        items: const [
                          'Akuntansi Keuangan',
                          'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
                          'Komputer Akuntansi (MYOB & Accurate)',
                          'Teknologi Perkantoran & Kearsipan Digital',
                          'Perencanaan & Pengelolaan Perjalanan Wisata',
                          'Pengolahan & Penyajian Makanan Kontinental',
                        ]
                            .map((m) =>
                                DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() {
                              mapelTerpilih = v;
                              tokenCtrl.text = SchoolDataStore.instance
                                  .getTokenCbt(mapel: v, kelas: kelasTerpilih);
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: kelasTerpilih,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Kelas',
                              ),
                              items: SchoolDataStore.instance.daftarPilihanKelas
                                  .map((k) => DropdownMenuItem(
                                      value: k, child: Text(k)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setDialogState(() {
                                    kelasTerpilih = v;
                                    tokenCtrl.text = SchoolDataStore.instance
                                        .getTokenCbt(
                                            mapel: mapelTerpilih, kelas: v);
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: tokenCtrl,
                              decoration: InputDecoration(
                                labelText: 'Token Wali Kelas',
                                suffixIcon: IconButton(
                                  tooltip: 'Acak Token',
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 18),
                                  onPressed: () => setDialogState(
                                    () => tokenCtrl.text = _buatTokenAcak(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final res = await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: ['pdf'],
                            withData: true,
                          );
                          if (res != null && res.files.isNotEmpty) {
                            setDialogState(() {
                              namaPdf = res.files.first.name;
                              bytesPdf = res.files.first.bytes;
                            });
                          }
                        },
                        icon: const Icon(Icons.picture_as_pdf_rounded,
                            color: Colors.redAccent),
                        label: Text(
                          namaPdf ?? 'Upload File PDF Soal CBT (Opsional)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    final judul = judulCtrl.text.trim().isEmpty
                        ? '$jenisTerpilih • $mapelTerpilih'
                        : judulCtrl.text.trim();
                    final token = tokenCtrl.text.trim().isEmpty
                        ? _buatTokenAcak()
                        : tokenCtrl.text.trim().toUpperCase();
                    _store.buatPaketCbtBaru(
                      judul: judul,
                      jenis: jenisTerpilih,
                      mapel: mapelTerpilih,
                      kelas: kelasTerpilih,
                      tokenWaliKelas: token,
                      namaFilePdf: namaPdf,
                      pdfBytes: bytesPdf,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Paket CBT dibuat! Token Wali Kelas: $token',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('Simpan Paket CBT'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    final horizPad = isMobile ? 12.0 : 20.0;
    final jadwalFiltered =
        _semuaJadwal.where((j) => j.hari == _selectedHari).toList();

    return NestedScrollView(
      headerSliverBuilder: (context, innerBoxIsScrolled) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(horizPad, isMobile ? 12 : 18, horizPad, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Jadwal Mengajar, Soal CBT & PKL',
                      style: TextStyle(
                        fontSize: isMobile ? 17 : 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Yogiswara, S.T., Gr. • SMKS Puger Jember',
                      style: TextStyle(
                        fontSize: isMobile ? 11.5 : 13,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        labelColor: AppColors.primary,
                        unselectedLabelColor: AppColors.muted,
                        indicatorColor: AppColors.primary,
                        isScrollable: true,
                        labelStyle: TextStyle(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w700,
                        ),
                        tabs: const [
                          Tab(text: 'Jadwal & Agenda'),
                          Tab(text: 'Pembuatan Soal & Upload PDF'),
                          Tab(text: 'Monitoring PKL Siswa'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: JADWAL & AGENDA
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizPad, 12, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _daftarHari.map((hari) {
                              final isSelected = _selectedHari == hari;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: ChoiceChip(
                                  label: Text(hari),
                                  selected: isSelected,
                                  selectedColor: AppColors.primary,
                                  labelStyle: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  onSelected: (_) =>
                                      setState(() => _selectedHari = hari),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        if (jadwalFiltered.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                'Tidak ada jadwal pada hari ini.',
                                style: TextStyle(color: AppColors.muted),
                              ),
                            ),
                          )
                        else
                          for (int i = 0; i < jadwalFiltered.length; i++) ...[
                            Builder(builder: (context) {
                              final item = jadwalFiltered[i];
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.jam,
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: AcademicStatusBadge(
                                            status: item.status,
                                            compact: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.mataPelajaran,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Kelas: ${item.kelas} • Ruang: ${item.ruang}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.timer_outlined,
                                          size: 14,
                                          color: AppColors.danger,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            'Agenda: ${item.agendaDeadline}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.danger,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                            if (i != jadwalFiltered.length - 1)
                              const Divider(
                                  height: 16, color: AppColors.border),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // TAB 2: PEMBUATAN SOAL CBT & UPLOAD PDF
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizPad, 12, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text(
                              'Buat Soal CBT, Token Wali & Upload PDF',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            FilledButton.icon(
                              onPressed: () => _dialogBuatSoal(context),
                              icon: const Icon(Icons.add_rounded, size: 16),
                              label: const Text('Buat Paket CBT'),
                            ),
                          ],
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        for (int i = 0; i < _store.daftarCbt.length; i++) ...[
                          Builder(builder: (context) {
                            final s = _store.daftarCbt[i];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          s.judul,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: AcademicStatusBadge(
                                          status: s.statusSoal,
                                          compact: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${s.jenis} • ${s.mapel} (${s.kelas})',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.vpn_key_rounded,
                                              size: 14,
                                              color: AppColors.primary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Token Wali: ${s.tokenWaliKelas}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.primaryDark,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: () {
                                          Clipboard.setData(ClipboardData(
                                              text: s.tokenWaliKelas));
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Token ${s.tokenWaliKelas} disalin untuk dibagikan ke siswa.',
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.copy_rounded,
                                          size: 15,
                                        ),
                                        label: const Text('Salin Token'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      Text(
                                        s.namaFilePdf != null
                                            ? 'PDF CBT: ${s.namaFilePdf}'
                                            : 'Belum ada PDF soal CBT diunggah',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: s.namaFilePdf != null
                                              ? AppColors.success
                                              : AppColors.danger,
                                        ),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () => _unggahPdfSoal(s),
                                        icon: const Icon(
                                          Icons.picture_as_pdf_rounded,
                                          size: 16,
                                          color: Colors.red,
                                        ),
                                        label: Text(
                                          s.namaFilePdf != null
                                              ? 'Ganti PDF'
                                              : 'Upload PDF',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (i != _store.daftarCbt.length - 1)
                            const Divider(height: 16, color: AppColors.border),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // TAB 3: MONITORING PKL SISWA
          ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(horizPad, 12, horizPad, 100),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 12 : 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < _dudiList.length; i++) ...[
                          Text(
                            _dudiList[i].nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Mitra DUDI: ${_dudiList[i].dudi}',
                            style: const TextStyle(fontSize: 12.5),
                          ),
                          Text(
                            'Guru Pembimbing: ${_dudiList[i].pembimbing}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AcademicStatusBadge(
                            status: _dudiList[i].status,
                            compact: true,
                          ),
                          if (i != _dudiList.length - 1)
                            const Divider(height: 20),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
