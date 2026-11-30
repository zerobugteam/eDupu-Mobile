import 'package:flutter/material.dart';

import '../core/app_colors.dart';

enum AcademicTone { success, info, warning, danger, neutral }

class AcademicStatusSpec {
  final String label;
  final String meaning;
  final AcademicTone tone;
  final IconData icon;

  const AcademicStatusSpec({
    required this.label,
    required this.meaning,
    required this.tone,
    required this.icon,
  });
}

class AcademicPalette {
  final Color foreground;
  final Color background;
  final Color border;

  const AcademicPalette({
    required this.foreground,
    required this.background,
    required this.border,
  });

  static AcademicPalette of(AcademicTone tone) {
    switch (tone) {
      case AcademicTone.success:
        return const AcademicPalette(
          foreground: Color(0xFF15803D),
          background: Color(0xFFECFDF5),
          border: Color(0xFFA7F3D0),
        );
      case AcademicTone.info:
        return const AcademicPalette(
          foreground: Color(0xFF1D4ED8),
          background: Color(0xFFEFF6FF),
          border: Color(0xFFBFDBFE),
        );
      case AcademicTone.warning:
        return const AcademicPalette(
          foreground: Color(0xFFB45309),
          background: Color(0xFFFFFBEB),
          border: Color(0xFFFDE68A),
        );
      case AcademicTone.danger:
        return const AcademicPalette(
          foreground: Color(0xFFB91C1C),
          background: Color(0xFFFEF2F2),
          border: Color(0xFFFECACA),
        );
      case AcademicTone.neutral:
        return const AcademicPalette(
          foreground: Color(0xFF475569),
          background: Color(0xFFF8FAFC),
          border: Color(0xFFE2E8F0),
        );
    }
  }
}

