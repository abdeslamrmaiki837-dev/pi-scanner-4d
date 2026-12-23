import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const PiScannerApp());
}

// ============================================================================
// 1. LANGUAGES & PERSISTENCE (8 LANGUAGES + RTL FOR ARABIC)
// ============================================================================

enum AppLang { ar, en, fr, es, it, de, pt, tr }

class AppLangItem {
  final AppLang lang;
  final String code;
  final String title;
  final String flag;
  final bool rtl;
  const AppLangItem(
    this.lang,
    this.code,
    this.title,
    this.flag, {
    this.rtl = false,
  });
}

const kLangs = <AppLangItem>[
  AppLangItem(AppLang.ar, 'ar', 'ARABIC', '🇸🇦', rtl: true),
  AppLangItem(AppLang.en, 'en', 'ENGLISH', '🇬🇧'),
  AppLangItem(AppLang.fr, 'fr', 'FRENCH', '🇫🇷'),
  AppLangItem(AppLang.es, 'es', 'SPANISH', '🇪🇸'),
  AppLangItem(AppLang.it, 'it', 'ITALY', '🇮🇹'),
  AppLangItem(AppLang.de, 'de', 'GERMAN', '🇩🇪'),
  AppLangItem(AppLang.pt, 'pt', 'PORTUGUESE', '🇵🇹'),
  AppLangItem(AppLang.tr, 'tr', 'TURKISH', '🇹🇷'),
];

class LangStore {
  static Future<File> _langFile() async =>
      File('${Directory.systemTemp.path}/pi_scanner_4d_lang.txt');

  static Future<File> _firstRunFile() async =>
      File('${Directory.systemTemp.path}/pi_scanner_4d_lang_done.flag');

  static Future<AppLang> loadLang() async {
    try {
      final f = await _langFile();
      if (await f.exists()) {
        final code = (await f.readAsString()).trim();
        return kLangs
            .firstWhere((e) => e.code == code, orElse: () => kLangs[0])
            .lang;
      }
    } catch (_) {}
    return AppLang.ar;
  }

  static Future<void> saveLang(AppLang lang) async {
    try {
      final f = await _langFile();
      final code = kLangs.firstWhere((e) => e.lang == lang).code;
      await f.writeAsString(code);
    } catch (_) {}
  }

  static Future<bool> hasSelectedBefore() async {
    try {
      return await (await _firstRunFile()).exists();
    } catch (_) {
      return false;
    }
  }

  static Future<void> markSelected() async {
    try {
      await (await _firstRunFile()).writeAsString('1');
    } catch (_) {}
  }
}

class AppStrings {
  final AppLang lang;
  const AppStrings(this.lang);

