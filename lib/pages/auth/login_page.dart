import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/user_role.dart';
import '../../services/auth_service.dart';
import '../../widgets/academic_widgets.dart';
import '../../widgets/app_header.dart';
import '../guru/guru_dashboard.dart';
import '../kepala_sekolah/kepsek_dashboard.dart';
import '../siswa/siswa_dashboard.dart';
import '../tu/tu_dashboard.dart';
import '../wali_murid/wali_dashboard.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  UserRole _resolveRole(String input) {
    final lower = input.trim().toLowerCase();
    if (lower.contains('guru') ||
        lower.contains('pendidik') ||
        lower.contains('yogi') ||
        lower.startsWith('nip')) {
      return UserRole.guru;
    }
    if (lower.contains('tu') ||
        lower.contains('tata') ||
        lower.contains('admin') ||
        lower.contains('operator')) {
      return UserRole.tu;
    }
    if (lower.contains('kepsek') ||
        lower.contains('kepala') ||
        lower.contains('pimpinan')) {
      return UserRole.kepalaSekolah;
    }
    if (lower.contains('wali') ||
        lower.contains('ortu') ||
        lower.contains('orangtua')) {
      return UserRole.waliMurid;
    }
    return UserRole.siswa;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final role = _resolveRole(_username.text);
    final result = await AuthService().login(
      username: _username.text.trim(),
      password: _password.text,
      role: role,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (!result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      return;
    }

    final Widget destination;
    switch (role) {
      case UserRole.siswa:
        destination = const SiswaDashboard();
      case UserRole.guru:
        destination = const GuruDashboard();
      case UserRole.tu:
        destination = const TuDashboard();
      case UserRole.kepalaSekolah:
        destination = const KepsekDashboard();
      case UserRole.waliMurid:
        destination = const WaliDashboard();
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 860;
    final isCompactMobile = width < 480;

    return Scaffold(
      body: AcademicPageBackground(
        darkSurface: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isCompactMobile ? 14 : 20,
                vertical: isCompactMobile ? 12 : 18,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isWide ? 820 : (isCompactMobile ? 370 : 420),
                ),
                child: isWide
                    ? Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 5, child: _buildShowcasePanel()),
                              Expanded(flex: 5, child: _buildFormPanel()),
                            ],
                          ),
                        ),
                      )
                    : Container(
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.26),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: _buildFormPanel(showCompactLogo: true),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShowcasePanel() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: AppColors.heroStart,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 58,
                    child: Image.asset(
                      'assets/images/logo_smk_puger.png',
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.school_rounded,
                        size: 36,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SMKS PUGER JEMBER',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Portal Akademik, CBT & E-Rapor Digital',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.heroMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _featurePoint(
                Icons.laptop_chromebook_rounded,
                'Jadwal & Ujian CBT Terintegrasi',
                'Akses token wali kelas, soal diacak, mode layar penuh & batas 3x pelanggaran.',
              ),
              const SizedBox(height: 10),
              _featurePoint(
                Icons.location_on_rounded,
                'Presensi Geofencing & Monitoring Real-Time',
                'Validasi lokasi sekolah/PKL dan pantauan kehadiran untuk wali murid & pimpinan.',
              ),
              const SizedBox(height: 10),
              _featurePoint(
                Icons.workspace_premium_rounded,
                'E-Rapor & Administrasi Sekolah Terpadu',
                'Pengolahan nilai KKTP otomatis, surat menyurat TU, dan arsip data induk.',
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: Text(
              'Krajan I, Kasiyan Tim., Kec. Puger, Kab. Jember • Tahun Ajaran 2026/2027',
              style: TextStyle(fontSize: 10.5, color: Color(0xFF93C5FD)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featurePoint(IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: AppColors.heroAccent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFDBEAFE),
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFormPanel({bool showCompactLogo = false}) {
    return Builder(
      builder: (context) {
        final isCompactMobile = MediaQuery.sizeOf(context).width < 480;
        final fieldPadding = EdgeInsets.symmetric(
          horizontal: 12,
          vertical: isCompactMobile ? 10 : 12,
        );
        return Container(
          color: Colors.white,
          padding: EdgeInsets.all(isCompactMobile ? 16 : 22),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showCompactLogo) ...[
                  AppHeader(
                    title: 'SMKS PUGER JEMBER',
                    subtitle: 'Portal Pendidikan & CBT Digital Terpadu',
                    centered: true,
                    compact: isCompactMobile,
                  ),
                  SizedBox(height: isCompactMobile ? 12 : 16),
                ] else ...[
                  const Text(
                    'Selamat Datang Kembali',
                    style: TextStyle(
                      fontSize: 18.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Silakan masuk dengan kredensial sekolah Anda.',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                ],
                TextFormField(
                  controller: _username,
                  textInputAction: TextInputAction.next,
                  style: TextStyle(fontSize: isCompactMobile ? 12.5 : 13.5),
                  decoration: InputDecoration(
                    labelText: 'Username / NIS / NIP',
                    isDense: true,
                    contentPadding: fieldPadding,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Username wajib diisi'
                      : null,
                ),
                SizedBox(height: isCompactMobile ? 10 : 12),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _loading ? null : _login(),
                  style: TextStyle(fontSize: isCompactMobile ? 12.5 : 13.5),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    isDense: true,
                    contentPadding: fieldPadding,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 19,
                      ),
                    ),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Password wajib diisi'
                      : null,
                ),
                SizedBox(height: isCompactMobile ? 16 : 18),
                FilledButton(
                  onPressed: _loading ? null : _login,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.heroStart,
                    padding: EdgeInsets.symmetric(
                      vertical: isCompactMobile ? 12 : 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: isCompactMobile ? 13.5 : 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                SizedBox(height: isCompactMobile ? 10 : 12),
                const Text(
                  'Mode demo: masukkan username (contoh: siswa, guru, tu, kepsek, atau wali) dan password apa saja.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted, fontSize: 10.5),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
