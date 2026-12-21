import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const PiScanner4DApp());
}

enum ScanPulseMode { onePulse, autoPulse }

enum AppLanguage {
  system,
  ar,
  en,
  fr,
  es,
  de,
  tr,
}

class AppStrings {
  final AppLanguage lang;
  const AppStrings(this.lang);

  bool get isRtl => lang == AppLanguage.ar;

  static AppLanguage resolveFromLocale(Locale locale) {
    switch (locale.languageCode.toLowerCase()) {
      case 'ar':
        return AppLanguage.ar;
      case 'fr':
        return AppLanguage.fr;
      case 'es':
        return AppLanguage.es;
      case 'de':
        return AppLanguage.de;
      case 'tr':
        return AppLanguage.tr;
      default:
        return AppLanguage.en;
    }
  }

  String get appTitle => const {
        AppLanguage.ar: 'pi-scanner-4d',
        AppLanguage.en: 'pi-scanner-4d',
        AppLanguage.fr: 'pi-scanner-4d',
        AppLanguage.es: 'pi-scanner-4d',
        AppLanguage.de: 'pi-scanner-4d',
        AppLanguage.tr: 'pi-scanner-4d',
        AppLanguage.system: 'pi-scanner-4d',
      }[lang]!;

  String get settings => const {
        AppLanguage.ar: 'الإعدادات',
        AppLanguage.en: 'Settings',
        AppLanguage.fr: 'Paramètres',
        AppLanguage.es: 'Ajustes',
        AppLanguage.de: 'Einstellungen',
        AppLanguage.tr: 'Ayarlar',
        AppLanguage.system: 'Settings',
      }[lang]!;

  String get gridScan => const {
        AppLanguage.ar: 'المسح الشبكي',
        AppLanguage.en: 'Grid Scan',
        AppLanguage.fr: 'Scan Grille',
        AppLanguage.es: 'Escaneo Cuadrícula',
        AppLanguage.de: 'Raster-Scan',
        AppLanguage.tr: 'Izgara Tarama',
        AppLanguage.system: 'Grid Scan',
      }[lang]!;

  String get heatmap => const {
        AppLanguage.ar: 'خريطة الشبكة',
        AppLanguage.en: 'Heatmap',
        AppLanguage.fr: 'Carte Thermique',
        AppLanguage.es: 'Mapa Térmico',
        AppLanguage.de: 'Heatmap',
        AppLanguage.tr: 'Isı Haritası',
        AppLanguage.system: 'Heatmap',
      }[lang]!;

  String get surface3d => const {
        AppLanguage.ar: 'سطح 3D ناعم',
        AppLanguage.en: 'Smooth 3D',
        AppLanguage.fr: '3D Lissé',
        AppLanguage.es: '3D Suave',
        AppLanguage.de: 'Glattes 3D',
        AppLanguage.tr: 'Yumuşak 3D',
        AppLanguage.system: 'Smooth 3D',
      }[lang]!;

  String get horizontalCols => const {
        AppLanguage.ar: 'أفقي (1-10)',
        AppLanguage.en: 'Horizontal (1-10)',
        AppLanguage.fr: 'Horizontal (1-10)',
        AppLanguage.es: 'Horizontal (1-10)',
        AppLanguage.de: 'Horizontal (1-10)',
        AppLanguage.tr: 'Yatay (1-10)',
        AppLanguage.system: 'Horizontal (1-10)',
      }[lang]!;

  String get verticalRows => const {
        AppLanguage.ar: 'عمودي (1-20)',
        AppLanguage.en: 'Vertical (1-20)',
        AppLanguage.fr: 'Vertical (1-20)',
        AppLanguage.es: 'Vertical (1-20)',
        AppLanguage.de: 'Vertikal (1-20)',
        AppLanguage.tr: 'Dikey (1-20)',
        AppLanguage.system: 'Vertical (1-20)',
      }[lang]!;

