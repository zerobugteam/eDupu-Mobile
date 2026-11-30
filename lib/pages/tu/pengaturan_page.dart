import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../services/cbt_modul_store.dart';
import '../../services/school_data_store.dart';
import '../../widgets/academic_widgets.dart';

enum PengaturanSection { cbt, disiplin, presensi }

class PengaturanPage extends StatefulWidget {
  final PengaturanSection initialSection;

  const PengaturanPage({
    super.key,
    this.initialSection = PengaturanSection.cbt,
  });

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final SchoolDataStore _schoolStore = SchoolDataStore.instance;
  final CbtModulStore _cbtStore = CbtModulStore.instance;

  late PengaturanSection _activeSection;

  // State Pilihan Tingkat, Kelas & Mapel
  String _tingkatTerpilih = 'Kelas 11 (XI)';
  String _kelasTerpilih = 'XI AKL 1';
  String _mapelTerpilih = 'Akuntansi Keuangan';
  String _filterTingkatTabel = 'Semua';
  String _searchQuery = '';

  late final TextEditingController _tokenCtrl;
  late final TextEditingController _searchCtrl;
  late int _cbtDurasi;
  late int _cbtBatasPelanggaran;
  late int _batasPoinSp;
  late double _radiusMeter;
  late String _jamMasuk;
  late String _jamPulang;
  late bool _geofencingAktif;
  late bool _validasiSelfieAktif;
  late bool _eRaporWaliAktif;
  late bool _notifikasiIzinDigital;

