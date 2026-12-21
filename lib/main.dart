import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const PiScanner4DApp());
}

enum ScanPulseMode { onePulse, autoPulse }

enum AppLanguage { ar, en, fr, es, it, de, tr, pt }

class LanguageMeta {
  final AppLanguage lang;
  final String code;
  final String label;
  final List<Color> flagBands;
  final bool isRtl;

  const LanguageMeta({
    required this.lang,
    required this.code,
    required this.label,
    required this.flagBands,
    this.isRtl = false,
  });
}

const List<LanguageMeta> kSupportedLanguages = [
  LanguageMeta(lang: AppLanguage.ar, code: 'AR', label: 'ARABIC', flagBands: [Color(0xFF007A3D), Color(0xFFFFFFFF), Color(0xFFCE1126)], isRtl: true),
  LanguageMeta(lang: AppLanguage.en, code: 'EN', label: 'ENGLISH', flagBands: [Color(0xFF1E3A8A), Color(0xFFFFFFFF), Color(0xFFDC2626)]),
  LanguageMeta(lang: AppLanguage.fr, code: 'FR', label: 'FRENCH', flagBands: [Color(0xFF0055A4), Color(0xFFFFFFFF), Color(0xFFEF4135)]),
  LanguageMeta(lang: AppLanguage.es, code: 'ES', label: 'SPANISH', flagBands: [Color(0xFFAA151B), Color(0xFFF1BF00), Color(0xFFAA151B)]),
  LanguageMeta(lang: AppLanguage.it, code: 'IT', label: 'ITALY', flagBands: [Color(0xFF009246), Color(0xFFFFFFFF), Color(0xFFCE2B37)]),
  LanguageMeta(lang: AppLanguage.de, code: 'DE', label: 'GERMAN', flagBands: [Color(0xFF111827), Color(0xFFDC2626), Color(0xFFFACC15)]),
  LanguageMeta(lang: AppLanguage.tr, code: 'TR', label: 'TURKISH', flagBands: [Color(0xFFE30A17), Color(0xFFFFFFFF), Color(0xFFE30A17)]),
  LanguageMeta(lang: AppLanguage.pt, code: 'PT', label: 'PORTUGUESE', flagBands: [Color(0xFF006600), Color(0xFFFF0000), Color(0xFFFFCC00)]),
];

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  LanguageMeta get meta => kSupportedLanguages.firstWhere((e) => e.lang == lang, orElse: () => kSupportedLanguages.first);
  bool get isRtl => meta.isRtl;

  String t(String ar, String en, String fr, String es, String it, String de, String tr, String pt) {
    switch (lang) {
      case AppLanguage.ar:
        return ar;
      case AppLanguage.fr:
        return fr;
      case AppLanguage.es:
        return es;
      case AppLanguage.it:
        return it;
      case AppLanguage.de:
        return de;
      case AppLanguage.tr:
        return tr;
      case AppLanguage.pt:
        return pt;
      case AppLanguage.en:
        return en;
    }
  }

  String get freeEdition => t('النسخة المجانية', 'Free Edition', 'Édition Gratuite', 'Edición Gratis', 'Edizione Gratuita', 'Kostenlos', 'Ücretsiz Sürüm', 'Edição Gratuita');
  String get disconnected => t('غير متصل', 'Disconnected', 'Déconnecté', 'Desconectado', 'Disconnesso', 'Getrennt', 'Bağlı Değil', 'Desconectado');
  String get connected => t('متصل', 'Connected', 'Connecté', 'Conectado', 'Connesso', 'Verbunden', 'Bağlandı', 'Conectado');
  String get scan3d => t('المسح ثلاثي الأبعاد', '3D Scan', 'Scan 3D', 'Escaneo 3D', 'Scansione 3D', '3D-Scan', '3D Tarama', 'Scan 3D');
  String get liveScan => t('المسح المباشر', 'Live Scan', 'Scan Direct', 'Escaneo en Vivo', 'Scan Dal Vivo', 'Live-Scan', 'Canlı Tarama', 'Scan ao Vivo');
  String get savedFiles => t('الملفات المحفوظة', 'Saved Files', 'Fichiers', 'Archivos', 'File Salvati', 'Dateien', 'Dosyalar', 'Arquivos');
  String get analysisFilter => t('التحليل والفلترة', 'Analysis & Filter', 'Analyse & Filtre', 'Análisis y Filtro', 'Analisi e Filtro', 'Analyse & Filter', 'Analiz ve Filtre', 'Análise e Filtro');
  String get settings => t('الإعدادات', 'Settings', 'Paramètres', 'Ajustes', 'Impostazioni', 'Einstellungen', 'Ayarlar', 'Configurações');
  String get bluetooth => t('البلوتوث', 'Bluetooth', 'Bluetooth', 'Bluetooth', 'Bluetooth', 'Bluetooth', 'Bluetooth', 'Bluetooth');
  String get goldenSensitivity => 'GOLDEN SENSITIVITY';
  String get heatmap => t('خريطة الشبكة', 'Heatmap', 'Carte Thermique', 'Mapa Térmico', 'Mappa Termica', 'Heatmap', 'Isı Haritası', 'Mapa Térmico');
  String get surface3d => t('سطح 3D ناعم', 'Smooth 3D', '3D Lissé', '3D Suave', '3D Fluido', 'Glattes 3D', 'Yumuşak 3D', '3D Suave');
  String get horizontalCols => t('أفقي (1-10)', 'Horizontal (1-10)', 'Horizontal (1-10)', 'Horizontal (1-10)', 'Orizzontale (1-10)', 'Horizontal (1-10)', 'Yatay (1-10)', 'Horizontal (1-10)');
  String get verticalRows => t('عمودي (1-20)', 'Vertical (1-20)', 'Vertical (1-20)', 'Vertical (1-20)', 'Verticale (1-20)', 'Vertikal (1-20)', 'Dikey (1-20)', 'Vertical (1-20)');
  String get spacingMeters => t('التباعد (متر)', 'Spacing (m)', 'Espacement (m)', 'Espaciado (m)', 'Spaziatura (m)', 'Abstand (m)', 'Aralık (m)', 'Espaçamento (m)');
  String get zigzag => t('مسار متعرج (Zigzag)', 'Zigzag Path', 'Parcours Zigzag', 'Ruta Zigzag', 'Percorso Zigzag', 'Zickzack-Pfad', 'Zikzak Yolu', 'Rota Zigzag');
  String get cellValues => t('إظهار أرقام الخلايا', 'Cell Values', 'Valeurs', 'Valores', 'Valori Celle', 'Zellwerte', 'Hücre Değerleri', 'Valores');
  String get colorBar => t('مقياس الألوان', 'Color Bar', 'Barre Couleurs', 'Barra Color', 'Barra Colori', 'Farbskala', 'Renk Çubuğu', 'Barra de Cores');
  String get smooth3dToggle => t('تنعيم السطح 3D', 'Smooth 3D', 'Lissage 3D', 'Suavizado 3D', 'Liscia 3D', '3D-Glättung', '3D Yumuşatma', 'Suavizar 3D');
  String get languageLabel => t('اللغة (8 لغات)', 'Language (8)', 'Langue (8)', 'Idioma (8)', 'Lingua (8)', 'Sprache (8)', 'Dil (8)', 'Idioma (8)');
  String get recordPoint => t('تسجيل نقطة (+1)', 'Record (+1)', 'Enregistrer (+1)', 'Registrar (+1)', 'Registra (+1)', 'Punkt (+1)', 'Ekle (+1)', 'Registrar (+1)');
  String get undo => t('تراجع', 'Undo', 'Annuler', 'Deshacer', 'Annulla', 'Rückgängig', 'Geri Al', 'Desfazer');
  String get savedMsg => t('تم حفظ الجلسة', 'Saved', 'Enregistré', 'Guardado', 'Salvato', 'Gespeichert', 'Kaydedildi', 'Salvo');
  String get emptyFiles => t('لا توجد ملفات محفوظة بعد', 'No saved scans yet', 'Aucun scan enregistré', 'Sin escaneos guardados', 'Nessuna scansione salvata', 'Keine gespeicherten Scans', 'Henüz kayıt yok', 'Nenhum scan salvo');
  String get testSample => t('عينة اختبار (+12.5)', 'Test Sample (+12.5)', 'Test (+12.5)', 'Prueba (+12.5)', 'Test (+12.5)', 'Test (+12.5)', 'Test (+12.5)', 'Teste (+12.5)');
}