  static const Map<String, Map<AppLang, String>> _t = {
    'disconnected': {
      AppLang.ar: 'غير متصل',
      AppLang.en: 'Disconnected',
      AppLang.fr: 'Déconnecté',
      AppLang.es: 'Desconectado',
      AppLang.it: 'Disconnesso',
      AppLang.de: 'Getrennt',
      AppLang.pt: 'Desconectado',
      AppLang.tr: 'Bağlantı Yok',
    },
    'connected': {
      AppLang.ar: 'متصل',
      AppLang.en: 'Connected',
      AppLang.fr: 'Connecté',
      AppLang.es: 'Conectado',
      AppLang.it: 'Connesso',
      AppLang.de: 'Verbunden',
      AppLang.pt: 'Conectado',
      AppLang.tr: 'Bağlı',
    },
    'free_edition': {
      AppLang.ar: 'النسخة المجانية',
      AppLang.en: 'Free Edition',
      AppLang.fr: 'Édition Gratuite',
      AppLang.es: 'Edición Gratuita',
      AppLang.it: 'Edizione Gratuita',
      AppLang.de: 'Kostenlose Version',
      AppLang.pt: 'Edição Gratuita',
      AppLang.tr: 'Ücretsiz Sürüm',
    },
    'live_scan': {
      AppLang.ar: 'مسح مباشر',
      AppLang.en: 'Live Scan',
      AppLang.fr: 'Scan en direct',
      AppLang.es: 'Escaneo en vivo',
      AppLang.it: 'Scansione live',
      AppLang.de: 'Live-Scan',
      AppLang.pt: 'Varredura ao vivo',
      AppLang.tr: 'Canlı Tarama',
    },
    'scan_3d': {
      AppLang.ar: 'مسح ثلاثي الأبعاد',
      AppLang.en: '3D Scan',
      AppLang.fr: 'Scan 3D',
      AppLang.es: 'Escaneo 3D',
      AppLang.it: 'Scansione 3D',
      AppLang.de: '3D-Scan',
      AppLang.pt: 'Varredura 3D',
      AppLang.tr: '3B Tarama',
    },
    'analysis': {
      AppLang.ar: 'التحليل والفلترة',
      AppLang.en: 'Analysis & Filter',
      AppLang.fr: 'Analyse et filtre',
      AppLang.es: 'Análisis y filtro',
      AppLang.it: 'Analisi e filtro',
      AppLang.de: 'Analyse & Filter',
      AppLang.pt: 'Análise e filtro',
      AppLang.tr: 'Analiz ve Filtre',
    },
    'saved_files': {
      AppLang.ar: 'الملفات المحفوظة',
      AppLang.en: 'Saved Files',
      AppLang.fr: 'Fichiers enregistrés',
      AppLang.es: 'Archivos guardados',
      AppLang.it: 'File salvati',
      AppLang.de: 'Gespeicherte Dateien',
      AppLang.pt: 'Arquivos salvos',
      AppLang.tr: 'Kaydedilen Dosyalar',
    },
    'bluetooth': {
      AppLang.ar: 'البلوتوث',
      AppLang.en: 'Bluetooth',
      AppLang.fr: 'Bluetooth',
      AppLang.es: 'Bluetooth',
      AppLang.it: 'Bluetooth',
      AppLang.de: 'Bluetooth',
      AppLang.pt: 'Bluetooth',
      AppLang.tr: 'Bluetooth',
    },
    'settings': {
      AppLang.ar: 'الإعدادات',
      AppLang.en: 'Settings',
      AppLang.fr: 'Paramètres',
      AppLang.es: 'Ajustes',
      AppLang.it: 'Impostazioni',
      AppLang.de: 'Einstellungen',
      AppLang.pt: 'Configurações',
      AppLang.tr: 'Ayarlar',
    },
    'language': {
      AppLang.ar: 'اللغة',
      AppLang.en: 'Language',
      AppLang.fr: 'Langue',
      AppLang.es: 'Idioma',
      AppLang.it: 'Lingua',
      AppLang.de: 'Sprache',
      AppLang.pt: 'Idioma',
      AppLang.tr: 'Dil',
    },
    'idle': {
      AppLang.ar: 'بانتظار بدء المسح من الجهاز',
      AppLang.en: 'Waiting for Device Scan',
      AppLang.fr: 'En attente du scan',
      AppLang.es: 'Esperando escaneo',
      AppLang.it: 'In attesa di scansione',
      AppLang.de: 'Warte auf Scan',
      AppLang.pt: 'Aguardando leitura',
      AppLang.tr: 'Cihaz Taraması Bekleniyor',
    },
    'single_scan': {
      AppLang.ar: 'قراءة فردية من الجهاز',
      AppLang.en: 'Single Scan',
      AppLang.fr: 'Scan unique',
      AppLang.es: 'Escaneo único',
      AppLang.it: 'Scansione singola',
      AppLang.de: 'Einzelscan',
      AppLang.pt: 'Leitura única',
      AppLang.tr: 'Tek Tarama',
    },
    'auto_scan': {
      AppLang.ar: 'مسح تلقائي نشط',
      AppLang.en: 'Auto Scan Active',
      AppLang.fr: 'Scan auto actif',
      AppLang.es: 'Auto escaneo activo',
      AppLang.it: 'Auto scansione attiva',
      AppLang.de: 'Auto-Scan aktiv',
      AppLang.pt: 'Auto varredura ativa',
      AppLang.tr: 'Otomatik Tarama Aktif',
    },
    'calibrating': {
      AppLang.ar: 'معايرة الحساسين...',
      AppLang.en: 'Calibrating Sensors...',
      AppLang.fr: 'Étalonnage capteurs...',
      AppLang.es: 'Calibrando sensores...',
      AppLang.it: 'Calibrazione sensori...',
      AppLang.de: 'Sensoren kalibrieren...',
      AppLang.pt: 'Calibrando sensores...',
      AppLang.tr: 'Sensörler Kalibre Ediliyor...',
    },
    'reset_grid': {
      AppLang.ar: 'إعادة تعيين عينات الشبكة',
      AppLang.en: 'Reset Grid Samples',
      AppLang.fr: 'Réinitialiser la grille',
      AppLang.es: 'Reiniciar muestras',
      AppLang.it: 'Reimposta griglia',
      AppLang.de: 'Raster zurücksetzen',
      AppLang.pt: 'Reiniciar grade',
      AppLang.tr: 'Izgara Örneklerini Sıfırla',
    },
    'saved_msg': {
      AppLang.ar: 'تم حفظ ملف المسح CSV',
      AppLang.en: 'Scan CSV saved',
      AppLang.fr: 'CSV enregistré',
      AppLang.es: 'CSV guardado',
      AppLang.it: 'CSV salvato',
      AppLang.de: 'CSV gespeichert',
      AppLang.pt: 'CSV salvo',
      AppLang.tr: 'CSV kaydedildi',
    },
  };