  @override
  void initState() {
    super.initState();
    _activeSection = widget.initialSection;
    _tokenCtrl = TextEditingController(
      text: _schoolStore.getTokenCbt(mapel: _mapelTerpilih, kelas: _kelasTerpilih),
    );
    _searchCtrl = TextEditingController();
    _cbtDurasi = _schoolStore.cbtDurasiMenitDefault;
    _cbtBatasPelanggaran = _schoolStore.cbtBatasPelanggaran;
    _batasPoinSp = _schoolStore.batasPoinPelanggaranSp;
    _radiusMeter = _schoolStore.radiusPresensiMeter;
    _jamMasuk = _schoolStore.jamMasukMaksimal;
    _jamPulang = _schoolStore.jamPulangMinimal;
    _geofencingAktif = _schoolStore.geofencingWajibAktif;
    _validasiSelfieAktif = _schoolStore.validasiSelfieAktif;
    _eRaporWaliAktif = true;
    _notifikasiIzinDigital = true;
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<String> _getKelasByTingkat(String tingkat) {
    if (tingkat.contains('10')) {
      return ['X AKL 1', 'X MPLB 1', 'X ULP 1', 'X KL 1'];
    } else if (tingkat.contains('11')) {
      return ['XI AKL 1', 'XI MPLB 1', 'XI ULP 1', 'XI KL 1'];
    } else {
      return ['XII AKL 1', 'XII MPLB 1', 'XII ULP 1', 'XII KL 1'];
    }
  }

  List<String> _getMapelByTingkat(String tingkat) {
    return _schoolStore.mapelPerTingkat[tingkat] ?? [
      'Matematika Kejuruan',
      'Bahasa Indonesia',
      'Kompetensi Kejuruan',
    ];
  }

  void _onTingkatChanged(String tingkat) {
    setState(() {
      _tingkatTerpilih = tingkat;
      final kelasList = _getKelasByTingkat(tingkat);
      _kelasTerpilih = kelasList.first;
      final mapelList = _getMapelByTingkat(tingkat);
      _mapelTerpilih = mapelList.first;
      _tokenCtrl.text = _schoolStore.getTokenCbt(
        mapel: _mapelTerpilih,
        kelas: _kelasTerpilih,
      );
    });
  }

  void _onKelasChanged(String kelas) {
    setState(() {
      _kelasTerpilih = kelas;
      _tokenCtrl.text = _schoolStore.getTokenCbt(
        mapel: _mapelTerpilih,
        kelas: _kelasTerpilih,
      );
    });
  }

  void _onMapelChanged(String mapel) {
    setState(() {
      _mapelTerpilih = mapel;
      _tokenCtrl.text = _schoolStore.getTokenCbt(
        mapel: _mapelTerpilih,
        kelas: _kelasTerpilih,
      );
    });
  }

  String _ekstrakKodeMapel(String mapel) {
    final m = mapel.toUpperCase();
    if (m.contains('AKUNTANSI') || m.contains('PAJAK') || m.contains('MYOB')) {
      return 'AKL';
    }
    if (m.contains('PERKANTORAN') ||
        m.contains('KORESPONDENSI') ||
        m.contains('KEARSIPAN') ||
        m.contains('LAYANAN BISNIS')) {
      return 'MPLB';
    }
    if (m.contains('PARIWISATA') ||
        m.contains('WISATA') ||
        m.contains('TIKET') ||
        m.contains('GUIDING')) {
      return 'ULP';
    }
    if (m.contains('KULINER') ||
        m.contains('PASTRY') ||
        m.contains('BOGA') ||
        m.contains('HIDANG') ||
        m.contains('MAKANAN')) {
      return 'KL';
    }
    if (m.contains('MATEMATIKA')) return 'MTK';
    if (m.contains('INDONESIA')) return 'BIND';
    if (m.contains('INGGRIS')) return 'BING';
    if (m.contains('AGAMA')) return 'PAI';
    if (m.contains('PKK') || m.contains('KREATIF')) return 'PKK';
    return 'CBT';
  }

  void _generateTokenBaru() {
    final kode = _ekstrakKodeMapel(_mapelTerpilih);
    String tkt = 'XI';
    if (_tingkatTerpilih.contains('10')) tkt = 'X';
    if (_tingkatTerpilih.contains('12')) tkt = 'XII';

    final cleanKelas = _kelasTerpilih.replaceAll(' ', '').replaceAll('XI', '').replaceAll('XII', '').replaceAll('X', '');
    final randomNum = 1000 + Random().nextInt(9000);
    final tokenBaru = '$kode-$tkt$cleanKelas-$randomNum';

    setState(() {
      _tokenCtrl.text = tokenBaru;
    });

    _simpanTokenMapel();
  }

  void _simpanTokenMapel() {
    final token = _tokenCtrl.text.trim().toUpperCase();
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Token CBT tidak boleh kosong.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final kodeMapel = _ekstrakKodeMapel(_mapelTerpilih);
    _schoolStore.simpanTokenCbtMapel(
      tingkat: _tingkatTerpilih,
      kelas: _kelasTerpilih,
      mapel: _mapelTerpilih,
      kodeMapel: kodeMapel,
      token: token,
      durasiMenit: _cbtDurasi,
    );

    _cbtStore.sesuaikanDenganPengaturanSekolah(
      durasiMenit: _cbtDurasi,
    );

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Token CBT Disimpan: $_mapelTerpilih ($_kelasTerpilih): $token',
        ),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _salinToken(String token, String label) {
    Clipboard.setData(ClipboardData(text: token.trim()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Token CBT $label ($token) disalin ke clipboard!'),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _muatKeForm(TokenCbtItem item) {
    setState(() {
      _tingkatTerpilih = item.tingkat;
      _kelasTerpilih = item.kelas;
      _mapelTerpilih = item.mapel;
      _tokenCtrl.text = item.token;
      _cbtDurasi = item.durasiMenit;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memuat konfigurasi ${item.mapel} (${item.kelas}) ke formulir.'),
        backgroundColor: AppColors.primary,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _simpanSeluruhPengaturan() {
    final token = _tokenCtrl.text.trim().toUpperCase();
    if (token.isNotEmpty) {
      _simpanTokenMapel();
    }

    _schoolStore.updatePengaturanSistem(
      cbtDurasiMenit: _cbtDurasi,
      cbtToken: token.isNotEmpty ? token : null,
      kelasKhusus: _kelasTerpilih,
      cbtBatasPelanggaran: _cbtBatasPelanggaran,
      batasPoinPelanggaranSp: _batasPoinSp,
      radiusPresensiMeter: _radiusMeter,
      jamMasukMaksimal: _jamMasuk,
      jamPulangMinimal: _jamPulang,
      geofencingWajibAktif: _geofencingAktif,
      validasiSelfieAktif: _validasiSelfieAktif,
    );

    _cbtStore.sesuaikanDenganPengaturanSekolah(durasiMenit: _cbtDurasi);

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Seluruh pengaturan CBT (Token Mapel/Kelas 10-12, $_cbtDurasi mnt, ${_cbtBatasPelanggaran}x pelanggaran), '
                'Batas SP ($_batasPoinSp poin), & Radius Absensi (${_radiusMeter.toInt()}m) berhasil disinkronkan!',
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter tabel daftar token
    final daftarFiltered = _schoolStore.daftarTokenCbt.where((item) {
      final matchesTingkat = _filterTingkatTabel == 'Semua' ||
          item.tingkat.contains(_filterTingkatTabel.replaceAll('Kelas ', '').split(' ').first);
      final query = _searchQuery.toLowerCase().trim();
      final matchesSearch = query.isEmpty ||
          item.mapel.toLowerCase().contains(query) ||
          item.kelas.toLowerCase().contains(query) ||
          item.token.toLowerCase().contains(query);
      return matchesTingkat && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Navigasi 3 Sub-Menu Pengaturan agar tidak perlu scroll panjang
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      for (final tab in const [
                        (PengaturanSection.cbt, 'CBT & Token', Icons.vpn_key_rounded),
                        (PengaturanSection.disiplin, 'Poin & SP', Icons.gavel_rounded),
                        (PengaturanSection.presensi, 'Presensi GPS', Icons.location_on_rounded),
                      ])
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _activeSection = tab.$1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                              decoration: BoxDecoration(
                                color: _activeSection == tab.$1
                                    ? AppColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    tab.$3,
                                    size: 16,
                                    color: _activeSection == tab.$1
                                        ? Colors.white
                                        : AppColors.muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      tab.$2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _activeSection == tab.$1
                                            ? Colors.white
                                            : AppColors.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                if (_activeSection == PengaturanSection.cbt) ...[
                // SECTION 1: PEMBUATAN TOKEN CBT PER MAPEL & TINGKAT KELAS 10-12
                AcademicSectionCard(
                  title: 'Pembuatan Token CBT Per Mata Pelajaran & Kelas (10-12)',
                  subtitle:
                      'Setiap mata pelajaran dan setiap rombel kelas memiliki token ujian yang berbeda dan terlindungi.',
                  icon: Icons.vpn_key_rounded,
                  trailing: AcademicStatusBadge(
                    status: '$_kelasTerpilih • ${_ekstrakKodeMapel(_mapelTerpilih)}',
                    toneOverride: AcademicTone.info,
                    compact: true,
                  ),
                  children: [
                    // STEP 1: PILIH TINGKAT KELAS (10, 11, 12)
                    const Text(
                      '1. Pilih Tingkat Kelas (10, 11, atau 12):',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _schoolStore.daftarTingkat.map((tingkat) {
                        final isSel = _tingkatTerpilih == tingkat;
                        return ChoiceChip(
                          avatar: Icon(
                            isSel ? Icons.check_circle_rounded : Icons.school_outlined,
                            size: 16,
                            color: isSel ? Colors.white : AppColors.primary,
                          ),
                          label: Text(tingkat),
                          selected: isSel,
                          onSelected: (_) => _onTingkatChanged(tingkat),
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? Colors.white : AppColors.text,
                            fontSize: 12.5,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // STEP 2: PILIH ROMBEL KELAS & MATA PELAJARAN
                    LayoutBuilder(
                      builder: (ctx, constraints) {
                        final isNarrow = constraints.maxWidth < 620;
                        final kelasWidget = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '2. Rombongan Belajar (Kelas):',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _kelasTerpilih,
                              isExpanded: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.background,
                                prefixIcon: const Icon(Icons.meeting_room_outlined, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              items: _getKelasByTingkat(_tingkatTerpilih)
                                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) _onKelasChanged(v);
                              },
                            ),
                          ],
                        );

                        final mapelWidget = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '3. Mata Pelajaran:',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: _mapelTerpilih,
                              isExpanded: true,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: AppColors.background,
                                prefixIcon: const Icon(Icons.menu_book_rounded, size: 20),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              items: _getMapelByTingkat(_tingkatTerpilih)
                                  .map((m) => DropdownMenuItem(
                                        value: m,
                                        child: Text(
                                          m,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) _onMapelChanged(v);
                              },
                            ),
                          ],
                        );

                        if (isNarrow) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              kelasWidget,
                              const SizedBox(height: 12),
                              mapelWidget,
                            ],
                          );
                        } else {
                          return Row(
                            children: [
                              Expanded(flex: 2, child: kelasWidget),
                              const SizedBox(width: 12),
                              Expanded(flex: 3, child: mapelWidget),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // STEP 3: INPUT TOKEN KHUSUS MAPEL & KELAS INI
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '4. Token CBT ($_kelasTerpilih • $_mapelTerpilih):',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Kode: ${_ekstrakKodeMapel(_mapelTerpilih)}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Baris Input Token & Salin
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _tokenCtrl,
                            textCapitalization: TextCapitalization.characters,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                              fontSize: 16,
                              color: AppColors.primaryDark,
                            ),
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.vpn_key_rounded, color: AppColors.primary),
                              hintText: 'Contoh: AKL-XIAKL1-26',
                              filled: true,
                              fillColor: AppColors.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Salin Token Ini',
                          onPressed: () => _salinToken(_tokenCtrl.text, '$_mapelTerpilih ($_kelasTerpilih)'),
                          icon: const Icon(Icons.copy_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Tombol Aksi Acak & Simpan Token dalam Wrap Responsif
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _generateTokenBaru,
                          icon: const Icon(Icons.autorenew_rounded, size: 18),
                          label: const Text('Acak Token Baru'),
                        ),
                        FilledButton.icon(
                          onPressed: _simpanTokenMapel,
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: const Text('Simpan Token Mapel Ini'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // TABEL DAFTAR TOKEN AKTIF DENGAN FILTER TINGKAT (10, 11, 12)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Daftar Token CBT Aktif (Tingkat 10 - 12):',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${daftarFiltered.length} Token',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Filter Chips
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: ['Semua', '10', '11', '12'].map((tkt) {
                        final isSel = _filterTingkatTabel == (tkt == 'Semua' ? 'Semua' : 'Kelas $tkt');
                        return FilterChip(
                          label: Text(tkt == 'Semua' ? 'Semua Tingkat' : 'Kelas $tkt'),
                          selected: isSel,
                          onSelected: (_) => setState(() {
                            _filterTingkatTabel = tkt == 'Semua' ? 'Semua' : 'Kelas $tkt';
                          }),
                          selectedColor: AppColors.primary.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontSize: 11.5,
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? AppColors.primaryDark : AppColors.text,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Search Bar Mandiri
                    SizedBox(
                      height: 40,
                      child: TextField(
                        controller: _searchCtrl,
                        decoration: InputDecoration(
                          hintText: 'Cari mata pelajaran atau kelas...',
                          hintStyle: const TextStyle(fontSize: 12),
                          prefixIcon: const Icon(Icons.search_rounded, size: 18),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onChanged: (v) => setState(() => _searchQuery = v),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Daftar Item Token
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        children: [
                          if (daftarFiltered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Text(
                                'Tidak ada token CBT yang sesuai filter.',
                                style: TextStyle(color: AppColors.muted),
                              ),
                            ),
                          for (int i = 0; i < daftarFiltered.length; i++) ...[
                            () {
                              final item = daftarFiltered[i];
                              final isCurrent = _kelasTerpilih == item.kelas && _mapelTerpilih == item.mapel;
                              return InkWell(
                                onTap: () => _muatKeForm(item),
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  color: isCurrent ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          // Tingkat & Kelas Badge
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: item.tingkat.contains('10')
                                                  ? const Color(0xFFEFF6FF)
                                                  : item.tingkat.contains('11')
                                                      ? const Color(0xFFF0FDF4)
                                                      : const Color(0xFFFFFBEB),
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(
                                                color: item.tingkat.contains('10')
                                                    ? const Color(0xFFBFDBFE)
                                                    : item.tingkat.contains('11')
                                                        ? const Color(0xFFBBF7D0)
                                                        : const Color(0xFFFDE68A),
                                              ),
                                            ),
                                            child: Text(
                                              item.kelas,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 11,
                                                color: item.tingkat.contains('10')
                                                    ? const Color(0xFF1E40AF)
                                                    : item.tingkat.contains('11')
                                                        ? const Color(0xFF166534)
                                                        : const Color(0xFF92400E),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),

                                          // Mapel & Tingkat
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.mapel,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    fontSize: 13,
                                                    color: isCurrent ? AppColors.primaryDark : AppColors.text,
                                                  ),
                                                ),
                                                Text(
                                                  '${item.tingkat} • ${item.durasiMenit} Menit',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Token Badge
                                          Flexible(
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: isCurrent ? AppColors.primary : AppColors.surface,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: isCurrent ? AppColors.primary : AppColors.border,
                                                ),
                                              ),
                                              child: Text(
                                                item.token,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  letterSpacing: 1.0,
                                                  fontSize: 12,
                                                  color: isCurrent ? Colors.white : AppColors.primaryDark,
                                                ),
                                              ),
                                            ),
                                          ),
                                          // Tombol Salin
                                          IconButton(
                                            icon: const Icon(Icons.copy_rounded, size: 16),
                                            tooltip: 'Salin Token ${item.token}',
                                            onPressed: () => _salinToken(item.token, '${item.mapel} (${item.kelas})'),
                                            color: AppColors.muted,
                                            visualDensity: VisualDensity.compact,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }(),
                            if (i != daftarFiltered.length - 1)
                              const Divider(height: 1, color: AppColors.border),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Durasi Waktu CBT
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Durasi Waktu Ujian CBT Standar:',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_cbtDurasi Menit',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _cbtDurasi.toDouble(),
                      min: 15,
                      max: 180,
                      divisions: 33,
                      label: '$_cbtDurasi Menit',
                      activeColor: AppColors.primary,
                      onChanged: (v) => setState(() => _cbtDurasi = (v / 5).round() * 5),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [30, 45, 60, 90, 120].map((menit) {
                        final isSel = _cbtDurasi == menit;
                        return ChoiceChip(
                          label: Text('$menit Menit'),
                          selected: isSel,
                          onSelected: (_) => setState(() => _cbtDurasi = menit),
                          selectedColor: AppColors.primary.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? AppColors.primaryDark : AppColors.text,
                            fontSize: 12,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Batas Toleransi Pelanggaran CBT
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Batas Toleransi Pelanggaran Ujian CBT:',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_cbtBatasPelanggaran Kali Kesempatan',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF991B1B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Jika siswa keluar dari mode layar penuh atau beralih tab sebanyak batas ini, lembar ujian otomatis tersubmit dan akun terkunci.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        (1, '1x (Sangat Ketat)'),
                        (2, '2x (Ketat)'),
                        (3, '3x (Standar Sekolah)'),
                        (5, '5x (Toleran)'),
                      ].map((item) {
                        final isSel = _cbtBatasPelanggaran == item.$1;
                        return ChoiceChip(
                          label: Text(item.$2),
                          selected: isSel,
                          onSelected: (_) => setState(() => _cbtBatasPelanggaran = item.$1),
                          selectedColor: const Color(0xFFFEE2E2),
                          labelStyle: TextStyle(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? const Color(0xFF991B1B) : AppColors.text,
                            fontSize: 12,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                ],

                if (_activeSection == PengaturanSection.disiplin) ...[
                // SECTION 2: BATAS PELANGGARAN KEDISIPLINAN SISWA
                AcademicSectionCard(
                  title: 'Batas Poin Pelanggaran & Kedisiplinan Siswa',
                  subtitle:
                      'Standar batas poin akumulasi tata tertib sebelum penerbitan Surat Peringatan (SP) dan pemanggilan orang tua.',
                  icon: Icons.gavel_rounded,
                  trailing: AcademicStatusBadge(
                    status: 'Ambang SP: $_batasPoinSp Poin',
                    toneOverride: AcademicTone.warning,
                    compact: true,
                  ),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Batas Poin SP 1 / Panggilan Orang Tua:',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$_batasPoinSp Poin Pelanggaran',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _batasPoinSp.toDouble(),
                      min: 25,
                      max: 200,
                      divisions: 35,
                      label: '$_batasPoinSp Poin',
                      activeColor: const Color(0xFFD97706),
                      onChanged: (v) => setState(() => _batasPoinSp = (v / 5).round() * 5),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [50, 75, 100, 150].map((poin) {
                        final isSel = _batasPoinSp == poin;
                        return ChoiceChip(
                          label: Text('$poin Poin ${poin == 100 ? "(Standar)" : ""}'),
                          selected: isSel,
                          onSelected: (_) => setState(() => _batasPoinSp = poin),
                          selectedColor: const Color(0xFFFEF3C7),
                          labelStyle: TextStyle(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? const Color(0xFF92400E) : AppColors.text,
                            fontSize: 12,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.shield_outlined, size: 16, color: AppColors.muted),
                              SizedBox(width: 6),
                              Text(
                                'Status Akumulasi Poin Siswa Saat Ini:',
                                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: const [
                              AcademicStatusBadge(
                                status: 'Ahmad Zeki: 10 Poin (Aman)',
                                toneOverride: AcademicTone.info,
                                compact: true,
                              ),
                              AcademicStatusBadge(
                                status: 'Bima Saputra: 25 Poin (Perhatian)',
                                toneOverride: AcademicTone.warning,
                                compact: true,
                              ),
                              AcademicStatusBadge(
                                status: 'Nadia Kusuma: 0 Poin (Tertib)',
                                toneOverride: AcademicTone.success,
                                compact: true,
                              ),
                              AcademicStatusBadge(
                                status: 'Dewi Lestari: 0 Poin (Tertib)',
                                toneOverride: AcademicTone.success,
                                compact: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ],

                if (_activeSection == PengaturanSection.presensi) ...[
                // SECTION 3: PENGATURAN PRESENSI & RADIUS GPS (BERAPA METER)
                AcademicSectionCard(
                  title: 'Pengaturan Presensi & Radius GPS Geofencing',
                  subtitle:
                      'Toleransi jarak radius meter dari titik koordinat SMKS Puger Jember untuk absensi siswa dan guru.',
                  icon: Icons.location_on_rounded,
                  trailing: AcademicStatusBadge(
                    status: '${_radiusMeter.toInt()} Meter',
                    toneOverride: AcademicTone.success,
                    compact: true,
                  ),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Jarak Toleransi Radius Presensi:',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            '${_radiusMeter.toInt()} Meter dari Sekolah',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Slider(
                      value: _radiusMeter,
                      min: 20,
                      max: 1000,
                      divisions: 98,
                      label: '${_radiusMeter.toInt()} Meter',
                      activeColor: AppColors.success,
                      onChanged: (v) => setState(() => _radiusMeter = ((v / 10).round() * 10).toDouble()),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        (50.0, '50 m (Ketat Area Gedung)'),
                        (100.0, '100 m (Standar Sekolah)'),
                        (250.0, '250 m (Area Gerbang & Parkir)'),
                        (500.0, '500 m (Kampus Luas & PKL Dekat)'),
                      ].map((item) {
                        final isSel = _radiusMeter == item.$1;
                        return ChoiceChip(
                          label: Text(item.$2),
                          selected: isSel,
                          onSelected: (_) => setState(() => _radiusMeter = item.$1),
                          selectedColor: AppColors.success.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                            color: isSel ? AppColors.success : AppColors.text,
                            fontSize: 12,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.pin_drop_rounded, size: 16, color: AppColors.primary),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Titik Pusat Geofencing SMKS Puger Jember:',
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Latitude: -8.358500 • Longitude: 113.479200 (Krajan I, Kasiyan Timur, Puger)',
                            style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Siswa & Guru di luar radius ${_radiusMeter.toInt()} meter akan ditolak saat absensi masuk/pulang.',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 24, color: AppColors.border),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Batas Jam Masuk Pagi',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                initialValue: _jamMasuk,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.background,
                                  prefixIcon: const Icon(Icons.access_time_rounded, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                                onChanged: (v) => _jamMasuk = v,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Batas Jam Pulang Sore',
                                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                              ),
                              const SizedBox(height: 4),
                              TextFormField(
                                initialValue: _jamPulang,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.background,
                                  prefixIcon: const Icon(Icons.access_time_filled_rounded, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                                onChanged: (v) => _jamPulang = v,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Wajib Geofencing GPS Presensi',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      subtitle: const Text(
                        'Memeriksa jarak real-time perangkat terhadap radius sekolah.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      value: _geofencingAktif,
                      onChanged: (v) => setState(() => _geofencingAktif = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Validasi Ganda Foto Selfie Presensi',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      subtitle: const Text(
                        'Wajib mengambil foto kamera depan saat jam masuk & pulang.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      value: _validasiSelfieAktif,
                      onChanged: (v) => setState(() => _validasiSelfieAktif = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Transparansi Nilai & E-Rapor Wali Murid',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      subtitle: const Text(
                        'Menampilkan perkembangan nilai harian secara live pada portal wali murid.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      value: _eRaporWaliAktif,
                      onChanged: (v) => setState(() => _eRaporWaliAktif = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Surat Izin / Sakit Digital Terintegrasi',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      subtitle: const Text(
                        'Pengajuan izin dari wali murid otomatis merubah status kehadiran di TU & Guru.',
                        style: TextStyle(fontSize: 11.5),
                      ),
                      value: _notifikasiIzinDigital,
                      onChanged: (v) => setState(() => _notifikasiIzinDigital = v),
                    ),
                  ],
                ),
                ],
                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: _simpanSeluruhPengaturan,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.save_rounded, size: 20),
                  label: const Text(
                    'Simpan & Sinkronkan Seluruh Pengaturan Sistem',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
        const AcademicSchoolFooter(),
      ],
    );
  }
}
