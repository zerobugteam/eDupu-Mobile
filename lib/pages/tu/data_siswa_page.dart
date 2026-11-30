import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class DataSiswaPage extends StatefulWidget {
  const DataSiswaPage({super.key});

  @override
  State<DataSiswaPage> createState() => _DataSiswaPageState();
}

class _DataSiswaPageState extends State<DataSiswaPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  List<Map<String, String>> get _siswaList => SchoolDataStore.instance.daftarSiswa
      .map(
        (s) => {
          'nama': s.nama,
          'nis': s.nis,
          'nisn': s.nisn,
          'rombel': s.kelas,
          'metode': s.metodeBelajar,
          'status': s.statusKehadiran == 'Hadir' ? 'Aktif' : 'Perlu Perhatian',
          'dapodik': s.statusDapodik,
        },
      )
      .toList();

  @override
  void initState() {
    super.initState();
    SchoolDataStore.instance.addListener(_onStoreChanged);
  }

  @override
  void dispose() {
    SchoolDataStore.instance.removeListener(_onStoreChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onStoreChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchQuery.trim().toLowerCase();
    final list = q.isEmpty
        ? _siswaList
        : _siswaList.where((s) {
            final nama = (s['nama'] ?? '').toLowerCase();
            final nis = (s['nis'] ?? '').toLowerCase();
            final nisn = (s['nisn'] ?? '').toLowerCase();
            final rombel = (s['rombel'] ?? '').toLowerCase();
            return nama.contains(q) ||
                nis.contains(q) ||
                nisn.contains(q) ||
                rombel.contains(q);
          }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Data Induk Siswa & Mutasi',
              subtitle:
                  'Buku induk siswa aktif, administrasi rombel, dan sinkronisasi Dapodik terpadu.',
              icon: Icons.people_alt_rounded,
              trailing: const AcademicStatusBadge(
                status: 'Otomatis Terbuka',
                compact: true,
              ),
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    labelText: 'Cari Siswa (Nama, NIS, NISN, atau Rombel)',
                    hintText: 'Ketik nama atau rombel untuk memfilter...',
                    isDense: true,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                if (list.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Tidak ada data siswa yang cocok dengan pencarian "$_searchQuery".',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  )
                else
                  for (int i = 0; i < list.length; i++) ...[
                    Container(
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
                                  list[i]['nama'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                list[i]['rombel'] ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'NIS: ${list[i]['nis']} • NISN: ${list[i]['nisn']}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            list[i]['metode'] ?? '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              AcademicStatusBadge(
                                status: list[i]['status'] ?? 'Aktif',
                                compact: true,
                              ),
                              Text(
                                list[i]['dapodik'] ?? '',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (i != list.length - 1) const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
