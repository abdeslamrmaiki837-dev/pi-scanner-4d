import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const PiScanner4DApp());
}

class PiScanner4DApp extends StatelessWidget {
  const PiScanner4DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'pi-scanner-4d',
      theme: ThemeData.dark(),
      home: const GridScanScreen(),
    );
  }
}

enum ScanPulseMode { onePulse, autoPulse }

class GridScanController extends ChangeNotifier {
  static const int minRows = 1;
  static const int maxRows = 20;
  static const int minCols = 1;
  static const int maxCols = 10;

  int rows = 20; // عمودي (1..20)
  int cols = 5;  // أفقي (1..10)
  double spacingMeters = 0.30;
  bool zigzag = true;
  bool showCellValues = true;
  bool showColorBar = true;
  bool smooth3D = true;
  ScanPulseMode pulseMode = ScanPulseMode.onePulse;
  Duration autoInterval = const Duration(milliseconds: 700);

  double latestRaw = 0.0;
  double baseline = 0.0;
  bool recording = false;
  int currentIndex = 0;

  late List<List<double?>> matrix;
  Timer? _autoTimer;

  GridScanController() {
    resetMatrix();
  }

  void resetMatrix() {
    stopAuto();
    recording = false;
    currentIndex = 0;
    matrix = List.generate(rows, (_) => List<double?>.filled(cols, null));
    notifyListeners();
  }

  void updateDimensions({required int newRows, required int newCols}) {
    final clampedRows = newRows.clamp(minRows, maxRows);
    final clampedCols = newCols.clamp(minCols, maxCols);
    if (clampedRows == rows && clampedCols == cols) return;
    rows = clampedRows;
    cols = clampedCols;
    resetMatrix();
  }

  void calibrateBaseline() {
    baseline = latestRaw;
    notifyListeners();
  }

