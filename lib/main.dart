import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

void main() {
  runApp(const PiScanner4DApp());
}

class PiScanner4DApp extends StatelessWidget {
  const PiScanner4DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PI 4D Ground Scanner',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0D12),
      ),
      home: const PiScannerHomePage(),
    );
  }
}

enum TransportMode { hybrid, bluetoothOnly, wifiOnly }
enum LinkStatus { disconnected, connecting, connected, error }
enum ScanDisplayMode { lineAndArea, heatmap }

class HybridConnectionService extends ChangeNotifier {
  TransportMode mode = TransportMode.hybrid;
  LinkStatus bluetoothStatus = LinkStatus.disconnected;
  LinkStatus wifiStatus = LinkStatus.disconnected;

  String bluetoothDeviceLabel = 'HC-05';
  String wifiHost = '192.168.4.1';
  int wifiPort = 8080;

  BluetoothConnection? _btConnection;
  StreamSubscription<Uint8List>? _btSub;
  final StringBuffer _btBuffer = StringBuffer();

  Socket? _wifiSocket;
  StreamSubscription<String>? _wifiSub;

  final StreamController<double> _samplesController =
      StreamController<double>.broadcast();
  Stream<double> get samplesStream => _samplesController.stream;

  String get statusSummary {
    final bt = bluetoothStatus == LinkStatus.connected
        ? 'BT:$bluetoothDeviceLabel'
        : 'BT:--';
    final wf = wifiStatus == LinkStatus.connected ? 'Wi-Fi:OK' : 'Wi-Fi:--';
    return '$bt  |  $wf';
  }

  void setMode(TransportMode newMode) {
    mode = newMode;
    notifyListeners();
  }

  Future<List<BluetoothDevice>> getBondedBluetoothDevices() async {
    try {
      final state = await FlutterBluetoothSerial.instance.state;
      if (state != BluetoothState.STATE_ON) {
        await FlutterBluetoothSerial.instance.requestEnable();
      }
      return await FlutterBluetoothSerial.instance.getBondedDevices();
    } catch (_) {
      return [];
    }
  }

  Future<bool> connectBluetooth(BluetoothDevice device) async {
    if (mode == TransportMode.wifiOnly) return false;

    await disconnectBluetooth();
    bluetoothDeviceLabel = device.name?.trim().isNotEmpty == true
        ? device.name!.trim()
        : device.address;
    bluetoothStatus = LinkStatus.connecting;
    notifyListeners();

    try {
      final conn = await BluetoothConnection.toAddress(device.address);
      _btConnection = conn;
      bluetoothStatus = LinkStatus.connected;
      notifyListeners();

      _btSub = conn.input?.listen(
        (Uint8List data) {
          final text = utf8.decode(data, allowMalformed: true);
          _btBuffer.write(text);
          final raw = _btBuffer.toString();
          final lines = raw.split('\n');
          _btBuffer.clear();
          if (!raw.endsWith('\n') && lines.isNotEmpty) {
            _btBuffer.write(lines.removeLast());
          }
          for (final line in lines) {
            ingestRawLine(line);
          }
        },
        onError: (_) {
          bluetoothStatus = LinkStatus.error;
          notifyListeners();
        },
        onDone: () {
          bluetoothStatus = LinkStatus.disconnected;
          notifyListeners();
        },
      );
      return true;
    } catch (_) {
      bluetoothStatus = LinkStatus.error;
      notifyListeners();
      return false;
    }
  }

  Future<void> disconnectBluetooth() async {
    await _btSub?.cancel();
    _btSub = null;
    _btBuffer.clear();
    try {
      await _btConnection?.close();
      _btConnection?.dispose();
    } catch (_) {}
    _btConnection = null;
    bluetoothStatus = LinkStatus.disconnected;
    notifyListeners();
  }

  Future<void> connectWifi({String? host, int? port}) async {
    if (mode == TransportMode.bluetoothOnly) return;

    wifiHost = (host ?? wifiHost).trim();
    wifiPort = port ?? wifiPort;

    await disconnectWifi();
    wifiStatus = LinkStatus.connecting;
    notifyListeners();

    try {
      final socket = await Socket.connect(
        wifiHost,
        wifiPort,
        timeout: const Duration(seconds: 5),
      );
      _wifiSocket = socket;
      wifiStatus = LinkStatus.connected;
      notifyListeners();

      _wifiSub = utf8.decoder
          .bind(socket)
          .transform(const LineSplitter())
          .listen(
            ingestRawLine,
            onError: (_) {
              wifiStatus = LinkStatus.error;
              notifyListeners();
            },
            onDone: () {
              wifiStatus = LinkStatus.disconnected;
              notifyListeners();
            },
          );
    } catch (_) {
      wifiStatus = LinkStatus.error;
      notifyListeners();
    }
  }