AcademicStatusSpec resolveAcademicStatus(String rawStatus, {String? customMeaning}) {
  final key = rawStatus.trim().toLowerCase();

  AcademicStatusSpec spec(
    String label,
    String meaning,
    AcademicTone tone,
    IconData icon,
  ) {
    return AcademicStatusSpec(
      label: label,
      meaning: customMeaning ?? meaning,
      tone: tone,
      icon: icon,
    );
  }

  if (key == 'hadir' || key.contains('hadir tepat') || key.contains('hadir lengkap')) {
    return spec(
      rawStatus == 'Hadir' ? 'Hadir • Terverifikasi' : rawStatus,
      'Kehadiran tercatat sah melalui presensi digital berbasis lokasi dan waktu.',
      AcademicTone.success,
      Icons.verified_rounded,
    );
  }
  if (key == 'izin' || key.contains('izin')) {
    return spec(
      rawStatus == 'Izin' ? 'Izin • Tercatat' : rawStatus,
      'Ketidakhadiran disertai keterangan izin resmi yang telah diterima sistem.',
      AcademicTone.info,
      Icons.assignment_turned_in_rounded,
    );
  }
  if (key == 'sakit' || key.contains('sakit')) {
    return spec(
      rawStatus == 'Sakit' ? 'Sakit • Keterangan' : rawStatus,
      'Peserta didik berhalangan hadir karena alasan kesehatan yang telah dilaporkan.',
      AcademicTone.warning,
      Icons.medical_services_outlined,
    );
  }
  if (key == 'alfa' || key == 'alpa' || key.contains('tanpa ket') || key.contains('alpha')) {
    return spec(
      'Perlu Konfirmasi (Alpa)',
      'Belum ada keterangan kehadiran; perlu konfirmasi cepat kepada wali kelas atau orang tua.',
      AcademicTone.danger,
      Icons.error_outline_rounded,
    );
  }
  if (key == 'tuntas' || key.contains('kompeten') || key.contains('memenuhi standar') || key.contains('target tercapai')) {
    return spec(
      rawStatus == 'Tuntas' ? 'Kompeten • Tuntas' : rawStatus,
      'Capaian belajar telah memenuhi Kriteria Ketercapaian Tujuan Pembelajaran (KKTP/KKM).',
      AcademicTone.success,
      Icons.workspace_premium_rounded,
    );
  }
  if (key == 'remidi' || key == 'belum tuntas' || key.contains('remedial') || key.contains('perhatian') || key.contains('pembinaan')) {
    return spec(
      key == 'remidi' ? 'Perlu Remedial' : rawStatus,
      'Memerlukan pengayaan, pendampingan belajar digital, atau tindak lanjut pembinaan.',
      AcademicTone.warning,
      Icons.trending_up_rounded,
    );
  }
  if (key == 'lunas' || key.startsWith('lunas')) {
    return spec(
      'Lunas • Terverifikasi',
      'Kewajiban administrasi keuangan telah tercatat lunas di sistem sekolah.',
      AcademicTone.success,
      Icons.check_circle_rounded,
    );
  }
  if (key.contains('belum lunas') || key.contains('menunggu pembayaran') || key.contains('melebihi batas')) {
    return spec(
      rawStatus.contains('Belum Lunas') ? 'Menunggu Pembayaran' : rawStatus,
      'Tagihan atau batas transaksi memerlukan perhatian pembayaran atau penyesuaian.',
      AcademicTone.danger,
      Icons.account_balance_wallet_outlined,
    );
  }
  if (key.contains('dipinjam') ||
      key.contains('menunggu') ||
      key.contains('proses') ||
      key.contains('draft') ||
      key.contains('dikerjakan') ||
      key.contains('revisi')) {
    return spec(
      rawStatus,
      'Sedang dalam tahapan pengerjaan, peminjaman, peninjauan, atau validasi digital.',
      AcademicTone.warning,
      Icons.hourglass_top_rounded,
    );
  }
  if (key.contains('berlangsung') ||
      key.contains('terjadwal') ||
      key.contains('sinkron') ||
      key.contains('e-rapor') ||
      key.contains('diacak') ||
      key.contains('penting')) {
    return spec(
      rawStatus,
      'Aktivitas pembelajaran digital atau evaluasi sedang berjalan sesuai kalender akademik.',
      AcademicTone.info,
      Icons.sync_rounded,
    );
  }
  if (key.contains('terkunci') ||
      key.contains('pelanggaran') ||
      key.contains('ditolak') ||
      key.contains('nonaktif') ||
      key.contains('luar area') ||
      key.contains('tindak lanjut')) {
    return spec(
      rawStatus,
      'Akses dikunci atau memerlukan tindakan perbaikan segera.',
      AcademicTone.danger,
      Icons.lock_outline_rounded,
    );
  }
  if (key.contains('terverifikasi') ||
      key.contains('disetujui') ||
      key.contains('selesai') ||
      key.contains('diunggah') ||
      key.contains('siap diambil') ||
      key.contains('terbit') ||
      key.contains('tersedia') ||
      key.contains('dikembalikan') ||
      key.contains('prestasi') ||
      key.contains('aktif') ||
      key.contains('terpadan') ||
      key.contains('lengkap') ||
      key.contains('optimal') ||
      key.contains('baik')) {
    return spec(
      rawStatus,
      'Status aktif dan tervalidasi dalam sistem pendidikan digital SMKS Puger.',
      AcademicTone.success,
      Icons.check_circle_outline_rounded,
    );
  }

  return spec(
    rawStatus,
    'Status informasi akademik pada sistem pendidikan digital.',
    AcademicTone.neutral,
    Icons.info_outline_rounded,
  );
}

class AcademicStatusBadge extends StatelessWidget {
  final String status;
  final AcademicTone? toneOverride;
  final IconData? iconOverride;
  final String? explanation;
  final bool compact;
  final bool showInfoTap;