  void onIncomingReading(double value) {
    latestRaw = value;
    if (recording && pulseMode == ScanPulseMode.autoPulse && _autoTimer == null) {
      startAuto();
    }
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
        if (v != null) {
          maxVal = math.max(maxVal, v.abs());
        }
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

class GridScanScreen extends StatefulWidget {
  final Stream<double>? readingsStream;
  final void Function(String cmd)? onSendCommand;

  const GridScanScreen({
    super.key,
    this.readingsStream,
    this.onSendCommand,
  });

  @override
  State<GridScanScreen> createState() => _GridScanScreenState();
}

class _GridScanScreenState extends State<GridScanScreen> {
  final GridScanController ctrl = GridScanController();
  StreamSubscription<double>? _sub;
  int viewTab = 0;
  double yaw = 0.65;

  @override
  void initState() {
    super.initState();
    _sub = widget.readingsStream?.listen(ctrl.onIncomingReading);
  }

  @override
  void dispose() {
    _sub?.cancel();
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A1118),
        appBar: AppBar(
          backgroundColor: const Color(0xFF101B26),
          title: const Text('المسح الشبكي — pi-scanner-4d'),
          actions: [
            IconButton(
              tooltip: 'معايرة الصفر',
              icon: const Icon(Icons.tune),
              onPressed: () {
                ctrl.calibrateBaseline();
                widget.onSendCommand?.call('C');
              },
            ),
            IconButton(
              tooltip: 'تصفير الشبكة',
              icon: const Icon(Icons.delete_outline),
              onPressed: ctrl.resetMatrix,
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: ctrl,
          builder: (context, _) {
            final total = ctrl.rows * ctrl.cols;
            final maxAbs = ctrl.maxAbsValue();
            return Column(
              children: [
                _buildTopStats(total),
                _buildControlsBar(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('خريطة الشبكة'),
                        selected: viewTab == 0,
                        onSelected: (_) => setState(() => viewTab = 0),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('سطح 3D ناعم'),
                        selected: viewTab == 1,
                        onSelected: (_) => setState(() => viewTab = 1),
                      ),
                      const Spacer(),
                      Text('النقطة ${ctrl.currentIndex} / $total'),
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
                              ? CustomPaint(
                                  painter: _GridHeatmapPainter(ctrl, maxAbs),
                                  child: Container(),
                                )
                              : CustomPaint(
                                  painter: _Smooth3DPainter(ctrl, maxAbs, yaw),
                                  child: Container(),
                                ),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        const Text('زاوية 3D'),
                        Expanded(
                          child: Slider(
                            value: yaw,
                            min: 0,
                            max: math.pi * 2,
                            onChanged: (v) => setState(() => yaw = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                _buildBottomActions(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopStats(int total) {
    final diff = ctrl.latestRaw - ctrl.baseline;
    return Container(
      width: double.infinity,
      color: const Color(0xFF132230),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          Text('القراءة: ${diff.toStringAsFixed(2)}', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          Text('الأساس: ${ctrl.baseline.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white70)),
          Text('الأبعاد: ${ctrl.cols} أفقي × ${ctrl.rows} عمودي', style: const TextStyle(color: Colors.white70)),
          Text('المساحة: ${(ctrl.cols * ctrl.spacingMeters).toStringAsFixed(1)}م × ${(ctrl.rows * ctrl.spacingMeters).toStringAsFixed(1)}م', style: const TextStyle(color: Colors.white70)),
          Text('الإجمالي: $total خانة', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildControlsBar() {
    return ExpansionTile(
      initiallyExpanded: true,
      title: const Text('تخصيص الشبكة (أفقي 1-10 / عمودي 1-20)'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            children: [
              _dimensionControl(
                label: 'أفقي (أعمدة)',
                value: ctrl.cols,
                min: GridScanController.minCols,
                max: GridScanController.maxCols,
                onChanged: (v) => ctrl.updateDimensions(newRows: ctrl.rows, newCols: v),
              ),
              _dimensionControl(
                label: 'عمودي (صفوف)',
                value: ctrl.rows,
                min: GridScanController.minRows,
                max: GridScanController.maxRows,
                onChanged: (v) => ctrl.updateDimensions(newRows: v, newCols: ctrl.cols),
              ),
              Row(
                children: [
                  const Text('التباعد (م): '),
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
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(label: const Text('متعرج Zigzag'), selected: ctrl.zigzag, onSelected: (v) => setState(() { ctrl.zigzag = v; ctrl.resetMatrix(); })),
                  FilterChip(label: const Text('أرقام الخلايا'), selected: ctrl.showCellValues, onSelected: (v) => setState(() => ctrl.showCellValues = v)),
                  FilterChip(label: const Text('مقياس الألوان'), selected: ctrl.showColorBar, onSelected: (v) => setState(() => ctrl.showColorBar = v)),
                  FilterChip(label: const Text('تنعيم 3D'), selected: ctrl.smooth3D, onSelected: (v) => setState(() => ctrl.smooth3D = v)),
                  ChoiceChip(label: const Text('One Pulse (+1)'), selected: ctrl.pulseMode == ScanPulseMode.onePulse, onSelected: (_) => setState(() { ctrl.pulseMode = ScanPulseMode.onePulse; ctrl.stopAuto(); })),
                  ChoiceChip(label: const Text('Auto Pulse'), selected: ctrl.pulseMode == ScanPulseMode.autoPulse, onSelected: (_) => setState(() => ctrl.pulseMode = ScanPulseMode.autoPulse)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _dimensionControl({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(width: 112, child: Text('$label ($min-$max)')),
        IconButton(
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 28,
          child: Text('$value', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        IconButton(
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: max - min,
            label: '$value',
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: ctrl.pulseMode == ScanPulseMode.onePulse ? ctrl.recordOnePoint : ctrl.toggleRecording,
              icon: Icon(ctrl.pulseMode == ScanPulseMode.onePulse ? Icons.add_location_alt : (ctrl.recording ? Icons.stop : Icons.play_arrow)),
              label: Text(
                ctrl.pulseMode == ScanPulseMode.onePulse
                    ? 'تسجيل نقطة (+1)'
                    : (ctrl.recording ? 'إيقاف التلقائي' : 'بدء التلقائي'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: ctrl.undoPoint,
            child: const Text('تراجع'),
          ),
        ],
      ),
    );
  }
}

class _ColorBarWidget extends StatelessWidget {
  final double maxAbs;
  const _ColorBarWidget({required this.maxAbs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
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

    const labelStyle = TextStyle(color: Colors.white60, fontSize: 10);
    for (int r = 0; r < ctrl.rows; r++) {
      final y = padTop + r * cellH;
      final tp = TextPainter(
        text: TextSpan(text: '${(r * ctrl.spacingMeters).toStringAsFixed(1)}m', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y + cellH * 0.25));

      for (int c = 0; c < ctrl.cols; c++) {
        final x = padLeft + c * cellW;
        final rect = Rect.fromLTWH(x, y, cellW, cellH);
        final val = ctrl.matrix[r][c];
        final fill = Paint()..color = val == null ? Colors.black : heatColorForValue(val, maxAbs);
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, borderPaint);

        if (r == activeCoord.$1 && c == activeCoord.$2) {
          canvas.drawRect(rect.deflate(1), activePaint);
        }

        if (ctrl.showCellValues && val != null && cellW > 24 && cellH > 14) {
          final vtp = TextPainter(
            text: TextSpan(
              text: val.toStringAsFixed(0),
              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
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
        final base = project(c + 0.5, r + 0.5, 0);
        final top = project(c + 0.5, r + 0.5, clampedH);
        final paint = Paint()
          ..color = heatColorForValue(v, maxAbs)
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(base, top, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Smooth3DPainter old) => true;
}