  Future<void> disconnectWifi() async {
    await _wifiSub?.cancel();
    _wifiSub = null;
    try {
      _wifiSocket?.destroy();
    } catch (_) {}
    _wifiSocket = null;
    wifiStatus = LinkStatus.disconnected;
    notifyListeners();
  }

  void ingestRawLine(String rawLine) {
    final clean = rawLine.trim();
    if (clean.isEmpty) return;

    double? value = double.tryParse(clean);
    if (value == null && clean.startsWith('{')) {
      try {
        final decoded = jsonDecode(clean);
        if (decoded is Map) {
          final v = decoded['val'] ?? decoded['value'] ?? decoded['signal'];
          if (v is num) value = v.toDouble();
        }
      } catch (_) {}
    }
    if (value == null && clean.contains(':')) {
      value = double.tryParse(clean.split(':').last.trim());
    }

    if (value != null && value.isFinite && !_samplesController.isClosed) {
      _samplesController.add(value);
    }
  }

  Future<bool> sendCommand(String command) async {
    final cmd = command.trim();
    if (cmd.isEmpty) return false;

    final canUseBt = mode != TransportMode.wifiOnly &&
        bluetoothStatus == LinkStatus.connected &&
        _btConnection != null &&
        _btConnection!.isConnected;

    if (canUseBt) {
      try {
        _btConnection!.output.add(Uint8List.fromList(utf8.encode('$cmd\n')));
        await _btConnection!.output.allSent;
        return true;
      } catch (_) {
        if (mode == TransportMode.bluetoothOnly) return false;
      }
    }

    if (mode != TransportMode.bluetoothOnly &&
        wifiStatus == LinkStatus.connected &&
        _wifiSocket != null) {
      try {
        _wifiSocket!.write('$cmd\n');
        await _wifiSocket!.flush();
        return true;
      } catch (_) {
        return false;
      }
    }

    return false;
  }

  @override
  Future<void> dispose() async {
    await disconnectBluetooth();
    await disconnectWifi();
    await _samplesController.close();
    super.dispose();
  }
}

class PiScannerHomePage extends StatefulWidget {
  const PiScannerHomePage({super.key});

  @override
  State<PiScannerHomePage> createState() => _PiScannerHomePageState();
}

class _PiScannerHomePageState extends State<PiScannerHomePage> {
  final HybridConnectionService _service = HybridConnectionService();
  final List<double> _pendingBuffer = [];
  final List<double> _rawSamples = [];
  double _currentValue = 0.0;

  StreamSubscription<double>? _sampleSub;
  Timer? _uiTimer;