  String get spacingMeters => const {
        AppLanguage.ar: 'التباعد (متر)',
        AppLanguage.en: 'Spacing (m)',
        AppLanguage.fr: 'Espacement (m)',
        AppLanguage.es: 'Espaciado (m)',
        AppLanguage.de: 'Abstand (m)',
        AppLanguage.tr: 'Aralık (m)',
        AppLanguage.system: 'Spacing (m)',
      }[lang]!;

  String get zigzag => const {
        AppLanguage.ar: 'مسار متعرج (Zigzag)',
        AppLanguage.en: 'Zigzag Path',
        AppLanguage.fr: 'Parcours Zigzag',
        AppLanguage.es: 'Ruta Zigzag',
        AppLanguage.de: 'Zickzack-Pfad',
        AppLanguage.tr: 'Zikzak Yolu',
        AppLanguage.system: 'Zigzag Path',
      }[lang]!;

  String get cellValues => const {
        AppLanguage.ar: 'إظهار أرقام الخلايا',
        AppLanguage.en: 'Show Cell Values',
        AppLanguage.fr: 'Afficher Valeurs',
        AppLanguage.es: 'Mostrar Valores',
        AppLanguage.de: 'Zellwerte anzeigen',
        AppLanguage.tr: 'Hücre Değerleri',
        AppLanguage.system: 'Show Cell Values',
      }[lang]!;

  String get colorBar => const {
        AppLanguage.ar: 'إظهار مقياس الألوان',
        AppLanguage.en: 'Show Color Bar',
        AppLanguage.fr: 'Barre de Couleurs',
        AppLanguage.es: 'Barra de Color',
        AppLanguage.de: 'Farbskala',
        AppLanguage.tr: 'Renk Çubuğu',
        AppLanguage.system: 'Show Color Bar',
      }[lang]!;

  String get smooth3dToggle => const {
        AppLanguage.ar: 'تنعيم السطح 3D',
        AppLanguage.en: 'Smooth 3D Surface',
        AppLanguage.fr: 'Lissage 3D',
        AppLanguage.es: 'Suavizado 3D',
        AppLanguage.de: '3D-Glättung',
        AppLanguage.tr: '3D Yumuşatma',
        AppLanguage.system: 'Smooth 3D Surface',
      }[lang]!;

  String get pulseModeLabel => const {
        AppLanguage.ar: 'وضع التسجيل',
        AppLanguage.en: 'Pulse Mode',
        AppLanguage.fr: 'Mode Impulsion',
        AppLanguage.es: 'Modo Pulso',
        AppLanguage.de: 'Impulsmodus',
        AppLanguage.tr: 'Darbe Modu',
        AppLanguage.system: 'Pulse Mode',
      }[lang]!;

  String get languageLabel => const {
        AppLanguage.ar: 'اللغة',
        AppLanguage.en: 'Language',
        AppLanguage.fr: 'Langue',
        AppLanguage.es: 'Idioma',
        AppLanguage.de: 'Sprache',
        AppLanguage.tr: 'Dil',
        AppLanguage.system: 'Language',
      }[lang]!;

  String get recordPoint => const {
        AppLanguage.ar: 'تسجيل نقطة (+1)',
        AppLanguage.en: 'Record Point (+1)',
        AppLanguage.fr: 'Enregistrer (+1)',
        AppLanguage.es: 'Registrar (+1)',
        AppLanguage.de: 'Punkt (+1)',
        AppLanguage.tr: 'Nokta Ekle (+1)',
        AppLanguage.system: 'Record Point (+1)',
      }[lang]!;

  String get undo => const {
        AppLanguage.ar: 'تراجع',
        AppLanguage.en: 'Undo',
        AppLanguage.fr: 'Annuler',
        AppLanguage.es: 'Deshacer',
        AppLanguage.de: 'Rückgängig',
        AppLanguage.tr: 'Geri Al',
        AppLanguage.system: 'Undo',
      }[lang]!;
}

class GridScanController extends ChangeNotifier {
  static const int minRows = 1;
  static const int maxRows = 20;
  static const int minCols = 1;
  static const int maxCols = 10;

