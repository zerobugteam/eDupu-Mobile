import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/cbt_modul_store.dart';
import '../../widgets/academic_widgets.dart';

class InputModulPdfPage extends StatefulWidget {
  const InputModulPdfPage({super.key});

  @override
  State<InputModulPdfPage> createState() => _InputModulPdfPageState();
}

class _InputModulPdfPageState extends State<InputModulPdfPage> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final CbtModulStore _store = CbtModulStore.instance;

  String _selectedKategori = 'Modul Ajar PDF';
  String _selectedKelas = 'XI AKL 1';
  String _selectedMapel = 'Akuntansi Keuangan';

  PlatformFile? _selectedPdfFile;
  bool _isUploading = false;

  final List<String> _daftarKategori = const [
    'Modul Ajar PDF',
    'Bank Soal Latihan PDF',
  ];
  final List<String> _daftarKelas = const [
    'XI AKL 1',
    'XII AKL 1',
    'X MPLB 1',
    'XI ULP 1',
    'XII KL 1',
  ];
  final List<String> _daftarMapel = const [
    'Akuntansi Keuangan',
    'Praktikum Akuntansi Lembaga & Instansi Pemerintah',
    'Komputer Akuntansi (MYOB & Accurate)',
    'Teknologi Perkantoran & Kearsipan Digital',
    'Perencanaan & Pengelolaan Perjalanan Wisata',
    'Pengolahan & Penyajian Makanan Kontinental',
  ];

  @override
  void initState() {
    super.initState();
    _store.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    _judulController.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pilihFilePdf() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedPdfFile = result.files.first;
        });
        _pesan(
          'File PDF berhasil dipilih: ${_selectedPdfFile!.name}',
          AppColors.success,
        );
      }
    } catch (e) {
      _pesan('Gagal memilih file PDF.', AppColors.danger);
    }
  }

  void _unggahModul() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPdfFile == null) {
      _pesan('Mohon pilih file PDF terlebih dahulu.', AppColors.warning);
      return;
    }

    setState(() => _isUploading = true);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      _store.tambahModul(
        judul: _judulController.text.trim(),
        kategori: _selectedKategori,
        mapel: _selectedMapel,
        kelas: _selectedKelas,
        namaFile: _selectedPdfFile!.name,
        pdfBytes: _selectedPdfFile!.bytes,
      );
      setState(() {
        _isUploading = false;
        _judulController.clear();
        _selectedPdfFile = null;
      });

      _pesan(
        '$_selectedKategori berhasil diunggah & langsung tersedia di portal Siswa.',
        AppColors.success,
      );
    });
  }

  void _hapusModul(String id) {
    _store.hapusModul(id);
    _pesan('Dokumen berhasil dihapus.', AppColors.primary);
  }

  void _pesan(String teks, Color warna) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(teks),
        backgroundColor: warna,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarModul = _store.daftarModul;

    return ListView(
      padding: const EdgeInsets.all(20.0),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Unggah Modul Ajar & Bank Soal PDF',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Yogiswara, S.T., Gr. • Materi & soal otomatis muncul di menu CBT & Modul Siswa',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Form Unggah Dokumen PDF',
                  subtitle: 'Pilih jenis dokumen (Modul Ajar atau Bank Soal Latihan).',
                  icon: Icons.cloud_upload_rounded,
                  children: [
                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            value: _selectedKategori,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Jenis Dokumen Pembelajaran',
                            ),
                            items: _daftarKategori
                                .map((k) => DropdownMenuItem(
                                    value: k, child: Text(k)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => _selectedKategori = v);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _judulController,
                            decoration: const InputDecoration(
                              labelText: 'Judul Modul / Kumpulan Soal',
                              hintText:
                                  'Contoh: Modul 3 & Soal Latihan Neraca Saldo',
                            ),
                            validator: (val) => val == null || val.isEmpty
                                ? 'Judul dokumen wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final kelasField = DropdownButtonFormField<String>(
                                value: _selectedKelas,
                                isExpanded: true,
                                decoration:
                                    const InputDecoration(labelText: 'Kelas'),
                                items: _daftarKelas
                                    .map((k) => DropdownMenuItem(
                                        value: k, child: Text(k)))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedKelas = val!),
                              );
                              final mapelField = DropdownButtonFormField<String>(
                                value: _selectedMapel,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Mata Pelajaran',
                                ),
                                items: _daftarMapel
                                    .map((m) => DropdownMenuItem(
                                        value: m,
                                        child: Text(m,
                                            overflow: TextOverflow.ellipsis)))
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => _selectedMapel = val!),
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
                                  Expanded(flex: 1, child: kelasField),
                                  const SizedBox(width: 12),
                                  Expanded(flex: 2, child: mapelField),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          InkWell(
                            onTap: _pilihFilePdf,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _selectedPdfFile != null
                                      ? AppColors.success
                                      : AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.picture_as_pdf_rounded,
                                      color: Colors.redAccent, size: 32),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _selectedPdfFile != null
                                              ? _selectedPdfFile!.name
                                              : 'Pilih File Dokumen PDF (.pdf)',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: _selectedPdfFile != null
                                                ? AppColors.text
                                                : AppColors.muted,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          _selectedPdfFile != null
                                              ? '${(_selectedPdfFile!.size / 1024).toStringAsFixed(1)} KB'
                                              : 'Maksimal ukuran file 25 MB',
                                          style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.muted),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: _pilihFilePdf,
                                    child: const Text('Cari'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _isUploading ? null : _unggahModul,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                              ),
                              icon: _isUploading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2),
                                    )
                                  : const Icon(Icons.cloud_upload_rounded),
                              label: Text(_isUploading
                                  ? 'Mengunggah...'
                                  : 'Unggah & Publikasikan ke Siswa'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AcademicSectionCard(
                  title: 'Daftar Modul & Soal Terunggah',
                  subtitle: 'Dapat langsung diakses oleh peserta didik.',
                  icon: Icons.library_books_rounded,
                  trailing: AcademicStatusBadge(
                    status: '${daftarModul.length} Dokumen',
                    toneOverride: AcademicTone.info,
                    compact: true,
                  ),
                  children: [
                    if (daftarModul.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text('Belum ada modul PDF yang diunggah.',
                              style: TextStyle(color: AppColors.muted)),
                        ),
                      )
                    else
                      for (int i = 0; i < daftarModul.length; i++) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.picture_as_pdf_rounded,
                                  color: Colors.red, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      daftarModul[i].judul,
                                      style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${daftarModul[i].kategori} • ${daftarModul[i].mataPelajaran} (${daftarModul[i].kelas}) • ${daftarModul[i].namaFile}',
                                      style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.muted),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const AcademicStatusBadge(
                                          status: 'Sudah Diunggah',
                                          compact: true,
                                        ),
                                        if (daftarModul[i]
                                                .namaFilePengumpulan !=
                                            null)
                                          AcademicStatusBadge(
                                            status:
                                                'Pengumpulan: ${daftarModul[i].namaFilePengumpulan}',
                                            toneOverride: AcademicTone.info,
                                            compact: true,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.danger,
                                    size: 20),
                                tooltip: 'Hapus Dokumen',
                                onPressed: () => _hapusModul(daftarModul[i].id),
                              ),
                            ],
                          ),
                        ),
                        if (i != daftarModul.length - 1)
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