class SavedScanSession {
  final String title;
  final DateTime createdAt;
  final int rows;
  final int cols;
  final List<List<double?>> matrix;

  SavedScanSession({
    required this.title,
    required this.createdAt,
    required this.rows,
    required this.cols,
    required this.matrix,
  });
}

class GridScanController extends ChangeNotifier {
  static const int minRows = 1;
  static const int maxRows = 20;
  static const int minCols = 1;
  static const int maxCols = 10;

  int rows = 20;
  int cols = 5;
  double spacingMeters = 0.30;
  double sensitivityScale = 1.0;
  bool zigzag = true;
  bool showCellValues = true;
  bool showColorBar = true;
  bool smooth3D = true;
  bool btConnected = false;
  String btDeviceName = 'HC-05';
  ScanPulseMode pulseMode = ScanPulseMode.onePulse;
  Duration autoInterval = const Duration(milliseconds: 700);
  AppLanguage language = AppLanguage.ar;

  double latestRaw = 0.0;
  double baseline = 0.0;
  bool recording = false;
  int currentIndex = 0;

  late List<List<double?>> matrix;
  final List<SavedScanSession> savedSessions = [];
  Timer? _autoTimer;

  GridScanController() {
    resetMatrix();
  }

  int get languageIndex => kSupportedLanguages.indexWhere((e) => e.lang == language).clamp(0, kSupportedLanguages.length - 1);