  int rows = 20;
  int cols = 5;
  double spacingMeters = 0.30;
  bool zigzag = true;
  bool showCellValues = true;
  bool showColorBar = true;
  bool smooth3D = true;
  ScanPulseMode pulseMode = ScanPulseMode.onePulse;
  Duration autoInterval = const Duration(milliseconds: 700);
  AppLanguage languageSelection = AppLanguage.system;

  double latestRaw = 0.0;
  double baseline = 0.0;
  bool recording = false;
  int currentIndex = 0;

  late List<List<double?>> matrix;
  Timer? _autoTimer;

  GridScanController() {
    resetMatrix();
  }

  void setLanguage(AppLanguage lang) {
    languageSelection = lang;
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
    matrix[coord.$1][coord.$2] = latestRaw - baseline;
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
      if (pulseMode == ScanPulseMode.autoPulse) {
        startAuto();
      }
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
        final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
        final activeLang = ctrl.languageSelection == AppLanguage.system
            ? AppStrings.resolveFromLocale(deviceLocale)
            : ctrl.languageSelection;
        final strings = AppStrings(activeLang);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: strings.appTitle,
          theme: ThemeData.dark(),
          builder: (context, child) {
            return Directionality(
              textDirection: strings.isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: MainScannerShell(ctrl: ctrl, strings: strings),
        );
      },
    );
  }
}

class MainScannerShell extends StatefulWidget {
  final GridScanController ctrl;
  final AppStrings strings;
  const MainScannerShell({super.key, required this.ctrl, required this.strings});

  @override
  State<MainScannerShell> createState() => _MainScannerShellState();
}

class _MainScannerShellState extends State<MainScannerShell> {
  int tabIndex = 0; // 0 = Scan, 1 = Settings
  int viewTab = 0;  // 0 = Heatmap, 1 = 3D
  double yaw = 0.65;

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.ctrl;
    final s = widget.strings;
    final total = ctrl.rows * ctrl.cols;
    final maxAbs = ctrl.maxAbsValue();