  @override
  void initState() {
    super.initState();

    _sampleSub = _service.samplesStream.listen((value) {
      _pendingBuffer.add(value);
    });

    _uiTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (_pendingBuffer.isEmpty || !mounted) return;
      setState(() {
        for (final v in _pendingBuffer) {
          _currentValue = v;
          _rawSamples.add(v);
          if (_rawSamples.length > 288) {
            _rawSamples.removeAt(0);
          }
        }
        _pendingBuffer.clear();
      });
    });
  }

  @override
  void dispose() {
    _sampleSub?.cancel();
    _uiTimer?.cancel();
    _service.dispose();
    super.dispose();
  }

  void _clearSamples() {
    setState(() {
      _pendingBuffer.clear();
      _rawSamples.clear();
      _currentValue = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PI 4D Ground Scanner'),
        actions: [
          IconButton(
            tooltip: 'مسح البيانات',
            onPressed: _clearSamples,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            HybridTransportBar(service: _service),
            const SizedBox(height: 10),
            Expanded(
              child: ScannerVisualizer(
                rawSamples: _rawSamples,
                currentValue: _currentValue,
                transportLabel: _service.statusSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HybridTransportBar extends StatefulWidget {
  final HybridConnectionService service;

  const HybridTransportBar({super.key, required this.service});

  @override
  State<HybridTransportBar> createState() => _HybridTransportBarState();
}

class _HybridTransportBarState extends State<HybridTransportBar> {
  late final TextEditingController _hostController;
  late final TextEditingController _portController;

  @override
  void initState() {
    super.initState();
    _hostController = TextEditingController(text: widget.service.wifiHost);
    _portController =
        TextEditingController(text: widget.service.wifiPort.toString());
  }

  @override
  void dispose() {
    _hostController.dispose();
    _portController.dispose();
    super.dispose();
  }

  Future<void> _openBluetoothPicker() async {
    final devices = await widget.service.getBondedBluetoothDevices();
    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF14181F),
      builder: (ctx) {
        if (devices.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              'لا توجد أجهزة بلوتوث مقترنة. قم بإقران HC-05 من إعدادات الهاتف أولاً.',
              style: TextStyle(color: Colors.white70),
            ),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          itemCount: devices.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.white12),
          itemBuilder: (_, index) {
            final d = devices[index];
            return ListTile(
              leading: const Icon(Icons.bluetooth),
              title: Text(d.name ?? 'جهاز بلوتوث'),
              subtitle: Text(d.address),
              onTap: () async {
                Navigator.of(ctx).pop();
                final ok = await widget.service.connectBluetooth(d);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? 'تم الاتصال بـ ${d.name ?? d.address}'
                          : 'تعذر الاتصال بـ ${d.name ?? d.address}',
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final s = widget.service;
        final isWifiConnected = s.wifiStatus == LinkStatus.connected;
        final isBtConnected = s.bluetoothStatus == LinkStatus.connected;

        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF14181F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<TransportMode>(
                segments: const [
                  ButtonSegment(
                    value: TransportMode.hybrid,
                    label: Text('Hybrid', softWrap: false, maxLines: 1),
                  ),
                  ButtonSegment(
                    value: TransportMode.bluetoothOnly,
                    label: Text('BT', softWrap: false, maxLines: 1),
                  ),
                  ButtonSegment(
                    value: TransportMode.wifiOnly,
                    label: Text('Wi-Fi', softWrap: false, maxLines: 1),
                  ),
                ],
                selected: {s.mode},
                onSelectionChanged: (v) => s.setMode(v.first),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.statusSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: isBtConnected
                        ? () => s.disconnectBluetooth()
                        : _openBluetoothPicker,
                    icon: Icon(
                      isBtConnected
                          ? Icons.bluetooth_connected
                          : Icons.bluetooth_searching,
                      size: 18,
                    ),
                    label: Text(isBtConnected ? 'قطع BT' : 'ربط HC-05'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _hostController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'Wi-Fi IP',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _portController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        isDense: true,
                        labelText: 'Port',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton(
                    onPressed: () {
                      if (isWifiConnected) {
                        s.disconnectWifi();
                      } else {
                        final port = int.tryParse(_portController.text) ?? 8080;
                        s.connectWifi(host: _hostController.text, port: port);
                      }
                    },
                    child: Text(isWifiConnected ? 'قطع' : 'ربط'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => s.sendCommand('START'),
                      child: const Text('START'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => s.sendCommand('STOP'),
                      child: const Text('STOP'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class ScannerVisualizer extends StatefulWidget {
  final List<double> rawSamples;
  final double currentValue;
  final String transportLabel;

  const ScannerVisualizer({
    super.key,
    required this.rawSamples,
    required this.currentValue,
    this.transportLabel = 'BT / Wi-Fi',
  });

  @override
  State<ScannerVisualizer> createState() => _ScannerVisualizerState();
}

class _ScannerVisualizerState extends State<ScannerVisualizer> {
  ScanDisplayMode _mode = ScanDisplayMode.lineAndArea;
  double _baseline = 0.0;
  bool _calibrated = false;
  double _scaleSpan = 100.0;

  void _calibrateZero() {
    if (widget.rawSamples.isEmpty) {
      setState(() {
        _baseline = widget.currentValue;
        _calibrated = true;
      });
      return;
    }
    final tail = widget.rawSamples.sublist(
      math.max(0, widget.rawSamples.length - 12),
    );
    final avg = tail.reduce((a, b) => a + b) / tail.length;
    setState(() {
      _baseline = avg;
      _calibrated = true;
    });
  }

  List<double> _smoothedSamples(List<double> input, {int window = 6}) {
    if (input.isEmpty) return [];
    final out = <double>[];
    for (int i = 0; i < input.length; i++) {
      final start = math.max(0, i - window + 1);
      final slice = input.sublist(start, i + 1);
      final mean = slice.reduce((a, b) => a + b) / slice.length;
      out.add(mean - _baseline);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final smoothed = _smoothedSamples(widget.rawSamples, window: 6);
    final delta = widget.currentValue - _baseline;
    final minVal = smoothed.isEmpty ? 0.0 : smoothed.reduce(math.min);
    final maxVal = smoothed.isEmpty ? 0.0 : smoothed.reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF14181F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white12),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'الحالية: ${widget.currentValue.toStringAsFixed(2)}  |  Delta: ${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Min: ${minVal.toStringAsFixed(1)}  Max: ${maxVal.toStringAsFixed(1)}  •  ${widget.transportLabel}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: SegmentedButton<ScanDisplayMode>(
                segments: const [
                  ButtonSegment(
                    value: ScanDisplayMode.lineAndArea,
                    label: Text('منحنى ناعم', softWrap: false, maxLines: 1),
                  ),
                  ButtonSegment(
                    value: ScanDisplayMode.heatmap,
                    label: Text('خريطة حرارية', softWrap: false, maxLines: 1),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: _calibrateZero,
              child: Text(_calibrated ? 'إعادة معايرة' : 'معايرة 0'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0D1015),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CustomPaint(
                painter: _ScanPainter(
                  samples: smoothed,
                  mode: _mode,
                  scaleSpan: _scaleSpan,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        Row(
          children: [
            const Text('مدى المقياس:', style: TextStyle(color: Colors.white70)),
            Expanded(
              child: Slider(
                min: 20,
                max: 300,
                value: _scaleSpan,
                onChanged: (v) => setState(() => _scaleSpan = v),
              ),
            ),
            Text(
              '±${_scaleSpan.toInt()}',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ],
    );
  }
}

class _ScanPainter extends CustomPainter {
  final List<double> samples;
  final ScanDisplayMode mode;
  final double scaleSpan;

  _ScanPainter({
    required this.samples,
    required this.mode,
    required this.scaleSpan,
  });

  Color _colorForDelta(double value) {
    final norm = (value / scaleSpan).clamp(-1.0, 1.0);
    if (norm < 0) {
      return Color.lerp(Colors.cyan, Colors.blueAccent, -norm) ?? Colors.blue;
    }
    if (norm < 0.5) {
      return Color.lerp(Colors.teal, Colors.amber, norm * 2) ?? Colors.amber;
    }
    return Color.lerp(Colors.amber, Colors.redAccent, (norm - 0.5) * 2) ??
        Colors.red;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;

    if (mode == ScanDisplayMode.heatmap) {
      _paintHeatmap(canvas, size);
    } else {
      _paintSmoothLine(canvas, size);
    }
  }

  void _paintSmoothLine(Canvas canvas, Size size) {
    final zeroY = size.height * 0.5;
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, zeroY), Offset(size.width, zeroY), gridPaint);

    final count = samples.length;
    final stepX = count > 1 ? size.width / (count - 1) : size.width;

    double mapY(double v) {
      final norm = (v / scaleSpan).clamp(-1.0, 1.0);
      return zeroY - norm * (size.height * 0.42);
    }

    final points = <Offset>[];
    for (int i = 0; i < count; i++) {
      points.add(Offset(i * stepX, mapY(samples[i])));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      linePath.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
    }
    linePath.lineTo(points.last.dx, points.last.dy);

    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, zeroY)
      ..lineTo(points.first.dx, zeroY)
      ..close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.redAccent.withOpacity(0.28),
          Colors.amber.withOpacity(0.08),
          Colors.cyan.withOpacity(0.25),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(areaPath, areaPaint);

    final strokePaint = Paint()
      ..color = _colorForDelta(samples.last)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(linePath, strokePaint);
  }

  void _paintHeatmap(Canvas canvas, Size size) {
    const cols = 24;
    const rows = 12;
    final cellW = size.width / cols;
    final cellH = size.height / rows;

    final needed = cols * rows;
    final start = math.max(0, samples.length - needed);
    final window = samples.sublist(start);

    final paint = Paint();
    for (int i = 0; i < window.length; i++) {
      final row = i ~/ cols;
      final col = i % cols;
      paint.color = _colorForDelta(window[i]).withOpacity(0.9);
      canvas.drawRect(
        Rect.fromLTWH(col * cellW, row * cellH, cellW - 1, cellH - 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ScanPainter oldDelegate) => true;
}
