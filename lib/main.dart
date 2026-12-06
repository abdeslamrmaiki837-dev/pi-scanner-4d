import 'dart:async';
import 'dart:convert';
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
      title: 'PI 4D Scanner',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.teal,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: const ScannerHomePage(),
    );
  }
}

class ScannerHomePage extends StatefulWidget {
  const ScannerHomePage({super.key});

  @override
  State<ScannerHomePage> createState() => _ScannerHomePageState();
}

class _ScannerHomePageState extends State<ScannerHomePage> {
  BluetoothConnection? _connection;
  bool _isConnecting = false;
  bool get _isConnected => _connection != null && _connection!.isConnected;

  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;

  String _buffer = '';
  final List<double> _readings = [];
  double _lastValue = 0.0;

  @override
  void initState() {
    super.initState();
    _loadBondedDevices();
  }

  Future<void> _loadBondedDevices() async {
    try {
      final list = await FlutterBluetoothSerial.instance.getBondedDevices();
      if (mounted) {
        setState(() {
          _devices = list;
          if (_devices.isNotEmpty && _selectedDevice == null) {
            _selectedDevice = _devices.first;
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _connect() async {
    if (_selectedDevice == null) return;
    setState(() => _isConnecting = true);

    try {
      final conn = await BluetoothConnection.toAddress(_selectedDevice!.address);
      if (!mounted) return;
      setState(() {
        _connection = conn;
        _isConnecting = false;
      });

      conn.input!.listen((Uint8List data) {
        _buffer += ascii.decode(data, allowInvalid: true);
        while (_buffer.contains('\n')) {
          final idx = _buffer.indexOf('\n');
          final line = _buffer.substring(0, idx).trim();
          _buffer = _buffer.substring(idx + 1);
          _processReading(line);
        }
      }).onDone(() {
        if (mounted) {
          setState(() => _connection = null);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isConnecting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل الاتصال: $e')),
      );
    }
  }

  Future<void> _disconnect() async {
    await _connection?.close();
    if (mounted) {
      setState(() => _connection = null);
    }
  }

  void _processReading(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.-]'), '');
    final val = double.tryParse(cleaned);
    if (val != null && mounted) {
      setState(() {
        _lastValue = val;
        _readings.add(val);
        if (_readings.length > 120) {
          _readings.removeAt(0);
        }
      });
    }
  }

  void _clearScan() {
    setState(() {
      _readings.clear();
      _lastValue = 0.0;
    });
  }

  @override
  void dispose() {
    _connection?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PI 4D Ground Scanner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBondedDevices,
            tooltip: 'تحديث أجهزة البلوتوث',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearScan,
            tooltip: 'مسح القراءات',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<BluetoothDevice>(
                    value: _selectedDevice,
                    decoration: const InputDecoration(
                      labelText: 'جهاز البلوتوث (Arduino / HC-05)',
                      border: OutlineInputBorder(),
                    ),
                    items: _devices.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text('${d.name ?? "Unknown"} (${d.address})'),
                      );
                    }).toList(),
                    onChanged: _isConnected
                        ? null
                        : (val) => setState(() => _selectedDevice = val),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isConnecting
                      ? null
                      : (_isConnected ? _disconnect : _connect),
                  child: Text(
                    _isConnecting
                        ? 'جارٍ...'
                        : (_isConnected ? 'قطع' : 'اتصال'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'قراءة الإشارة الحالية:',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      _lastValue.toStringAsFixed(2),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.tealAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white24),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomPaint(
                  painter: Scanner4DPainter(_readings),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Scanner4DPainter extends CustomPainter {
  final List<double> values;
  Scanner4DPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    double minV = values.reduce((a, b) => a < b ? a : b);
    double maxV = values.reduce((a, b) => a > b ? a : b);
    if ((maxV - minV).abs() < 0.001) {
      maxV = minV + 1.0;
    }

    final barWidth = size.width / values.length;

    for (int i = 0; i < values.length; i++) {
      final norm = ((values[i] - minV) / (maxV - minV)).clamp(0.0, 1.0);
      final color = Color.lerp(Colors.blue, Colors.red, norm) ?? Colors.teal;
      final paint = Paint()..color = color;

      final barHeight = (norm * (size.height - 20)).clamp(4.0, size.height - 10);
      final left = i * barWidth;
      final top = size.height - barHeight;

      canvas.drawRect(
        Rect.fromLTWH(left, top, (barWidth - 1).clamp(1.0, barWidth), barHeight),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant Scanner4DPainter oldDelegate) => true;
}