  void setLanguageByIndex(int index) {
    final safe = (index % kSupportedLanguages.length + kSupportedLanguages.length) % kSupportedLanguages.length;
    language = kSupportedLanguages[safe].lang;
    notifyListeners();
  }

  void prevLanguage() => setLanguageByIndex(languageIndex - 1);
  void nextLanguage() => setLanguageByIndex(languageIndex + 1);

  void toggleBtConnection() {
    btConnected = !btConnected;
    notifyListeners();
  }

  void resetMatrix() {
    stopAuto();
    recording = false;
    currentIndex = 0;
    matrix = List.generate(rows, (_) => List<double?>.filled(cols, null));
    notifyListeners();
  }

  void updateDimensions({required int newRows, required int newCols}) {
    final r = newRows.clamp(minRows, maxRows);
    final c = newCols.clamp(minCols, maxCols);
    if (r == rows && c == cols) return;
    rows = r;
    cols = c;
    resetMatrix();
  }

  void calibrateBaseline() {
    baseline = latestRaw;
    notifyListeners();
  }

  void onIncomingReading(double value) {
    latestRaw = value;
    notifyListeners();
  }

  void recordOnePoint() {
    final total = rows * cols;
    if (currentIndex >= total) return;
    final coord = indexToCoord(currentIndex);
    matrix[coord.$1][coord.$2] = (latestRaw - baseline) * sensitivityScale;
    currentIndex++;
    if (currentIndex >= total) {
      stopAuto();
      recording = false;
    }
    notifyListeners();
  }

  void undoPoint() {
    if (currentIndex <= 0) return;
    currentIndex--;
    final coord = indexToCoord(currentIndex);
    matrix[coord.$1][coord.$2] = null;
    notifyListeners();
  }

  void toggleRecording() {
    if (recording) {
      stopAuto();
      recording = false;
    } else {
      recording = true;
      if (pulseMode == ScanPulseMode.autoPulse) startAuto();
    }
    notifyListeners();
  }

  void startAuto() {
    _autoTimer?.cancel();
    _autoTimer = Timer.periodic(autoInterval, (_) {
      if (!recording) return;
      recordOnePoint();
    });
  }

