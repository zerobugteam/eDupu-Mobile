import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class TugasMateriPage extends StatefulWidget {
  const TugasMateriPage({super.key});

  @override
  State<TugasMateriPage> createState() => _TugasMateriPageState();
}

class _TugasMateriPageState extends State<TugasMateriPage> {
  final SchoolDataStore _store = SchoolDataStore.instance;
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  String _mapel = 'Akuntansi Keuangan';
  String _kelas = 'XI AKL 1';

  @override
  void initState() {
    super.initState();
    _store.addListener(_onChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onChanged);
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _publikasikan() {
    if (_judulCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul tugas wajib diisi.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    _store.tambahTugas(
      judul: _judulCtrl.text.trim(),
      mapel: _mapel,
      kelas: _kelas,
      deskripsi: _deskripsiCtrl.text.trim().isEmpty
          ? 'Kerjakan sesuai instruksi modul ajar dan kumpulkan melalui portal.'
          : _deskripsiCtrl.text.trim(),
    );

    _judulCtrl.clear();
    _deskripsiCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tugas baru dipublikasikan & langsung muncul di portal Murid.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AcademicSectionCard(
                  title: 'Buat & Publikasikan Tugas Siswa',
                  subtitle:
                      'Tugas yang dibuat akan langsung tampil pada portal Murid dan pemantauan Wali Murid.',
                  icon: Icons.assignment_add,
                  children: [
                    TextFormField(
                      controller: _judulCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Judul Tugas / Praktik',
                        hintText: 'Contoh: Praktikum Laporan Arus Kas',
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final kelasField = DropdownButtonFormField<String>(
                          value: _kelas,
                          isExpanded: true,
                          decoration: const InputDecoration(labelText: 'Kelas'),
                          items: const [
                            'XI AKL 1',
                            'XII AKL 1',
                            'X MPLB 1',
                            'XI ULP 1',
                            'XII KL 1',
                          ]
                              .map((k) =>
                                  DropdownMenuItem(value: k, child: Text(k)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _kelas = v);
                          },
                        );
                        final mapelField = DropdownButtonFormField<String>(
                          value: _mapel,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              labelText: 'Mata Pelajaran'),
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
                            if (v != null) setState(() => _mapel = v);
                          },
                        );
                        if (constraints.maxWidth < 520) {
                          return Column(
                            children: [
                              kelasField,
                              const SizedBox(height: 12),
                              mapelField,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: kelasField),
                            const SizedBox(width: 12),
                            Expanded(flex: 2, child: mapelField),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _deskripsiCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi & Instruksi Pengerjaan',
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      onPressed: _publikasikan,
                      icon: const Icon(Icons.cloud_upload_rounded),
                      label: const Text('Publikasikan Tugas ke Murid'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Daftar Tugas Aktif (${_store.daftarTugas.length})',
                  subtitle: 'Pemantauan status pengumpulan tugas oleh murid.',
                  icon: Icons.fact_check_outlined,
                  children: [
                    for (int i = 0; i < _store.daftarTugas.length; i++) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _store.daftarTugas[i].judul,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ),
                                AcademicStatusBadge(
                                  status: _store.daftarTugas[i].status,
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${_store.daftarTugas[i].mapel} • ${_store.daftarTugas[i].kelas} • Tenggat: ${_store.daftarTugas[i].tenggat}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                            if (_store.daftarTugas[i].namaFilePdfPengumpulan !=
                                    null ||
                                _store.daftarTugas[i].catatanPengumpulan !=
                                    null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _store.daftarTugas[i].namaFilePdfPengumpulan !=
                                        null
                                    ? 'PDF Pengumpulan: ${_store.daftarTugas[i].namaFilePdfPengumpulan}'
                                    : _store.daftarTugas[i].catatanPengumpulan!,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (i != _store.daftarTugas.length - 1)
                        const SizedBox(height: 10),
                    ],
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