  String tr(String key) => _t[key]?[lang] ?? _t[key]?[AppLang.en] ?? key;
}

// ============================================================================
// 2. TELEMETRY PARSER & COLOR PALETTE (METAL=RED, VOID=BLUE, GROUND=GREEN)
// ============================================================================

enum DeviceMode { idle, singleScan, autoScan, calibrating }

class TelemetryState {
  final DeviceMode mode;
  final double? s1;
  final double? s2;
  final double? diff;
  final double baseline;
  final String lastRaw;

  const TelemetryState({
    this.mode = DeviceMode.idle,
    this.s1,
    this.s2,
    this.diff,
    this.baseline = 150.0,
    this.lastRaw = '',
  });

  TelemetryState copyWith({
    DeviceMode? mode,
    double? s1,
    double? s2,
    double? diff,
    double? baseline,
    String? lastRaw,
  }) {
    return TelemetryState(
      mode: mode ?? this.mode,
      s1: s1 ?? this.s1,
      s2: s2 ?? this.s2,
      diff: diff ?? this.diff,
      baseline: baseline ?? this.baseline,
      lastRaw: lastRaw ?? this.lastRaw,
    );
  }
}

class TelemetryParser {
  static TelemetryState parseLine(String raw, TelemetryState prev) {
    final line = raw.trim();
    if (line.isEmpty) return prev;
    final upper = line.toUpperCase();

    if (upper.contains('CAL')) {
      final newBase = (prev.s1 != null && prev.s2 != null)
          ? ((prev.s1! + prev.s2!) * 0.5)
          : prev.baseline;
      return prev.copyWith(
        mode: DeviceMode.calibrating,
        baseline: newBase,
        lastRaw: line,
      );
    }

    if (upper.contains('AUTO_ON') || upper == 'AUTO') {
      return prev.copyWith(mode: DeviceMode.autoScan, lastRaw: line);
    }

    if (upper.contains('AUTO_OFF') || upper.contains('STOP')) {
      return prev.copyWith(mode: DeviceMode.idle, lastRaw: line);
    }

    final parts = line.split(RegExp(r'[,;\s]+'));
    if (parts.length >= 2) {
      final s1 = double.tryParse(parts[0]);
      final s2 = double.tryParse(parts[1]);
      if (s1 != null && s2 != null) {
        final diff = parts.length >= 3
            ? (double.tryParse(parts[2]) ?? (s1 - s2))
            : (s1 - s2);
        final nextMode = prev.mode == DeviceMode.autoScan
            ? DeviceMode.autoScan
            : DeviceMode.singleScan;
        return prev.copyWith(
          mode: nextMode,
          s1: s1,
          s2: s2,
          diff: diff,
          lastRaw: line,
        );
      }
    }

    final single = double.tryParse(line);
    if (single != null) {
      final nextMode = prev.mode == DeviceMode.autoScan
          ? DeviceMode.autoScan
          : DeviceMode.singleScan;
      return prev.copyWith(
        mode: nextMode,
        s1: single,
        diff: single - prev.baseline,
        lastRaw: line,
      );
    }

    return prev.copyWith(lastRaw: line);
  }
}

Color scannerPaletteColor(double value, {double baseline = 150.0}) {
  if (value <= baseline - 40) {
    final t = ((baseline - 40 - value) / 50.0).clamp(0.0, 1.0);
    return Color.lerp(const Color(0xFF0055FF), const Color(0xFF001166), t) ??
        const Color(0xFF0055FF);
  }
  if (value < baseline - 8) {
    final t = ((value - (baseline - 40)) / 32.0).clamp(0.0, 1.0);
    return Color.lerp(const Color(0xFF0088FF), const Color(0xFF2E9E2E), t) ??
        const Color(0xFF2E9E2E);
  }
  if (value <= baseline + 8) {
    return const Color(0xFF2E9E2E);
  }
  if (value < baseline + 28) {
    final t = ((value - (baseline + 8)) / 20.0).clamp(0.0, 1.0);
    return Color.lerp(const Color(0xFFD9C51C), const Color(0xFFFF7A00), t) ??
        const Color(0xFFD9C51C);
  }
  final t = ((value - (baseline + 28)) / 35.0).clamp(0.0, 1.0);
  return Color.lerp(const Color(0xFFFF2A00), const Color(0xFF990000), t) ??
      const Color(0xFFFF2A00);
}