  void stopAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
  }

  void saveCurrentSession() {
    savedSessions.insert(
      0,
      SavedScanSession(
        title: 'Scan #${savedSessions.length + 1} (${cols}x$rows)',
        createdAt: DateTime.now(),
        rows: rows,
        cols: cols,
        matrix: matrix.map((r) => List<double?>.from(r)).toList(),
      ),
    );
    notifyListeners();
  }

  void loadSession(SavedScanSession session) {
    rows = session.rows.clamp(minRows, maxRows);
    cols = session.cols.clamp(minCols, maxCols);
    matrix = session.matrix.map((r) => List<double?>.from(r)).toList();
    currentIndex = rows * cols;
    notifyListeners();
  }

  (int, int) indexToCoord(int idx) {
    final r = idx ~/ cols;
    final k = idx % cols;
    final c = (zigzag && r.isOdd) ? (cols - 1 - k) : k;
    return (r, c);
  }

  double maxAbsValue() {
    double maxVal = 1e-6;
    for (final row in matrix) {
      for (final v in row) {
        if (v != null) maxVal = math.max(maxVal, v.abs());
      }
    }
    return maxVal;
  }

  List<List<double?>> smoothedMatrix() {
    if (!smooth3D) return matrix;
    final out = List.generate(rows, (r) => List<double?>.filled(cols, null));
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final center = matrix[r][c];
        if (center == null) continue;
        double sum = center * 2.0;
        double weight = 2.0;
        const dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)];
        for (final d in dirs) {
          final nr = r + d.$1;
          final nc = c + d.$2;
          if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
            final nv = matrix[nr][nc];
            if (nv != null) {
              sum += nv;
              weight += 1.0;
            }
          }
        }
        out[r][c] = sum / weight;
      }
    }
    return out;
  }

  @override
  void dispose() {
    stopAuto();
    super.dispose();
  }
}

Color heatColorForValue(double v, double maxAbs) {
  final norm = ((v / maxAbs + 1.0) / 2.0).clamp(0.0, 1.0);
  final hue = (1.0 - norm) * 240.0;
  return HSVColor.fromAHSV(1.0, hue, 1.0, 1.0).toColor();
}

class PiScanner4DApp extends StatefulWidget {
  const PiScanner4DApp({super.key});

  @override
  State<PiScanner4DApp> createState() => _PiScanner4DAppState();
}

class _PiScanner4DAppState extends State<PiScanner4DApp> {
  final GridScanController ctrl = GridScanController();

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final s = AppStrings(ctrl.language);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'pi-scanner-4d',
          theme: ThemeData.dark(),
          builder: (context, child) => Directionality(
            textDirection: s.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: child ?? const SizedBox.shrink(),
          ),
          home: HomeHubScreen(ctrl: ctrl, strings: s),
        );
      },
    );
  }
}