  const AcademicStatusBadge({
    super.key,
    required this.status,
    this.toneOverride,
    this.iconOverride,
    this.explanation,
    this.compact = false,
    this.showInfoTap = true,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    final spec = resolveAcademicStatus(status, customMeaning: explanation);
    final palette = AcademicPalette.of(toneOverride ?? spec.tone);

    final badge = Padding(
      padding: EdgeInsets.symmetric(
        vertical: isMobile ? 2 : 3,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: palette.foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              spec.label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isMobile ? 10.5 : (compact ? 11.5 : 12),
                fontWeight: FontWeight.w700,
                color: palette.foreground,
              ),
            ),
          ),
        ],
      ),
    );

    if (!showInfoTap) return badge;

    return Tooltip(
      message: spec.meaning,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${spec.label}: ${spec.meaning}'),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
          child: badge,
        ),
      ),
    );
  }
}

class AcademicHeroBanner extends StatelessWidget {
  final String roleBadge;
  final String title;
  final String subtitle;
  final String? personName;
  final String? highlightText;
  final String methodBadge;
  final IconData fallbackIcon;
  final List<Widget> quickStats;

  const AcademicHeroBanner({
    super.key,
    required this.roleBadge,
    required this.title,
    required this.subtitle,
    this.personName,
    this.highlightText,
    this.methodBadge = 'Pendidikan Digital • Kurikulum Merdeka',
    this.fallbackIcon = Icons.school_rounded,
    this.quickStats = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F294A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E3A8A)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 18 : 22,
          vertical: isMobile ? 18 : 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? 50 : 60,
                  height: isMobile ? 50 : 60,
                  child: Image.asset(
                    'assets/images/logo_smk_puger.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Icon(
                      fallbackIcon,
                      size: isMobile ? 28 : 32,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: isMobile ? 13 : 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: isMobile ? 11.5 : 12.5,
                          color: const Color(0xFFBFDBFE),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (personName != null || highlightText != null) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(color: Colors.white24, height: 1),
              ),
              if (personName != null)
                Text(
                  personName!,
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              if (highlightText != null) ...[
                const SizedBox(height: 2),
                Text(
                  highlightText!,
                  style: TextStyle(
                    fontSize: isMobile ? 11.5 : 12.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ],
            if (quickStats.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 8 : 12,
                  vertical: isMobile ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      for (int i = 0; i < quickStats.length; i++) ...[
                        Expanded(child: quickStats[i]),
                        if (i != quickStats.length - 1)
                          const VerticalDivider(
                            color: Colors.white24,
                            width: 14,
                            thickness: 1,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AcademicHeroStatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const AcademicHeroStatChip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: isMobile ? 12 : 13,
              color: const Color(0xFF93C5FD),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isMobile ? 9.5 : 10.5,
                  color: const Color(0xFFCBD5E1),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isMobile ? 11.5 : 13,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class AcademicSectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accentColor;
  final Widget? trailing;
  final List<Widget> children;

  const AcademicSectionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.accentColor = AppColors.primary,
    this.trailing,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 13 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Row(
            children: [
              Container(
                width: isMobile ? 32 : 38,
                height: isMobile ? 32 : 38,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: isMobile ? 17 : 20, color: accentColor),
              ),
              SizedBox(width: isMobile ? 10 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isMobile ? 13.5 : 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null && !isMobile) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          if (trailing != null && isMobile) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: trailing!,
            ),
          ],
          Divider(height: isMobile ? 18 : 22, color: AppColors.border),
          ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class AcademicDigitalLegendCard extends StatelessWidget {
  final String title;

  const AcademicDigitalLegendCard({
    super.key,
    this.title = 'Keterangan Status (ketuk label status di daftar untuk detail)',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AcademicStatusBadge(
                    status: 'Tuntas',
                    explanation: 'Capaian belajar, kehadiran, atau administrasi sudah memenuhi standar.',
                    compact: true,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AcademicStatusBadge(
                    status: 'Berlangsung',
                    explanation: 'Pembelajaran, penilaian, atau layanan digital sedang berjalan aktif.',
                    compact: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AcademicStatusBadge(
                    status: 'Menunggu Verifikasi TU',
                    explanation: 'Sedang diperiksa atau membutuhkan pendampingan/remedial ringan.',
                    compact: true,
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: AcademicStatusBadge(
                    status: 'Alfa',
                    explanation: 'Perlu konfirmasi atau tindak lanjut segera oleh pihak terkait.',
                    compact: true,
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

/// Latar belakang seragam dengan kanvas bersih sesuai permukaan halaman.
class AcademicPageBackground extends StatelessWidget {
  final Widget child;
  final bool darkSurface;

  const AcademicPageBackground({
    super.key,
    required this.child,
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: darkSurface ? AppColors.heroStart : AppColors.background,
      child: child,
    );
  }
}

/// Pembungkus Scaffold halaman turunan dengan latar logo SMK blur.
class AcademicSubPageScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final VoidCallback? onGoHome;

  const AcademicSubPageScaffold({
    super.key,
    required this.title,
    required this.body,
    this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 480;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.text,
        title: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: AcademicPageBackground(child: body),
    );
  }
}

class AcademicShellTab {
  final String label;
  final IconData icon;
  final Widget body;

  const AcademicShellTab({
    required this.label,
    required this.icon,
    required this.body,
  });
}

class AcademicShellAction {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDanger;

  const AcademicShellAction({
    required this.title,
    required this.icon,
    required this.onTap,
    this.isDanger = false,
  });
}

/// Shell responsif yang menyamakan konsep navigasi, header, sidebar (layar lebar),
/// bottom bar (layar sempit), serta latar logo SMK blur pada semua peran.
class AcademicRoleShell extends StatelessWidget {
  final String roleBadge;
  final String pageTitle;
  final IconData roleIcon;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final List<AcademicShellTab> primaryTabs;
  final List<AcademicShellAction> secondaryActions;
  final VoidCallback onLogout;
  final bool isBottomNavVisible;

  const AcademicRoleShell({
    super.key,
    required this.roleBadge,
    required this.pageTitle,
    required this.roleIcon,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.primaryTabs,
    required this.secondaryActions,
    required this.onLogout,
    this.isBottomNavVisible = true,
  });

  void _showMoreSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Material(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Menu $roleBadge',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                  const Divider(height: 16, color: AppColors.border),
                  for (final act in secondaryActions)
                    _sheetTile(
                      icon: act.icon,
                      title: act.title,
                      isDanger: act.isDanger,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        act.onTap();
                      },
                    ),
                  const Divider(height: 18, color: AppColors.border),
                  _sheetTile(
                    icon: Icons.logout_rounded,
                    title: 'Keluar dari Akun',
                    isDanger: true,
                    onTap: () {
                      Navigator.pop(sheetContext);
                      _confirmLogout(context);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _sheetTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDanger ? AppColors.danger : AppColors.primary,
              size: 21,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDanger ? AppColors.danger : AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) {
    return showConfirmLogoutDialog(context, onLogout: onLogout);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 840;
    final isCompactMobile = width < 480;
    final activeTab = primaryTabs[selectedIndex.clamp(0, primaryTabs.length - 1)];

    if (isWide) {
      return PopScope(
        canPop: selectedIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && selectedIndex != 0) {
            onTabSelected(0);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              Container(
                width: 264,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(right: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                      color: AppColors.heroStart,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 42,
                            height: 42,
                            child: Image.asset(
                              'assets/images/logo_smk_puger.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                roleIcon,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'SMKS PUGER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13.5,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Text(
                                  roleBadge,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFFBBF24),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(12),
                        children: [
                          for (int i = 0; i < primaryTabs.length; i++)
                            _sidebarItem(
                              icon: primaryTabs[i].icon,
                              label: primaryTabs[i].label,
                              selected: selectedIndex == i,
                              onTap: () => onTabSelected(i),
                            ),
                          if (secondaryActions.isNotEmpty) ...[
                            const Padding(
                              padding: EdgeInsets.fromLTRB(8, 14, 8, 6),
                              child: Text(
                                'LAYANAN AKADEMIK',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.muted,
                                  letterSpacing: 0.7,
                                ),
                              ),
                            ),
                            for (final act in secondaryActions)
                              _sidebarItem(
                                icon: act.icon,
                                label: act.title,
                                selected: false,
                                isDanger: act.isDanger,
                                onTap: act.onTap,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: _sidebarItem(
                        icon: Icons.logout_rounded,
                        label: 'Keluar dari Akun',
                        selected: false,
                        isDanger: true,
                        onTap: () => _confirmLogout(context),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(roleIcon, size: 20, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              pageTitle,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                          AcademicStatusBadge(
                            status: roleBadge,
                            toneOverride: AcademicTone.info,
                            compact: true,
                            showInfoTap: false,
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: AcademicPageBackground(child: activeTab.body),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && selectedIndex != 0) {
          onTabSelected(0);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          elevation: 0,
          titleSpacing: 16,
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          title: Row(
            children: [
              Icon(
                roleIcon,
                size: isCompactMobile ? 22 : 24,
                color: const Color(0xFF0000FE),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pageTitle,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isCompactMobile ? 14 : 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        body: AcademicPageBackground(child: activeTab.body),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
            border: const Border(
              top: BorderSide(color: AppColors.border, width: 1),
            ),
          ),
          child: BottomNavigationBar(
            currentIndex: selectedIndex.clamp(0, primaryTabs.length - 1),
            onTap: (index) {
              if (index == primaryTabs.length) {
                _showMoreSheet(context);
              } else {
                onTabSelected(index);
              }
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: AppColors.primary,
            unselectedItemColor: AppColors.muted,
            iconSize: isCompactMobile ? 20 : 24,
            selectedFontSize: isCompactMobile ? 10 : 11.5,
            unselectedFontSize: isCompactMobile ? 9.5 : 11,
            items: [
              for (final tab in primaryTabs)
                BottomNavigationBarItem(
                  icon: Icon(tab.icon),
                  label: tab.label,
                ),
              const BottomNavigationBarItem(
                icon: Icon(Icons.menu_rounded),
                label: 'Lainnya',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sidebarItem({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    final fg = isDanger
        ? AppColors.danger
        : selected
            ? AppColors.primaryDark
            : AppColors.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: isDanger
                      ? AppColors.danger
                      : selected
                          ? AppColors.primary
                          : AppColors.muted,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: fg,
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
}

/// Footer Profil Resmi Sekolah yang profesional, lengkap, dan informatif.
/// Menampilkan identitas lembaga, legalitas, jurusan, layanan TU, dan kontak
/// resmi di bagian paling bawah halaman pada semua role.
class AcademicSchoolFooter extends StatelessWidget {
  const AcademicSchoolFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo Sekolah
              SizedBox(
                width: 44,
                height: 44,
                child: Image.asset(
                  'assets/images/logo_smk_puger.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.school_rounded,
                    color: AppColors.primary,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Nama Sekolah & Status Rata Tengah
              const Text(
                'SMKS PUGER JEMBER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Sekolah Menengah Kejuruan Pusat Keunggulan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),

              // Legalitas & Kurikulum Rata Tengah
              const Text(
                'NPSN 20523770  •  Akreditasi A  •  Kurikulum Merdeka',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 10),

              // Alamat & Kontak Singkat Rata Tengah
              const Text(
                'Krajan I, Kasiyan Timur, Kec. Puger, Kabupaten Jember, Jawa Timur 68164',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Layanan TU: Senin – Sabtu (07.00 – 15.30 WIB)  •  info@smk-puger.sch.id',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),

              // Kanal Informasi Sekolah
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 6,
                children: [
                  _footerLink(Icons.camera_alt_outlined, 'Instagram', '@smkspuger_official'),
                  _footerLink(Icons.play_arrow_rounded, 'YouTube', 'SMKS Puger Official TV'),
                  _footerLink(Icons.language_rounded, 'Website', 'smk-puger.sch.id'),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(color: AppColors.border, height: 1),
              const SizedBox(height: 12),

              // Copyright Rata Tengah
              const Text(
                '© 2026 SMKS Puger Jember  •  Sistem Digital Terpadu',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _footerLink(IconData icon, String label, String tooltip) {
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Alias kompatibilitas lama yang tidak lagi menumpuk di halaman konten utama
/// karena seluruh profil sekolah telah dipindahkan secara rapi ke footer.
class AcademicSchoolProfileSearchCard extends StatelessWidget {
  const AcademicSchoolProfileSearchCard({
    super.key,
    String? title,
    String? subtitle,
    List<MapEntry<String, String>>? entries,
  });

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Menampilkan dialog konfirmasi sebelum keluar dari sesi pengguna.
Future<void> showConfirmLogoutDialog(
  BuildContext context, {
  required VoidCallback onLogout,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      actionsAlignment: MainAxisAlignment.center,
      title: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.logout_rounded, color: AppColors.danger, size: 22),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              'Keluar dari Sesi?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: const Text(
        'Anda akan keluar dari akun ini dan kembali ke halaman login.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, height: 1.45),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  if (result == true) {
    onLogout();
  }
}

Future<String?> showNisnVerificationDialog(
  BuildContext context, {
  String title = 'Masukkan NISN Siswa',
  String description =
      'Demi privasi data siswa, masukkan 10 digit NISN siswa untuk membuka data tersebut.',
  String? demoHint,
}) {
  final ctrl = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.lock_person_rounded,
              color: AppColors.primary, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style:
                  const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            description,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'NISN Siswa',
              hintText: 'Contoh: 0084129910',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
          ),
          if (demoHint != null) ...[
            const SizedBox(height: 8),
            Text(
              demoHint,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(null),
          child: const Text('Batal'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
          icon: const Icon(Icons.verified_user_rounded, size: 17),
          label: const Text('Buka Data Siswa'),
        ),
      ],
    ),
  );
}

/// Item pintasan menu cepat pada beranda dashboard peran.
class AcademicQuickMenuItem {
  final String title;
  final String meta;
  final IconData icon;
  final VoidCallback onTap;

  const AcademicQuickMenuItem({
    required this.title,
    required this.meta,
    required this.icon,
    required this.onTap,
  });
}

/// Grid menu cepat responsif (2 kolom di ponsel, 3 kolom di layar lebar).
class AcademicQuickMenuGrid extends StatelessWidget {
  final List<AcademicQuickMenuItem> items;

  const AcademicQuickMenuGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 700 ? 3 : 2;
        const spacing = 10.0;
        final tileWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: tileWidth,
                child: InkWell(
                  onTap: item.onTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                item.icon,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Pengalih tab ringkas di bagian atas subhalaman 2 bagian.
class AcademicSegmentedTabs extends StatelessWidget {
  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const AcademicSegmentedTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tabs[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color:
                          selectedIndex == i ? Colors.white : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Subhalaman profil berisi data pribadi dan data akademik/kepegawaian.
class AcademicProfilePage extends StatelessWidget {
  final String firstTitle;
  final List<MapEntry<String, String>> firstEntries;
  final String secondTitle;
  final List<MapEntry<String, String>> secondEntries;

  const AcademicProfilePage({
    super.key,
    required this.firstTitle,
    required this.firstEntries,
    required this.secondTitle,
    required this.secondEntries,
  });

  Widget _column(String title, List<MapEntry<String, String>> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < entries.length; i++) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entries[i].key,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  entries[i].value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          if (i != entries.length - 1)
            const Divider(height: 1, color: AppColors.border),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: isWide
                  ? IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _column(firstTitle, firstEntries)),
                          const VerticalDivider(
                            width: 32,
                            color: AppColors.border,
                          ),
                          Expanded(child: _column(secondTitle, secondEntries)),
                        ],
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _column(firstTitle, firstEntries),
                        const Divider(height: 24, color: AppColors.border),
                        _column(secondTitle, secondEntries),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