    return Scaffold(
      backgroundColor: const Color(0xFF0A1118),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101B26),
        title: Text(tabIndex == 0 ? s.gridScan : s.settings),
        actions: [
          if (tabIndex == 0) ...[
            IconButton(
              icon: const Icon(Icons.tune),
              onPressed: ctrl.calibrateBaseline,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: ctrl.resetMatrix,
            ),
          ],
        ],
      ),
      body: tabIndex == 0 ? _buildScanBody(ctrl, s, total, maxAbs) : _buildSettingsBody(ctrl, s),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (i) => setState(() => tabIndex = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.grid_on), label: s.gridScan),
          NavigationDestination(icon: const Icon(Icons.settings), label: s.settings),
        ],
      ),
    );
  }

  Widget _buildScanBody(GridScanController ctrl, AppStrings s, int total, double maxAbs) {
    final diff = ctrl.latestRaw - ctrl.baseline;
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: const Color(0xFF132230),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            spacing: 14,
            runSpacing: 4,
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
                Expanded(
                  child: viewTab == 0
                      ? CustomPaint(painter: _GridHeatmapPainter(ctrl, maxAbs), child: Container())
                      : CustomPaint(painter: _Smooth3DPainter(ctrl, maxAbs, yaw), child: Container()),
                ),
                if (ctrl.showColorBar) ...[
                  const SizedBox(width: 10),
                  _ColorBarWidget(maxAbs: maxAbs),
                ],
              ],
            ),
          ),
        ),
        if (viewTab == 1)
          Slider(value: yaw, min: 0, max: math.pi * 2, onChanged: (v) => setState(() => yaw = v)),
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
    );
  }

  Widget _buildSettingsBody(GridScanController ctrl, AppStrings s) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(s.languageLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 8),
        DropdownButtonFormField<AppLanguage>(
          value: ctrl.languageSelection,
          items: const [
            DropdownMenuItem(value: AppLanguage.system, child: Text('System / تلقائي')),
            DropdownMenuItem(value: AppLanguage.ar, child: Text('العربية')),
            DropdownMenuItem(value: AppLanguage.en, child: Text('English')),
            DropdownMenuItem(value: AppLanguage.fr, child: Text('Français')),
            DropdownMenuItem(value: AppLanguage.es, child: Text('Español')),
            DropdownMenuItem(value: AppLanguage.de, child: Text('Deutsch')),
            DropdownMenuItem(value: AppLanguage.tr, child: Text('Türkçe')),
          ],
          onChanged: (v) {
            if (v != null) ctrl.setLanguage(v);
          },
        ),
        const Divider(height: 28),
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
                onChanged: (v) => setState(() => ctrl.spacingMeters = v),
              ),
            ),
          ],
        ),
        SwitchListTile(
          title: Text(s.zigzag),
          value: ctrl.zigzag,
          onChanged: (v) {
            ctrl.zigzag = v;
            ctrl.resetMatrix();
          },
        ),
        SwitchListTile(
          title: Text(s.cellValues),
          value: ctrl.showCellValues,
          onChanged: (v) => setState(() => ctrl.showCellValues = v),
        ),
        SwitchListTile(
          title: Text(s.colorBar),
          value: ctrl.showColorBar,
          onChanged: (v) => setState(() => ctrl.showColorBar = v),
        ),
        SwitchListTile(
          title: Text(s.smooth3dToggle),
          value: ctrl.smooth3D,
          onChanged: (v) => setState(() => ctrl.smooth3D = v),
        ),
        ListTile(
          title: Text(s.pulseModeLabel),
          trailing: SegmentedButton<ScanPulseMode>(
            segments: const [
              ButtonSegment(value: ScanPulseMode.onePulse, label: Text('+1')),
              ButtonSegment(value: ScanPulseMode.autoPulse, label: Text('Auto')),
            ],
            selected: {ctrl.pulseMode},
            onSelectionChanged: (set) {
              ctrl.pulseMode = set.first;
              ctrl.stopAuto();
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget _dimRow(String label, int val, int min, int max, ValueChanged<int> onChanged) {
    return Row(
      children: [
        SizedBox(width: 135, child: Text(label)),
        IconButton(onPressed: val > min ? () => onChanged(val - 1) : null, icon: const Icon(Icons.remove_circle_outline)),
        SizedBox(width: 28, child: Text('$val', textAlign: TextAlign.center)),
        IconButton(onPressed: val < max ? () => onChanged(val + 1) : null, icon: const Icon(Icons.add_circle_outline)),
        Expanded(
          child: Slider(
            value: val.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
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
      final tp = TextPainter(
        text: TextSpan(text: '${(r * ctrl.spacingMeters).toStringAsFixed(1)}m', style: const TextStyle(color: Colors.white60, fontSize: 10)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y + cellH * 0.25));

      for (int c = 0; c < ctrl.cols; c++) {
        final x = padLeft + c * cellW;
        final rect = Rect.fromLTWH(x, y, cellW, cellH);
        final val = ctrl.matrix[r][c];
        canvas.drawRect(rect, Paint()..color = val == null ? Colors.black : heatColorForValue(val, maxAbs));
        canvas.drawRect(rect, borderPaint);

        if (r == activeCoord.$1 && c == activeCoord.$2) {
          canvas.drawRect(rect.deflate(1), activePaint);
        }

        if (ctrl.showCellValues && val != null && cellW > 24 && cellH > 14) {
          final vtp = TextPainter(
            text: TextSpan(text: val.toStringAsFixed(0), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            textDirection: TextDirection.ltr,
          )..layout();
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
      return Offset(
        size.width / 2 + rx * scale,
        size.height * 0.62 + (rz * math.sin(tilt) - h * math.cos(tilt)) * scale,
      );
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
          Paint()
            ..color = heatColorForValue(v, maxAbs)
            ..strokeWidth = strokeWidth
            ..strokeCap = StrokeCap.round,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Smooth3DPainter old) => true;
}