class HomeHubScreen extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const HomeHubScreen({super.key, required this.ctrl, required this.strings});

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1922), Color(0xFF071118), Color(0xFF050B10)],
              ),
            ),
            child: SafeArea(
              minimum: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                child: Column(
                  children: [
                    _TopStatusBar(ctrl: ctrl, strings: s, onOpenBt: () => _open(context, BtScreen(ctrl: ctrl, strings: s))),
                    const SizedBox(height: 14),
                    Expanded(
                      child: GridView.count(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.96,
                        children: [
                          _GlowTile(title: s.scan3d, badge: 'GS', accent: const Color(0xFF28B6C6), tint: const Color(0xFF193C49), icon: Icons.view_in_ar, onTap: () => _open(context, ScanScreen(ctrl: ctrl, strings: s, initialTab: 1))),
                          _GlowTile(title: s.liveScan, badge: 'GS', accent: const Color(0xFF39C5D6), tint: const Color(0xFF1A3A47), icon: Icons.sensors, onTap: () => _open(context, ScanScreen(ctrl: ctrl, strings: s, initialTab: 0))),
                          _GlowTile(title: s.savedFiles, badge: 'GS', accent: const Color(0xFFD6B24C), tint: const Color(0xFF47422D), icon: Icons.folder_open, onTap: () => _open(context, FilesScreen(ctrl: ctrl, strings: s))),
                          _GlowTile(title: s.analysisFilter, badge: 'GS', accent: const Color(0xFF2FA8C8), tint: const Color(0xFF1B3A48), icon: Icons.auto_graph, onTap: () => _open(context, AnalysisScreen(ctrl: ctrl, strings: s))),
                          _GlowTile(title: s.settings, badge: 'GS', accent: const Color(0xFF4FC3F7), tint: const Color(0xFF1C3546), icon: Icons.settings, onTap: () => _open(context, SettingsScreen(ctrl: ctrl, strings: s))),
                          _GlowTile(title: s.bluetooth, badge: 'GS', accent: const Color(0xFF42A5F5), tint: const Color(0xFF1D334A), icon: Icons.bluetooth, onTap: () => _open(context, BtScreen(ctrl: ctrl, strings: s))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: const Color(0xFF353D42),
                          border: Border.all(color: const Color(0xFFE5B84B).withOpacity(0.55)),
                          boxShadow: [BoxShadow(color: const Color(0xFFE5B84B).withOpacity(0.22), blurRadius: 16)],
                        ),
                        child: TextButton(
                          onPressed: () => _open(context, SettingsScreen(ctrl: ctrl, strings: s)),
                          child: Text(s.goldenSensitivity, style: const TextStyle(color: Color(0xFFF3C64F), fontWeight: FontWeight.bold, letterSpacing: 1.4, fontSize: 16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TopStatusBar extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  final VoidCallback onOpenBt;
  const _TopStatusBar({required this.ctrl, required this.strings, required this.onOpenBt});

  @override
  Widget build(BuildContext context) {
    final connected = ctrl.btConnected;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: const Color(0xFF132632).withOpacity(0.9), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white12)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(color: const Color(0xFF1D8A6B), borderRadius: BorderRadius.circular(14)),
            child: Text(strings.freeEdition, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onOpenBt,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: const Color(0xFF10344A), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF29B6F6))),
              child: const Icon(Icons.bluetooth_audio, color: Color(0xFF4FC3F7), size: 20),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: onOpenBt,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: connected ? const Color(0xFF153827) : const Color(0xFF3E191D),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: connected ? const Color(0xFF4CAF50) : const Color(0xFFEF5350)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(connected ? Icons.bluetooth_connected : Icons.bluetooth_disabled, color: connected ? const Color(0xFF66BB6A) : const Color(0xFFEF5350), size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        connected ? '${strings.connected}: ${ctrl.btDeviceName}' : strings.disconnected,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: connected ? const Color(0xFF81C784) : const Color(0xFFE57373), fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowTile extends StatelessWidget {
  final String title;
  final String badge;
  final Color accent;
  final Color tint;
  final IconData icon;
  final VoidCallback onTap;

  const _GlowTile({required this.title, required this.badge, required this.accent, required this.tint, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        decoration: BoxDecoration(
          color: tint.withOpacity(0.88),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withOpacity(0.55), width: 1.4),
          boxShadow: [BoxShadow(color: accent.withOpacity(0.18), blurRadius: 14)],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: accent, width: 2.4), color: Colors.black26),
                  child: Icon(icon, size: 42, color: accent),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: const Color(0xFF10202A), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFE5B84B))),
                  child: Text(badge, style: const TextStyle(color: Color(0xFFF3C64F), fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const SettingsScreen({super.key, required this.ctrl, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A1118),
          appBar: AppBar(backgroundColor: const Color(0xFF101B26), title: Text(s.settings)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(s.languageLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFF3C64F))),
              const SizedBox(height: 10),
              _GoldenLanguageCarousel(ctrl: ctrl),
              const Divider(height: 30),
              _dimRow(s.horizontalCols, ctrl.cols, 1, 10, (v) => ctrl.updateDimensions(newRows: ctrl.rows, newCols: v)),
              _dimRow(s.verticalRows, ctrl.rows, 1, 20, (v) => ctrl.updateDimensions(newRows: v, newCols: ctrl.cols)),
              Row(
                children: [
                  Text(s.spacingMeters),
                  Expanded(
                    child: Slider(
                      value: ctrl.spacingMeters,
                      min: 0.10,
                      max: 1.00,
                      divisions: 18,
                      label: ctrl.spacingMeters.toStringAsFixed(2),
                      onChanged: (v) {
                        ctrl.spacingMeters = v;
                        ctrl.notifyListeners();
                      },
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Text('${s.goldenSensitivity}: ${ctrl.sensitivityScale.toStringAsFixed(2)}'),
                  Expanded(
                    child: Slider(
                      value: ctrl.sensitivityScale,
                      min: 0.1,
                      max: 5.0,
                      onChanged: (v) {
                        ctrl.sensitivityScale = v;
                        ctrl.notifyListeners();
                      },
                    ),
                  ),
                ],
              ),
              SwitchListTile(title: Text(s.zigzag), value: ctrl.zigzag, onChanged: (v) { ctrl.zigzag = v; ctrl.resetMatrix(); }),
              SwitchListTile(title: Text(s.cellValues), value: ctrl.showCellValues, onChanged: (v) { ctrl.showCellValues = v; ctrl.notifyListeners(); }),
              SwitchListTile(title: Text(s.colorBar), value: ctrl.showColorBar, onChanged: (v) { ctrl.showColorBar = v; ctrl.notifyListeners(); }),
              SwitchListTile(title: Text(s.smooth3dToggle), value: ctrl.smooth3D, onChanged: (v) { ctrl.smooth3D = v; ctrl.notifyListeners(); }),
            ],
          ),
        );
      },
    );
  }

  Widget _dimRow(String label, int val, int min, int max, ValueChanged<int> onChanged) {
    return Row(
      children: [
        SizedBox(width: 135, child: Text(label)),
        IconButton(onPressed: val > min ? () => onChanged(val - 1) : null, icon: const Icon(Icons.remove_circle_outline)),
        SizedBox(width: 28, child: Text('$val', textAlign: TextAlign.center)),
        IconButton(onPressed: val < max ? () => onChanged(val + 1) : null, icon: const Icon(Icons.add_circle_outline)),
        Expanded(child: Slider(value: val.toDouble(), min: min.toDouble(), max: max.toDouble(), divisions: max - min, onChanged: (v) => onChanged(v.round()))),
      ],
    );
  }
}

class _GoldenLanguageCarousel extends StatelessWidget {
  final GridScanController ctrl;
  const _GoldenLanguageCarousel({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final idx = ctrl.languageIndex;
    final prev = kSupportedLanguages[(idx - 1 + kSupportedLanguages.length) % kSupportedLanguages.length];
    final curr = kSupportedLanguages[idx];
    final next = kSupportedLanguages[(idx + 1) % kSupportedLanguages.length];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF9C7A2C).withOpacity(0.55)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: ctrl.prevLanguage,
              icon: const Icon(Icons.keyboard_double_arrow_left, color: Colors.white, size: 32),
            ),
            _BrassCard(meta: prev, scale: 0.78, opacity: 0.48, onTap: ctrl.prevLanguage),
            const SizedBox(width: 8),
            Column(
              children: [
                _BrassCard(meta: curr, scale: 1.0, opacity: 1.0, onTap: () {}),
                const SizedBox(height: 6),
                Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..scale(1.0, -1.0),
                  child: Opacity(opacity: 0.22, child: _BrassCard(meta: curr, scale: 0.92, opacity: 1.0, onTap: () {})),
                ),
              ],
            ),
            const SizedBox(width: 8),
            _BrassCard(meta: next, scale: 0.78, opacity: 0.48, onTap: ctrl.nextLanguage),
            IconButton(
              onPressed: ctrl.nextLanguage,
              icon: const Icon(Icons.keyboard_double_arrow_right, color: Colors.white, size: 32),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrassCard extends StatelessWidget {
  final LanguageMeta meta;
  final double scale;
  final double opacity;
  final VoidCallback onTap;

  const _BrassCard({required this.meta, required this.scale, required this.opacity, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: 86,
            height: 108,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9E7B2F), Color(0xFF5D4616), Color(0xFFB9933B)],
              ),
              border: Border.all(color: const Color(0xFFE5C169), width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white70, width: 1.5)),
                  clipBehavior: Clip.antiAlias,
                  child: Row(
                    children: meta.flagBands.map((c) => Expanded(child: Container(color: c))).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  meta.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFF6E2A6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ScanScreen extends StatefulWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  final int initialTab;
  const ScanScreen({super.key, required this.ctrl, required this.strings, this.initialTab = 0});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  late int viewTab = widget.initialTab;
  double yaw = 0.65;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.ctrl;
    final s = widget.strings;
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final total = ctrl.rows * ctrl.cols;
        final maxAbs = ctrl.maxAbsValue();
        final diff = (ctrl.latestRaw - ctrl.baseline) * ctrl.sensitivityScale;

        return Scaffold(
          backgroundColor: const Color(0xFF0A1118),
          appBar: AppBar(
            backgroundColor: const Color(0xFF101B26),
            title: Text(viewTab == 0 ? s.liveScan : s.scan3d),
            actions: [
              IconButton(icon: const Icon(Icons.tune), onPressed: ctrl.calibrateBaseline),
              IconButton(
                icon: const Icon(Icons.save),
                onPressed: () {
                  ctrl.saveCurrentSession();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.savedMsg)));
                },
              ),
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: ctrl.resetMatrix),
            ],
          ),
          body: Column(
            children: [
              Container(
                width: double.infinity,
                color: const Color(0xFF132230),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Wrap(
                  spacing: 14,
                  children: [
                    Text('Δ ${diff.toStringAsFixed(2)}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    Text('${ctrl.cols} × ${ctrl.rows}'),
                    Text('${(ctrl.cols * ctrl.spacingMeters).toStringAsFixed(1)}m × ${(ctrl.rows * ctrl.spacingMeters).toStringAsFixed(1)}m'),
                    Text('${ctrl.currentIndex} / $total'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    ChoiceChip(label: Text(s.heatmap), selected: viewTab == 0, onSelected: (_) => setState(() => viewTab = 0)),
                    const SizedBox(width: 8),
                    ChoiceChip(label: Text(s.surface3d), selected: viewTab == 1, onSelected: (_) => setState(() => viewTab = 1)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(child: viewTab == 0 ? CustomPaint(painter: _GridHeatmapPainter(ctrl, maxAbs), child: Container()) : CustomPaint(painter: _Smooth3DPainter(ctrl, maxAbs, yaw), child: Container())),
                      if (ctrl.showColorBar) ...[const SizedBox(width: 10), _ColorBarWidget(maxAbs: maxAbs)],
                    ],
                  ),
                ),
              ),
              if (viewTab == 1) Slider(value: yaw, min: 0, max: math.pi * 2, onChanged: (v) => setState(() => yaw = v)),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: ctrl.pulseMode == ScanPulseMode.onePulse ? ctrl.recordOnePoint : ctrl.toggleRecording,
                        icon: Icon(ctrl.pulseMode == ScanPulseMode.onePulse ? Icons.add_location_alt : (ctrl.recording ? Icons.stop : Icons.play_arrow)),
                        label: Text(s.recordPoint),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(onPressed: ctrl.undoPoint, child: Text(s.undo)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AnalysisScreen extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const AnalysisScreen({super.key, required this.ctrl, required this.strings});

  @override
  Widget build(BuildContext context) {
    final maxAbs = ctrl.maxAbsValue();
    return Scaffold(
      backgroundColor: const Color(0xFF0A1118),
      appBar: AppBar(backgroundColor: const Color(0xFF101B26), title: Text(strings.analysisFilter)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Max Abs: ${maxAbs.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            Expanded(child: CustomPaint(painter: _GridHeatmapPainter(ctrl, maxAbs), child: Container())),
          ],
        ),
      ),
    );
  }
}

class FilesScreen extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const FilesScreen({super.key, required this.ctrl, required this.strings});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A1118),
          appBar: AppBar(backgroundColor: const Color(0xFF101B26), title: Text(strings.savedFiles)),
          body: ctrl.savedSessions.isEmpty
              ? Center(child: Text(strings.emptyFiles))
              : ListView.builder(
                  itemCount: ctrl.savedSessions.length,
                  itemBuilder: (context, i) {
                    final item = ctrl.savedSessions[i];
                    return ListTile(
                      title: Text(item.title),
                      subtitle: Text(item.createdAt.toIso8601String()),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          ctrl.savedSessions.removeAt(i);
                          ctrl.notifyListeners();
                        },
                      ),
                      onTap: () {
                        ctrl.loadSession(item);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}

class BtScreen extends StatelessWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const BtScreen({super.key, required this.ctrl, required this.strings});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFF0A1118),
          appBar: AppBar(backgroundColor: const Color(0xFF101B26), title: Text(strings.bluetooth)),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(ctrl.btConnected ? '${strings.connected}: ${ctrl.btDeviceName}' : strings.disconnected),
                  value: ctrl.btConnected,
                  onChanged: (_) => ctrl.toggleBtConnection(),
                ),
                if (!ctrl.btConnected) ...[
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () {
                      ctrl.onIncomingReading(ctrl.latestRaw + 12.5);
                      ctrl.recordOnePoint();
                    },
                    child: Text(strings.testSample),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ColorBarWidget extends StatelessWidget {
  final double maxAbs;
  const _ColorBarWidget({required this.maxAbs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Column(
        children: [
          Text('+${maxAbs.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10, color: Colors.white70)),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    heatColorForValue(maxAbs, maxAbs),
                    heatColorForValue(maxAbs * 0.5, maxAbs),
                    heatColorForValue(0, maxAbs),
                    heatColorForValue(-maxAbs * 0.5, maxAbs),
                    heatColorForValue(-maxAbs, maxAbs),
                  ],
                ),
              ),
            ),
          ),
          Text('-${maxAbs.toStringAsFixed(1)}', style: const TextStyle(fontSize: 10, color: Colors.white70)),
        ],
      ),
    );
  }
}