// ============================================================================
// 3. GRID SCAN DATA (EMPTY CELLS ON START)
// ============================================================================

class GridScanData {
  final int rows;
  final int cols;
  final double stepMeters;
  final List<List<double?>> cells;
  final List<double> history = [];
  int cursor = 0;

  GridScanData({
    this.rows = 12,
    this.cols = 6,
    this.stepMeters = 0.3,
  }) : cells = List.generate(rows, (_) => List<double?>.filled(cols, null));

  void reset() {
    cursor = 0;
    history.clear();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        cells[r][c] = null;
      }
    }
  }

  void pushValue(double v) {
    history.add(v);
    if (history.length > 200) history.removeAt(0);
    final total = rows * cols;
    final idx = cursor % total;
    cells[idx ~/ cols][idx % cols] = v;
    cursor++;
  }

  Future<File> exportCsv() async {
    final sb = StringBuffer();
    for (final row in cells) {
      sb.writeln(row.map((e) => e == null ? '' : e.toStringAsFixed(1)).join(','));
    }
    final file = File(
      '${Directory.systemTemp.path}/pi_scanner_4d_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    return file.writeAsString(sb.toString());
  }
}

// ============================================================================
// 4. COLORED BRAND WIDGET & SPLASH SCREEN (A -> GREEN STAR ★)
// ============================================================================

Widget buildColoredBrandTitle({double fontSize = 16}) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Text.rich(
      TextSpan(
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: fontSize,
          letterSpacing: 1.0,
        ),
        children: [
          const TextSpan(
            text: 'PI SCAN 4D ',
            style: TextStyle(color: Color(0xFFFFC107)),
          ),
          const TextSpan(
            text: 'M',
            style: TextStyle(color: Color(0xFFFF2A00)),
          ),
          TextSpan(
            text: '★',
            style: TextStyle(
              color: const Color(0xFF2E9E2E),
              fontSize: fontSize + 2,
            ),
          ),
          const TextSpan(
            text: 'R',
            style: TextStyle(color: Color(0xFFFF2A00)),
          ),
          const TextSpan(
            text: 'O',
            style: TextStyle(color: Color(0xFFFF2A00)),
          ),
          const TextSpan(
            text: 'C',
            style: TextStyle(color: Color(0xFFFF2A00)),
          ),
        ],
      ),
      textAlign: TextAlign.center,
    ),
  );
}

class BrandSplashScreen extends StatefulWidget {
  final Widget nextScreen;
  const BrandSplashScreen({super.key, required this.nextScreen});

  @override
  State<BrandSplashScreen> createState() => _BrandSplashScreenState();
}

class _BrandSplashScreenState extends State<BrandSplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => widget.nextScreen),
      );
    });
  }

  Widget _box(Color color) => Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F14),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 148,
              height: 148,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: const Color(0xFFF3D57B), width: 2.2),
              ),
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _box(const Color(0xFF0066FF)),
                  _box(const Color(0xFF2E9E2E)),
                  _box(const Color(0xFFFF2A00)),
                  _box(const Color(0xFFFFD000)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            buildColoredBrandTitle(fontSize: 18),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 5. APP ENTRY (SPLASH -> AUTO LANGUAGE CAROUSEL ON FIRST RUN)
// ============================================================================

class PiScannerApp extends StatefulWidget {
  const PiScannerApp({super.key});

  @override
  State<PiScannerApp> createState() => _PiScannerAppState();
}

class _PiScannerAppState extends State<PiScannerApp> {
  bool _loading = true;
  bool _firstRun = true;
  AppLang _lang = AppLang.ar;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final lang = await LangStore.loadLang();
    final seen = await LangStore.hasSelectedBefore();
    if (!mounted) return;
    setState(() {
      _lang = lang;
      _firstRun = !seen;
      _loading = false;
    });
  }

  Future<void> _setLang(AppLang lang, {bool markDone = true}) async {
    await LangStore.saveLang(lang);
    if (markDone) await LangStore.markSelected();
    if (!mounted) return;
    setState(() {
      _lang = lang;
      _firstRun = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final info = kLangs.firstWhere(
      (e) => e.lang == _lang,
      orElse: () => kLangs.first,
    );

    final targetScreen = _firstRun
        ? LanguageCarouselScreen(
            currentLang: _lang,
            onConfirm: (chosen) => _setLang(chosen, markDone: true),
          )
        : ScannerHomeScreen(
            lang: _lang,
            onChangeLang: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Directionality(
                    textDirection:
                        info.rtl ? TextDirection.rtl : TextDirection.ltr,
                    child: LanguageCarouselScreen(
                      currentLang: _lang,
                      onConfirm: (chosen) async {
                        await _setLang(chosen, markDone: true);
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ),
                ),
              );
            },
          );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0F14),
      ),
      home: Directionality(
        textDirection: info.rtl ? TextDirection.rtl : TextDirection.ltr,
        child: _loading
            ? const Scaffold(backgroundColor: Colors.black)
            : BrandSplashScreen(nextScreen: targetScreen),
      ),
    );
  }
}

