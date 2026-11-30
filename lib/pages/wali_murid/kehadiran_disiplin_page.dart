import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class KehadiranDisiplinPage extends StatefulWidget {
  final String namaAnak;
  final String kelasAnak;
  final String statusHariIni;
  final String jamMasukPulang;
  final String catatanSikap;
  final List<Map<String, String>> riwayatPelanggaran;

  const KehadiranDisiplinPage({
    super.key,
    required this.namaAnak,
    required this.kelasAnak,
    required this.statusHariIni,
    required this.jamMasukPulang,
    required this.catatanSikap,
    this.riwayatPelanggaran = const [
      {
        'tanggal': '19 Nov 2026',
        'jenis': 'Terlambat Apel Pagi (07:10 WIB)',
        'kategori': 'Pelanggaran Ringan • 5 Poin',
        'pembinaan': 'Pembinaan lisan & pengisian jurnal hadir oleh Wali Kelas',
        'status': 'Terverifikasi',
      },
      {
        'tanggal': '11 Nov 2026',
        'jenis': 'Atribut Dasi Sekolah Tidak Dipakai',
        'kategori': 'Pelanggaran Tata Tertib • 5 Poin',
        'pembinaan': 'Pengarahan kerapian seragam oleh Guru Piket / BK',
        'status': 'Terverifikasi',
      },
    ],
  });

  @override
  State<KehadiranDisiplinPage> createState() => _KehadiranDisiplinPageState();
}

class _KehadiranDisiplinPageState extends State<KehadiranDisiplinPage> {
  String? _izinTerkirim;
  final TextEditingController _searchPelanggaranCtrl = TextEditingController();
  String _queryPelanggaran = '';

  @override
  void dispose() {
    _searchPelanggaranCtrl.dispose();
    super.dispose();
  }

  void _bukaFormIzinDigital() {
    String jenis = 'Izin Keluarga';
    final alasanCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              scrollable: true,
              title: Text('Ajukan Izin Digital • ${widget.namaAnak}'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: jenis,
                    decoration: const InputDecoration(labelText: 'Jenis Ketidakhadiran'),
                    items: const ['Izin Keluarga', 'Sakit']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => jenis = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: alasanCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Keterangan singkat untuk Wali Kelas',
                      hintText: 'Contoh: Menghadiri acara keluarga / istirahat sakit',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () {
                    final ket = alasanCtrl.text.trim().isEmpty
                        ? 'Keterangan orang tua terkirim'
                        : alasanCtrl.text.trim();
                    Navigator.pop(ctx);
                    setState(() => _izinTerkirim = '$jenis: $ket');

                    // Sinkronisasi otomatis ke sistem sekolah (Guru, Siswa, TU, Kepsek)
                    try {
                      final siswa = SchoolDataStore.instance.daftarSiswa.firstWhere(
                        (s) => s.nama.toLowerCase().contains(widget.namaAnak.toLowerCase().split(' ').first),
                        orElse: () => SchoolDataStore.instance.daftarSiswa.first,
                      );
                      SchoolDataStore.instance.updatePresensi(
                        siswa.nis,
                        jenis.contains('Sakit') ? 'Sakit' : 'Izin',
                        jam: '$jenis: $ket',
                      );
                    } catch (_) {}

                    ScaffoldMessenger.of(this.context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Surat $jenis digital untuk ${widget.namaAnak} berhasil dikirim & disinkronkan ke Wali Kelas, Siswa, dan TU.',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  child: const Text('Kirim Surat Digital'),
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
    final perluPerhatian = widget.catatanSikap.toLowerCase().contains('perhatian');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AcademicHeroBanner(
                  roleBadge: 'Presensi Real-Time',
                  title: 'KEHADIRAN & KEDISIPLINAN',
                  subtitle: '${widget.namaAnak} • ${widget.kelasAnak}',
                  methodBadge: 'Geofencing 100m & Izin Digital',
                  highlightText:
                      'Status Hari Ini: ${widget.statusHariIni} (${widget.jamMasukPulang})',
                  fallbackIcon: Icons.fact_check_rounded,
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Presensi Real-Time & Surat Izin Digital',
                  subtitle:
                      'Kehadiran dicatat otomatis saat siswa melakukan presensi di sekolah.',
                  icon: Icons.location_on_rounded,
                  trailing: AcademicStatusBadge(
                    status: widget.statusHariIni,
                    compact: true,
                  ),
                  children: [
                    const Text(
                      'Rekap Hari Ini (Hadir / Sakit / Izin / Alpa)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.jamMasukPulang,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                    if (_izinTerkirim != null) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const AcademicStatusBadge(
                            status: 'Menunggu Verifikasi TU',
                            compact: true,
                          ),
                          Text(
                            _izinTerkirim!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _bukaFormIzinDigital,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('Ajukan Surat Izin / Sakit Digital'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Catatan Konseling, Prestasi & Kedisiplinan',
                  subtitle:
                      'Pemantauan sikap belajar, prestasi siswa, dan catatan pelanggaran.',
                  icon: Icons.psychology_outlined,
                  accentColor:
                      perluPerhatian ? AppColors.warning : AppColors.success,
                  trailing: AcademicStatusBadge(
                    status: perluPerhatian ? 'Perlu Perhatian' : 'Baik',
                    compact: true,
                  ),
                  children: [
                    Text(
                      widget.catatanSikap,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Prestasi Akademik & Kejuruan',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Flexible(
                          child: AcademicStatusBadge(
                            status: 'Prestasi',
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Finalis Lomba Kompetensi Siswa (LKS) Akuntansi Keuangan & Sertifikat Uji Kompetensi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                    const Divider(height: 22, color: AppColors.border),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Cari Catatan Pelanggaran Anak',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: AcademicStatusBadge(
                            status: perluPerhatian
                                ? 'Perlu Perhatian'
                                : 'Terverifikasi',
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ketik kata kunci (mis. terlambat, atribut, seragam, poin) untuk mengetahui pelanggaran apa yang tercatat pada anak Anda.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _searchPelanggaranCtrl,
                      onChanged: (v) =>
                          setState(() => _queryPelanggaran = v),
                      decoration: InputDecoration(
                        hintText:
                            'Cari pelanggaran anak (mis. terlambat, seragam, poin)...',
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _queryPelanggaran.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  _searchPelanggaranCtrl.clear();
                                  setState(() => _queryPelanggaran = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Builder(
                      builder: (context) {
                        final q = _queryPelanggaran.trim().toLowerCase();
                        if (q.isEmpty) {
                          return const Text(
                            'Daftar pelanggaran disembunyikan. Gunakan kolom pencarian di atas untuk memeriksa catatan pelanggaran anak Anda.',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          );
                        }
                        final hasil = widget.riwayatPelanggaran.where((p) {
                          final text =
                              '${p['jenis']} ${p['kategori']} ${p['pembinaan']} ${p['tanggal']}'
                                  .toLowerCase();
                          return text.contains(q);
                        }).toList();
                        if (hasil.isEmpty) {
                          return Text(
                            'Tidak ada catatan pelanggaran dengan kata kunci "$_queryPelanggaran".',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int i = 0; i < hasil.length; i++) ...[
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            hasil[i]['jenis'] ?? '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: AcademicStatusBadge(
                                            status: hasil[i]['status'] ??
                                                'Terverifikasi',
                                            compact: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${hasil[i]['tanggal']} • ${hasil[i]['kategori']}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Tindak lanjut: ${hasil[i]['pembinaan']}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (i != hasil.length - 1)
                                const Divider(
                                    height: 12, color: AppColors.border),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