class _GridHeatmapPainter extends CustomPainter {
  final GridScanController ctrl;
  final double maxAbs;
  _GridHeatmapPainter(this.ctrl, this.maxAbs);

  @override
  void paint(Canvas canvas, Size size) {
    const padLeft = 42.0;
    const padTop = 22.0;
    final w = (size.width - padLeft).clamp(1.0, double.infinity);
    final h = (size.height - padTop).clamp(1.0, double.infinity);
    final cellW = w / ctrl.cols;
    final cellH = h / ctrl.rows;
    final activeCoord = ctrl.currentIndex < ctrl.rows * ctrl.cols ? ctrl.indexToCoord(ctrl.currentIndex) : (-1, -1);
    final borderPaint = Paint()..style = PaintingStyle.stroke..color = Colors.white24..strokeWidth = 1;
    final activePaint = Paint()..style = PaintingStyle.stroke..color = Colors.amber..strokeWidth = 2.5;

    for (int r = 0; r < ctrl.rows; r++) {
      final y = padTop + r * cellH;
      final tp = TextPainter(text: TextSpan(text: '${(r * ctrl.spacingMeters).toStringAsFixed(1)}m', style: const TextStyle(color: Colors.white60, fontSize: 10)), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(2, y + cellH * 0.25));

      for (int c = 0; c < ctrl.cols; c++) {
        final x = padLeft + c * cellW;
        final rect = Rect.fromLTWH(x, y, cellW, cellH);
        final val = ctrl.matrix[r][c];
        canvas.drawRect(rect, Paint()..color = val == null ? Colors.black : heatColorForValue(val, maxAbs));
        canvas.drawRect(rect, borderPaint);
        if (r == activeCoord.$1 && c == activeCoord.$2) canvas.drawRect(rect.deflate(1), activePaint);
        if (ctrl.showCellValues && val != null && cellW > 24 && cellH > 14) {
          final vtp = TextPainter(text: TextSpan(text: val.toStringAsFixed(0), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)), textDirection: TextDirection.ltr)..layout();
          vtp.paint(canvas, Offset(x + (cellW - vtp.width) / 2, y + (cellH - vtp.height) / 2));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridHeatmapPainter old) => true;
}

class _Smooth3DPainter extends CustomPainter {
  final GridScanController ctrl;
  final double maxAbs;
  final double yaw;
  _Smooth3DPainter(this.ctrl, this.maxAbs, this.yaw);

  @override
  void paint(Canvas canvas, Size size) {
    final m = ctrl.smoothedMatrix();
    const tilt = 0.62;
    final ext = math.max(ctrl.rows, ctrl.cols) * ctrl.spacingMeters;
    final scale = math.min(size.width, size.height) / (ext * 1.45);
    final cx = ctrl.cols / 2.0;
    final cz = ctrl.rows / 2.0;

    Offset project(double x, double z, double h) {
      final dx = (x - cx) * ctrl.spacingMeters;
      final dz = (z - cz) * ctrl.spacingMeters;
      final rx = dx * math.cos(yaw) - dz * math.sin(yaw);
      final rz = dx * math.sin(yaw) + dz * math.cos(yaw);
      return Offset(size.width / 2 + rx * scale, size.height * 0.62 + (rz * math.sin(tilt) - h * math.cos(tilt)) * scale);
    }

    final strokeWidth = (scale * ctrl.spacingMeters * 0.72).clamp(3.0, 22.0);
    for (int r = 0; r < ctrl.rows; r++) {
      for (int c = 0; c < ctrl.cols; c++) {
        final v = m[r][c];
        if (v == null) continue;
        final clampedH = (v / maxAbs).clamp(-1.0, 1.0) * ext * 0.22;
        canvas.drawLine(
          project(c + 0.5, r + 0.5, 0),
          project(c + 0.5, r + 0.5, clampedH),
          Paint()..color = heatColorForValue(v, maxAbs)..strokeWidth = strokeWidth..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Smooth3DPainter old) => true;
}
