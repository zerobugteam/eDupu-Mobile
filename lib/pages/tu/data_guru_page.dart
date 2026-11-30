import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

class DataGuruPage extends StatelessWidget {
  const DataGuruPage({super.key});

  List<Map<String, String>> get _daftarGtk => SchoolDataStore.instance.daftarGtk
      .map((g) => g.toMap())
      .toList();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: AcademicSectionCard(
              title: 'Data Guru & Tenaga Kependidikan (GTK)',
              subtitle:
                  'Status keaktifan mengajar, perwalian digital, dan kelengkapan perangkat ajar.',
              icon: Icons.cast_for_education_rounded,
              trailing: const AcademicStatusBadge(
                status: 'Memenuhi Standar',
                compact: true,
              ),
              children: [
                for (int i = 0; i < _daftarGtk.length; i++) ...[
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
                        Text(
                          _daftarGtk[i]['nama'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _daftarGtk[i]['nip'] ?? '',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _daftarGtk[i]['tugas'] ?? '',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AcademicStatusBadge(
                              status: _daftarGtk[i]['status'] ?? 'Aktif',
                              compact: true,
                            ),
                            Text(
                              _daftarGtk[i]['digital'] ?? '',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (i != _daftarGtk.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
