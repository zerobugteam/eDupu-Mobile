import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/academic_widgets.dart';

class _AkunSsoItem {
  final String nama;
  final String identitas;
  final String peran;
  String status;

  _AkunSsoItem({
    required this.nama,
    required this.identitas,
    required this.peran,
    required this.status,
  });
}

class ManajemenPenggunaPage extends StatefulWidget {
  const ManajemenPenggunaPage({super.key});

  @override
  State<ManajemenPenggunaPage> createState() => _ManajemenPenggunaPageState();
}

class _ManajemenPenggunaPageState extends State<ManajemenPenggunaPage> {
  String _filterPeran = 'Semua Peran';
  String _query = '';

  final List<String> _opsiPeran = const [
    'Semua Peran',
    'Siswa',
    'Guru',
    'Wali Murid',
    'Kepala Sekolah',
  ];

  final List<_AkunSsoItem> _daftarAkun = [
    _AkunSsoItem(
      nama: 'Ahmad Zeki Saputra',
      identitas: 'NIS 240108 • XI AKL 1',
      peran: 'Siswa',
      status: 'Aktif SSO',
    ),
    _AkunSsoItem(
      nama: 'Yogiswara, S.E., Gr.',
      identitas: 'NIP 19850512 201001 1 004 • Wali Kelas XI AKL 1',
      peran: 'Guru',
      status: 'Aktif SSO',
    ),
    _AkunSsoItem(
      nama: 'Budi Santoso (Wali Ahmad Fauzi)',
      identitas: 'ID WALI-0841 • Orang Tua Siswa',
      peran: 'Wali Murid',
      status: 'Menunggu Aktivasi',
    ),
    _AkunSsoItem(
      nama: 'Rina Wulandari',
      identitas: 'NIS 240219 • X MPLB 1',
      peran: 'Siswa',
      status: 'Perlu Reset Sandi',
    ),
    _AkunSsoItem(
      nama: 'Drs. H. Kepala Sekolah, M.Pd.',
      identitas: 'NIP 19690410 199512 1 002',
      peran: 'Kepala Sekolah',
      status: 'Aktif SSO',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final tersaring = _daftarAkun.where((a) {
      final cocokPeran =
          _filterPeran == 'Semua Peran' || a.peran == _filterPeran;
      final q = _query.trim().toLowerCase();
      final cocokCari = q.isEmpty ||
          a.nama.toLowerCase().contains(q) ||
          a.identitas.toLowerCase().contains(q);
      return cocokPeran && cocokCari;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AcademicSectionCard(
                  title: 'Manajemen Akun Pendidikan Digital (SSO)',
                  subtitle:
                      'Satu akun terpadu untuk mengakses E-Rapor, Presensi Lokasi, LMS, dan Portal Wali.',
                  icon: Icons.manage_accounts_rounded,
                  trailing: AcademicStatusBadge(
                    status: '${_daftarAkun.length} Akun Terdata',
                    toneOverride: AcademicTone.info,
                    compact: true,
                  ),
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Cari nama pengguna, NIS, atau NIP...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _opsiPeran.map((peran) {
                          final selected = _filterPeran == peran;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(peran),
                              selected: selected,
                              onSelected: (_) =>
                                  setState(() => _filterPeran = peran),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (tersaring.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Tidak ada akun yang sesuai dengan filter.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.muted),
                        ),
                      )
                    else
                      for (int i = 0; i < tersaring.length; i++) ...[
                        _buildAkunTile(tersaring[i]),
                        if (i != tersaring.length - 1)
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

  Widget _buildAkunTile(_AkunSsoItem item) {
    final belumAktif = item.status != 'Aktif SSO';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.peran,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            item.identitas,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              AcademicStatusBadge(status: item.status, compact: true),
              if (belumAktif)
                FilledButton.icon(
                  onPressed: () {
                    setState(() => item.status = 'Aktif SSO');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Akun ${item.nama} diaktifkan & siap dipakai.'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_rounded, size: 16),
                  label: const Text('Aktifkan Akun'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