// ============================================================================
// 6. GOLDEN LANGUAGE CAROUSEL
// ============================================================================

class LanguageCarouselScreen extends StatefulWidget {
  final AppLang currentLang;
  final ValueChanged<AppLang> onConfirm;

  const LanguageCarouselScreen({
    super.key,
    required this.currentLang,
    required this.onConfirm,
  });

  @override
  State<LanguageCarouselScreen> createState() => _LanguageCarouselScreenState();
}

class _LanguageCarouselScreenState extends State<LanguageCarouselScreen> {
  late final PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = kLangs.indexWhere((e) => e.lang == widget.currentLang);
    if (_index < 0) _index = 0;
    _controller = PageController(viewportFraction: 0.42, initialPage: _index);
  }

  void _step(int delta) {
    final next = (_index + delta + kLangs.length) % kLangs.length;
    _controller.animateToPage(
      next,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _goldCard(AppLangItem item, {required bool active, bool flip = false}) {
    final card = Container(
      width: 152,
      height: 176,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB8923A), Color(0xFF6E5319), Color(0xFF9C7A2C)],
        ),
        border: Border.all(
          color: active ? const Color(0xFFF3D57B) : const Color(0xFF5A4414),
          width: active ? 2.2 : 1,
        ),
        boxShadow: active
            ? [
                const BoxShadow(
                  color: Color(0x66D4AF37),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 82,
            height: 82,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.24),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(item.flag, style: const TextStyle(fontSize: 44)),
          ),
          const SizedBox(height: 12),
          Text(
            item.title,
            style: const TextStyle(
              color: Color(0xFFF8E7B0),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );

    if (!flip) return card;
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..scale(1.0, -1.0),
      child: Opacity(opacity: 0.25, child: card),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = kLangs[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 360,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: kLangs.length,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) {
                      final active = i == _index;
                      final item = kLangs[i];
                      return AnimatedScale(
                        scale: active ? 1.0 : 0.78,
                        duration: const Duration(milliseconds: 200),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _goldCard(item, active: active),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 132,
                              child: ClipRect(
                                child: Align(
                                  alignment: Alignment.topCenter,
                                  child: _goldCard(
                                    item,
                                    active: active,
                                    flip: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  Positioned(
                    left: 6,
                    child: IconButton(
                      icon: const Text(
                        '«',
                        style: TextStyle(color: Colors.white, fontSize: 34),
                      ),
                      onPressed: () => _step(-1),
                    ),
                  ),
                  Positioned(
                    right: 6,
                    child: IconButton(
                      icon: const Text(
                        '»',
                        style: TextStyle(color: Colors.white, fontSize: 34),
                      ),
                      onPressed: () => _step(1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB8923A),
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              ),
              onPressed: () => widget.onConfirm(selected.lang),
              child: Text(
                selected.lang == AppLang.ar ? 'تأكيد اللغة' : 'CONFIRM LANGUAGE',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 7. BLUETOOTH CLASSIC SCREEN (HC-05 / SPP)
// ============================================================================

class BluetoothClassicScreen extends StatefulWidget {
  final BluetoothConnection? currentConnection;
  final String? connectedAddress;
  final ValueChanged<BluetoothConnection?> onConnectionChanged;
  final ValueChanged<String> onLineReceived;

  const BluetoothClassicScreen({
    super.key,
    required this.currentConnection,
    required this.connectedAddress,
    required this.onConnectionChanged,
    required this.onLineReceived,
  });

  @override
  State<BluetoothClassicScreen> createState() => _BluetoothClassicScreenState();
}

class _BluetoothClassicScreenState extends State<BluetoothClassicScreen> {
  List<BluetoothDevice> _devices = [];
  bool _loading = false;
  String? _connectingAddress;
  String _buffer = '';
  StreamSubscription<Uint8List>? _inputSub;

  @override
  void initState() {
    super.initState();
    _loadBondedDevices();
  }

  @override
  void dispose() {
    _inputSub?.cancel();
    super.dispose();
  }

  Future<void> _loadBondedDevices() async {
    setState(() => _loading = true);
    try {
      await [
        Permission.bluetoothConnect,
        Permission.bluetoothScan,
        Permission.locationWhenInUse,
      ].request();

      final list = await FlutterBluetoothSerial.instance.getBondedDevices();
      if (!mounted) return;
      setState(() => _devices = list);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _connect(BluetoothDevice device) async {
    setState(() => _connectingAddress = device.address);
    try {
      await widget.currentConnection?.close();
      final conn = await BluetoothConnection.toAddress(device.address);
      widget.onConnectionChanged(conn);

      _inputSub?.cancel();
      _buffer = '';
      _inputSub = conn.input?.listen(
        (Uint8List data) {
          _buffer += utf8.decode(data, allowMalformed: true);
          final lines = _buffer.split(RegExp(r'\r?\n'));
          _buffer = lines.removeLast();
          for (final line in lines) {
            final trimmed = line.trim();
            if (trimmed.isNotEmpty) {
              widget.onLineReceived(trimmed);
            }
          }
        },
        onDone: () => widget.onConnectionChanged(null),
      );
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل الاتصال: $e')),
      );
    } finally {
      if (mounted) setState(() => _connectingAddress = null);
    }
  }

  Future<void> _disconnect() async {
    await _inputSub?.cancel();
    await widget.currentConnection?.close();
    widget.onConnectionChanged(null);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0F14),
        title: const Text('Bluetooth (HC-05 / SPP)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBondedDevices,
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(14),
            child: Text(
              'Pair HC-05 in Android Bluetooth settings first (1234 or 0000), then select it.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _devices.length,
                    itemBuilder: (context, i) {
                      final d = _devices[i];
                      final isConnected = widget.connectedAddress == d.address;
                      final isBusy = _connectingAddress == d.address;
                      return ListTile(
                        title: Text(d.name ?? 'Unknown'),
                        subtitle: Text(d.address),
                        trailing: isBusy
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Icon(
                                isConnected ? Icons.link : Icons.link_off,
                                color: isConnected
                                    ? Colors.greenAccent
                                    : Colors.white70,
                              ),
                        onTap: () => _connect(d),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: widget.currentConnection == null ? null : _disconnect,
                child: const Text('Disconnect'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. HOME SCREEN (NO MANUAL SCAN BUTTONS — DEVICE DRIVEN)
// ============================================================================

class ScannerHomeScreen extends StatefulWidget {
  final AppLang lang;
  final VoidCallback onChangeLang;

  const ScannerHomeScreen({
    super.key,
    required this.lang,
    required this.onChangeLang,
  });

  @override
  State<ScannerHomeScreen> createState() => _ScannerHomeScreenState();
}

class _ScannerHomeScreenState extends State<ScannerHomeScreen> {
  TelemetryState _telemetry = const TelemetryState();
  final GridScanData _grid = GridScanData(rows: 12, cols: 6, stepMeters: 0.3);
  BluetoothConnection? _btConn;
  String? _btAddress;

  @override
  void dispose() {
    _btConn?.dispose();
    super.dispose();
  }

  String _modeText(AppStrings s) {
    switch (_telemetry.mode) {
      case DeviceMode.calibrating:
        return s.tr('calibrating');
      case DeviceMode.autoScan:
        return s.tr('auto_scan');
      case DeviceMode.singleScan:
        return s.tr('single_scan');
      case DeviceMode.idle:
        return s.tr('idle');
    }
  }

  void _ingestLine(String raw) {
    final next = TelemetryParser.parseLine(raw, _telemetry);
    setState(() {
      _telemetry = next;
      if (next.mode != DeviceMode.calibrating && next.s1 != null) {
        final metric = next.diff != null
            ? (next.baseline + next.diff!)
            : next.s1!;
        _grid.pushValue(metric);
      }
    });
    if (next.mode == DeviceMode.calibrating) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() {
          _telemetry = _telemetry.copyWith(mode: DeviceMode.idle);
        });
      });
    }
  }

  Widget _tile(
    String label,
    IconData icon,
    Color accent,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: accent.withValues(alpha: 0.14),
          border: Border.all(color: accent.withValues(alpha: 0.55)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: accent),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(widget.lang);
    final isConnected = _btConn != null && (_btConn?.isConnected ?? false);
    final tiles = [
      (s.tr('live_scan'), Icons.sensors, Colors.cyanAccent, 3),
      (s.tr('scan_3d'), Icons.view_in_ar, Colors.tealAccent, 0),
      (s.tr('analysis'), Icons.auto_graph, Colors.lightBlueAccent, 1),
      (s.tr('saved_files'), Icons.folder, Colors.amber, 2),
      (s.tr('bluetooth'), Icons.bluetooth, Colors.indigoAccent, -1),
      (s.tr('settings'), Icons.settings, Colors.blue, -2),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF121A22),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isConnected
                            ? const Color(0xFF1E5B3A)
                            : const Color(0xFF4B1D24),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isConnected
                            ? s.tr('connected')
                            : s.tr('disconnected'),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _modeText(s),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E5B3A),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        s.tr('free_edition'),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  itemCount: tiles.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.05,
                  ),
                  itemBuilder: (context, i) {
                    final (label, icon, color, modeIdx) = tiles[i];
                    return _tile(label, icon, color, () {
                      if (modeIdx == -2) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SettingsScreen(
                              strings: s,
                              baseline: _telemetry.baseline,
                              onOpenLangCarousel: widget.onChangeLang,
                              onResetGrid: () {
                                setState(() => _grid.reset());
                              },
                            ),
                          ),
                        );
                      } else if (modeIdx == -1) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BluetoothClassicScreen(
                              currentConnection: _btConn,
                              connectedAddress: _btAddress,
                              onConnectionChanged: (conn) {
                                setState(() {
                                  _btConn = conn;
                                  _btAddress =
                                      conn == null ? null : _btAddress;
                                });
                              },
                              onLineReceived: _ingestLine,
                            ),
                          ),
                        );
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ScanViewerScreen(
                              strings: s,
                              grid: _grid,
                              baseline: _telemetry.baseline,
                              initialTab: modeIdx,
                              onSimulatePacket: _ingestLine,
                            ),
                          ),
                        );
                      }
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.amber),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ScanViewerScreen(
                          strings: s,
                          grid: _grid,
                          baseline: _telemetry.baseline,
                          initialTab: 2,
                          onSimulatePacket: _ingestLine,
                        ),
                      ),
                    );
                  },
                  child: buildColoredBrandTitle(fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 9. SETTINGS SCREEN
// ============================================================================

class SettingsScreen extends StatelessWidget {
  final AppStrings strings;
  final double baseline;
  final VoidCallback onOpenLangCarousel;
  final VoidCallback onResetGrid;

  const SettingsScreen({
    super.key,
    required this.strings,
    required this.baseline,
    required this.onOpenLangCarousel,
    required this.onResetGrid,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(strings.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Protocol: Bluetooth Classic (SPP / HC-05)',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            'Format: S1,S2,DIFF | CAL | AUTO_ON | AUTO_OFF (Baseline: ${baseline.toStringAsFixed(1)})',
            style: const TextStyle(color: Colors.white70),
          ),
          const Divider(height: 28),
          ListTile(
            leading: const Icon(Icons.language, color: Colors.amber),
            title: Text(strings.tr('language')),
            onTap: () {
              Navigator.pop(context);
              onOpenLangCarousel();
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.lightBlueAccent),
            title: Text(strings.tr('reset_grid')),
            onTap: () {
              onResetGrid();
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 10. 5-MODE SCAN VIEWER (ROTATABLE 3D, TILTED GRID, 2D CELLS, GRAPH, SAVE)
// ============================================================================

class ScanViewerScreen extends StatefulWidget {
  final AppStrings strings;
  final GridScanData grid;
  final double baseline;
  final int initialTab;
  final ValueChanged<String> onSimulatePacket;

  const ScanViewerScreen({
    super.key,
    required this.strings,
    required this.grid,
    required this.baseline,
    required this.initialTab,
    required this.onSimulatePacket,
  });

  @override
  State<ScanViewerScreen> createState() => _ScanViewerScreenState();
}

class _ScanViewerScreenState extends State<ScanViewerScreen> {
  late int _tab;
  double _rotX = 0.85;
  double _rotZ = 0.25;
  final double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  Future<void> _saveCsv() async {
    await widget.grid.exportCsv();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(widget.strings.tr('saved_msg'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: Icon(
              Icons.view_in_ar,
              color: _tab == 0 ? Colors.amber : Colors.white70,
            ),
            onPressed: () => setState(() => _tab = 0),
          ),
          IconButton(
            icon: Icon(
              Icons.grid_on,
              color: _tab == 1 ? Colors.amber : Colors.white70,
            ),
            onPressed: () => setState(() => _tab = 1),
          ),
          IconButton(
            icon: Icon(
              Icons.table_chart,
              color: _tab == 2 ? Colors.amber : Colors.white70,
            ),
            onPressed: () => setState(() => _tab = 2),
          ),
          IconButton(
            icon: Icon(
              Icons.show_chart,
              color: _tab == 3 ? Colors.amber : Colors.white70,
            ),
            onPressed: () => setState(() => _tab = 3),
          ),
          IconButton(
            icon: const Icon(Icons.save, color: Colors.lightBlueAccent),
            onPressed: _saveCsv,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case 0:
        return GestureDetector(
          onPanUpdate: (d) => setState(() {
            _rotZ += d.delta.dx * 0.01;
            _rotX = (_rotX - d.delta.dy * 0.01).clamp(0.2, 1.35);
          }),
          onDoubleTap: () => setState(() {
            _rotX = 0.85;
            _rotZ = 0.25;
          }),
          child: Center(
            child: Transform.scale(
              scale: _scale,
              child: CustomPaint(
                size: const Size(340, 520),
                painter: _Heatmap3DPainter(
                  grid: widget.grid,
                  baseline: widget.baseline,
                  rotX: _rotX,
                  rotZ: _rotZ,
                ),
              ),
            ),
          ),
        );
      case 1:
        return Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(-0.42)
              ..rotateZ(-0.18),
            child: _CellsGrid(grid: widget.grid, baseline: widget.baseline),
          ),
        );
      case 3:
        return Padding(
          padding: const EdgeInsets.all(16),
          child: CustomPaint(
            size: const Size(double.infinity, double.infinity),
            painter: _HistoryGraphPainter(
              history: widget.grid.history,
              baseline: widget.baseline,
            ),
          ),
        );
      case 2:
      default:
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: _CellsGrid(grid: widget.grid, baseline: widget.baseline),
          ),
        );
    }
  }
}

class _CellsGrid extends StatelessWidget {
  final GridScanData grid;
  final double baseline;

  const _CellsGrid({required this.grid, required this.baseline});

  @override
  Widget build(BuildContext context) {
    final activeIdx = grid.cursor % (grid.rows * grid.cols);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(grid.rows, (r) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(grid.cols, (c) {
            final idx = r * grid.cols + c;
            final v = grid.cells[r][c];
            final isWaiting = idx == activeIdx;
            final bg = v == null
                ? Colors.black
                : scannerPaletteColor(v, baseline: baseline);

            return Container(
              width: 52,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                border: Border.all(
                  color: isWaiting ? Colors.amber : Colors.white24,
                  width: isWaiting ? 1.4 : 0.6,
                ),
              ),
              child: Text(
                v == null ? '' : v.toStringAsFixed(0),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}

class _Heatmap3DPainter extends CustomPainter {
  final GridScanData grid;
  final double baseline;
  final double rotX;
  final double rotZ;

  _Heatmap3DPainter({
    required this.grid,
    required this.baseline,
    required this.rotX,
    required this.rotZ,
  });

  Offset _project(double x, double y, double z, Offset origin) {
    final cosZ = math.cos(rotZ);
    final sinZ = math.sin(rotZ);
    final xr = x * cosZ - y * sinZ;
    final yr = x * sinZ + y * cosZ;
    final px = origin.dx + xr * 38;
    final py = origin.dy + yr * 38 * math.sin(rotX) - z * 0.45;
    return Offset(px, py);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width * 0.5, size.height * 0.22);
    final wirePaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (var r = 0; r < grid.rows; r++) {
      for (var c = 0; c < grid.cols; c++) {
        final v = grid.cells[r][c];
        final elevation = v == null ? 0.0 : (v - baseline).clamp(-60.0, 70.0);
        final p0 = _project(c.toDouble(), r.toDouble(), elevation, origin);
        final p1 = _project(c + 1.0, r.toDouble(), elevation, origin);
        final p2 = _project(c + 1.0, r + 1.0, elevation, origin);
        final p3 = _project(c.toDouble(), r + 1.0, elevation, origin);

        final path = Path()
          ..moveTo(p0.dx, p0.dy)
          ..lineTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p3.dx, p3.dy)
          ..close();

        if (v != null) {
          final paint = Paint()
            ..color = scannerPaletteColor(v, baseline: baseline)
            ..style = PaintingStyle.fill;
          canvas.drawPath(path, paint);
        }
        canvas.drawPath(path, wirePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Heatmap3DPainter oldDelegate) => true;
}

class _HistoryGraphPainter extends CustomPainter {
  final List<double> history;
  final double baseline;

  _HistoryGraphPainter({required this.history, required this.baseline});

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = Colors.greenAccent.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    final midY = size.height * 0.5;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), basePaint);

    if (history.length < 2) return;
    final linePaint = Paint()
      ..color = Colors.amber
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (var i = 0; i < history.length; i++) {
      final x = (i / (history.length - 1)) * size.width;
      final y = (midY - (history[i] - baseline) * 2.0)
          .clamp(8.0, size.height - 8.0);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _HistoryGraphPainter oldDelegate) => true;
}
