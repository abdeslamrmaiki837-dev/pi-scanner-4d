import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:path_provider/path_provider.dart';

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
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A1116),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF101B22)),
      ),
      home: const ScannerHub(),
    );
  }
}

class ScannerHub extends StatefulWidget {
  const ScannerHub({super.key});

  @override
  State<ScannerHub> createState() => _ScannerHubState();
}

class _ScannerHubState extends State<ScannerHub> {
  BluetoothConnection? _conn;
  StreamSubscription<Uint8List>? _sub;
  List<BluetoothDevice> _devices = [];
  BluetoothDevice? _selectedDevice;
  bool _connecting = false;
  String _rxBuffer = '';
  String _lastRawLine = 'Waiting for data';

  double _lastReading = 0.0;
  double _baseline = 0.0;
  double _threshold = 0.0;
  bool _smoothFilter = true;
  final List<double> _liveStream = [];

  int _cols = 5;
  int _rows = 20;
  double _spacing = 0.3;
  bool _zigzag = true;
  bool _showNumbers = true;
  bool _colorScale = true;
  bool _smooth3D = true;
  bool _autoPulse = false;
  bool _onePulseMode = true;
  Timer? _autoTimer;

  final List<double> _gridSamples = [];
  final List<String> _savedFiles = [];

  bool get _isConnected => _conn != null && _conn!.isConnected;

  @override
  void initState() {
    super.initState();
    _loadDevices();
    _refreshSavedFiles();
  }

  Future<void> _loadDevices() async {
    try {
      final list = await FlutterBluetoothSerial.instance.getBondedDevices();
      if (!mounted) return;
      setState(() {
        _devices = list;
        if (_selectedDevice == null && list.isNotEmpty) {
          _selectedDevice = list.firstWhere(
            (d) =>
                (d.name ?? '').toUpperCase().contains('HC-05') ||
                (d.name ?? '').toUpperCase().contains('GER'),
            orElse: () => list.first,
          );
        }
      });
    } catch (_) {}
  }

  Future<void> _connectDevice(BluetoothDevice device) async {
    await _disconnectDevice(silent: true);
    setState(() {
      _connecting = true;
      _selectedDevice = device;
    });
    try {
      final conn = await BluetoothConnection.toAddress(device.address);
      if (!mounted) {
        conn.dispose();
        return;
      }
      setState(() {
        _conn = conn;
        _connecting = false;
      });
      _sub = conn.input?.listen(
        (Uint8List data) {
          _rxBuffer += utf8.decode(data, allowMalformed: true);
          while (_rxBuffer.contains('\n')) {
            final idx = _rxBuffer.indexOf('\n');
            final line = _rxBuffer.substring(0, idx).trim();
            _rxBuffer = _rxBuffer.substring(idx + 1);
            if (line.isNotEmpty) _handleIncomingLine(line);
          }
        },
        onDone: () {
          if (mounted) setState(() => _conn = null);
        },
        onError: (_) {
          if (mounted) setState(() => _conn = null);
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _connecting = false;
          _lastRawLine = 'Connection error: $e';
        });
      }
    }
  }

  Future<void> _disconnectDevice({bool silent = false}) async {
    _stopAutoPulse();
    await _sub?.cancel();
    _sub = null;
    _conn?.dispose();
    _conn = null;
    if (!silent && mounted) setState(() {});
  }

  Future<void> _sendCommand(String cmd) async {
    final conn = _conn;
    if (conn == null || !conn.isConnected) return;
    try {
      conn.output.add(utf8.encode('$cmd\n'));
      await conn.output.allSent;
    } catch (_) {}
  }

  void _handleIncomingLine(String line) {
    final nums = RegExp(r'-?\d+(?:\.\d+)?')
        .allMatches(line)
        .map((m) => double.tryParse(m.group(0)!))
        .whereType<double>()
        .toList();
    if (nums.isEmpty) {
      if (mounted) setState(() => _lastRawLine = line);
      return;
    }

    double val = nums.length >= 3 ? nums[2] : nums.last;
    val -= _baseline;
    if (_smoothFilter && _liveStream.isNotEmpty) {
      val = (_liveStream.last * 0.5) + (val * 0.5);
    }

    if (!mounted) return;
    setState(() {
      _lastRawLine = line;
      _lastReading = val;
      _liveStream.add(val);
      if (_liveStream.length > 200) _liveStream.removeAt(0);
    });
  }

  void _recordPoint() {
    final maxCells = _cols * _rows;
    setState(() {
      if (_gridSamples.length < maxCells) {
        _gridSamples.add(_lastReading);
      } else {
        _gridSamples[_gridSamples.length - 1] = _lastReading;
      }
    });
  }

  Future<void> _triggerScan() async {
    await _sendCommand('SCAN');
    _recordPoint();
  }

  void _toggleAutoPulse(bool enabled) {
    setState(() => _autoPulse = enabled);
    _autoTimer?.cancel();
    if (enabled) {
      _autoTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        if (_gridSamples.length < _cols * _rows) {
          _recordPoint();
        } else {
          _stopAutoPulse();
        }
      });
    }
  }

  Future<void> _toggleAutoScan(bool enabled) async {
    await _sendCommand(enabled ? 'AUTOSCAN_ON' : 'AUTOSCAN_OFF');
    _toggleAutoPulse(enabled);
  }

  Future<void> _triggerCalibrate(BuildContext ctx) async {
    await _sendCommand('CAL');
    if (!mounted) return;
    setState(() {
      _baseline = _lastReading;
      _lastRawLine = 'Calibrated at ${_baseline.toStringAsFixed(2)}';
    });
    ScaffoldMessenger.of(ctx).showSnackBar(
      const SnackBar(content: Text('Baseline calibrated')),
    );
  }

  void _stopAutoPulse() {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (mounted && _autoPulse) setState(() => _autoPulse = false);
  }

  Future<Directory> _scanDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/pi_scanner_4d_scans');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _refreshSavedFiles() async {
    try {
      final dir = await _scanDir();
      final files = dir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.csv'))
          .map((f) => f.path.split('/').last)
          .toList()
        ..sort((a, b) => b.compareTo(a));
      if (mounted) {
        setState(() {
          _savedFiles
            ..clear()
            ..addAll(files);
        });
      }
    } catch (_) {}
  }

  Future<void> _saveCurrentScan() async {
    final dir = await _scanDir();
    final name = 'scan_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${dir.path}/$name');
    final buf = StringBuffer('index,value\n');
    for (int i = 0; i < _gridSamples.length; i++) {
      buf.writeln('$i,${_gridSamples[i]}');
    }
    await file.writeAsString(buf.toString());
    await _refreshSavedFiles();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved: $name')),
    );
  }

  Future<void> _loadScanFile(String fileName) async {
    final dir = await _scanDir();
    final file = File('${dir.path}/$fileName');
    if (!await file.exists()) return;
    final lines = await file.readAsLines();
    final loaded = <double>[];
    for (final line in lines.skip(1)) {
      final parts = line.split(',');
      if (parts.length >= 2) {
        final v = double.tryParse(parts[1].trim());
        if (v != null) loaded.add(v);
      }
    }
    setState(() {
      _gridSamples
        ..clear()
        ..addAll(loaded.take(_cols * _rows));
    });
    _openPage(_GridScanPage(hub: this, initial3D: false));
  }

  void _openPage(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  void dispose() {
    _disconnectDevice(silent: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connLabel = _isConnected
        ? 'Connected: ${_selectedDevice?.name ?? 'HC-05'}'
        : 'Disconnected';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF101C24),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.cyan.withOpacity(0.35)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _openPage(_BluetoothPage(hub: this)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _isConnected
                                ? const Color(0xFF1B4332)
                                : const Color(0xFF3A1C22),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _isConnected
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              connLabel,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: const Color(0xFF153243),
                      child: IconButton(
                        icon: const Icon(Icons.bluetooth, color: Colors.cyanAccent),
                        onPressed: () => _openPage(_BluetoothPage(hub: this)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF176B53),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Text('Free Edition'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                  children: [
                    _HubCard(
                      title: 'Live Scan',
                      icon: Icons.sensors,
                      color: Colors.cyanAccent,
                      bg: const Color(0xFF112A36),
                      onTap: () => _openPage(_LiveScanPage(hub: this)),
                    ),
                    _HubCard(
                      title: '3D Scan',
                      icon: Icons.view_in_ar,
                      color: Colors.cyanAccent,
                      bg: const Color(0xFF112A36),
                      onTap: () => _openPage(_GridScanPage(hub: this, initial3D: true)),
                    ),
                    _HubCard(
                      title: 'Analysis & Filter',
                      icon: Icons.auto_graph,
                      color: Colors.lightBlueAccent,
                      bg: const Color(0xFF122338),
                      onTap: () => _openPage(_FilterPage(hub: this)),
                    ),
                    _HubCard(
                      title: 'Saved Files',
                      icon: Icons.folder_open,
                      color: Colors.amber,
                      bg: const Color(0xFF2B2715),
                      onTap: () => _openPage(_FilesPage(hub: this)),
                    ),
                    _HubCard(
                      title: 'Bluetooth',
                      icon: Icons.bluetooth_searching,
                      color: Colors.blueAccent,
                      bg: const Color(0xFF12213A),
                      onTap: () => _openPage(_BluetoothPage(hub: this)),
                    ),
                    _HubCard(
                      title: 'Settings',
                      icon: Icons.settings,
                      color: Colors.lightBlue,
                      bg: const Color(0xFF122338),
                      onTap: () => _openPage(_SettingsPage(hub: this)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1C232B),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.amber.withOpacity(0.5)),
                    ),
                  ),
                  onPressed: () => _openPage(_GridScanPage(hub: this, initial3D: false)),
                  child: const Text(
                    'OPEN GRID SCAN (PI-SCAN)',
                    style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HubCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _HubCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.55), width: 1.4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2.5),
              ),
              child: Icon(icon, size: 42, color: color),
            ),
            const SizedBox(height: 14),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class _GridScanPage extends StatefulWidget {
  final _ScannerHubState hub;
  final bool initial3D;

  const _GridScanPage({required this.hub, required this.initial3D});

  @override
  State<_GridScanPage> createState() => _GridScanPageState();
}

class _GridScanPageState extends State<_GridScanPage> {
  late bool _surface3D;
  bool _customizeOpen = true;

  @override
  void initState() {
    super.initState();
    _surface3D = widget.initial3D;
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.hub;
    final total = h._cols * h._rows;
    final areaW = (h._cols * h._spacing).toStringAsFixed(1);
    final areaH = (h._rows * h._spacing).toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grid Scan - pi-scan'),
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: h._saveCurrentScan),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              h._stopAutoPulse();
              setState(() => h._gridSamples.clear());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF141B26),
            padding: const EdgeInsets.all(10),
            child: Text(
              'Reading: ${h._lastReading.toStringAsFixed(2)} | Base: ${h._baseline.toStringAsFixed(2)} | Size: ${h._cols} x ${h._rows}\n'
              'Area: ${areaW}m x ${areaH}m | Total: $total cells',
              style: const TextStyle(color: Colors.amber, fontSize: 13),
            ),
          ),
          ListTile(
            dense: true,
            title: const Text('Grid Setup (Cols 1-10 / Rows 1-20)'),
            trailing: Icon(_customizeOpen ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _customizeOpen = !_customizeOpen),
          ),
          if (_customizeOpen)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('Cols: '),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: h._cols > 1 ? () => setState(() => h._cols--) : null,
                      ),
                      Text('${h._cols}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: h._cols < 10 ? () => setState(() => h._cols++) : null,
                      ),
                      const Spacer(),
                      const Text('Rows: '),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: h._rows > 1 ? () => setState(() => h._rows--) : null,
                      ),
                      Text('${h._rows}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: h._rows < 20 ? () => setState(() => h._rows++) : null,
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text('Spacing (m): ${h._spacing.toStringAsFixed(1)}'),
                      Expanded(
                        child: Slider(
                          min: 0.1,
                          max: 2.0,
                          value: h._spacing,
                          onChanged: (v) => setState(() => h._spacing = v),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      FilterChip(
                        label: const Text('Zigzag'),
                        selected: h._zigzag,
                        onSelected: (v) => setState(() => h._zigzag = v),
                      ),
                      FilterChip(
                        label: const Text('Cell Numbers'),
                        selected: h._showNumbers,
                        onSelected: (v) => setState(() => h._showNumbers = v),
                      ),
                      FilterChip(
                        label: const Text('Color Scale'),
                        selected: h._colorScale,
                        onSelected: (v) => setState(() => h._colorScale = v),
                      ),
                      FilterChip(
                        label: const Text('3D Smooth'),
                        selected: h._smooth3D,
                        onSelected: (v) => setState(() => h._smooth3D = v),
                      ),
                      FilterChip(
                        label: const Text('Auto Pulse'),
                        selected: h._autoPulse,
                        onSelected: (v) {
                          h._toggleAutoPulse(v);
                          setState(() {});
                        },
                      ),
                      FilterChip(
                        label: const Text('One Pulse'),
                        selected: h._onePulseMode,
                        onSelected: (v) => setState(() => h._onePulseMode = v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Grid Map'),
                  selected: !_surface3D,
                  onSelected: (_) => setState(() => _surface3D = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('3D Surface'),
                  selected: _surface3D,
                  onSelected: (_) => setState(() => _surface3D = true),
                ),
                const Spacer(),
                Text('Point ${h._gridSamples.length} / $total'),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white24),
              ),
              child: CustomPaint(
                painter: _GridPainter(
                  samples: h._gridSamples,
                  cols: h._cols,
                  rows: h._rows,
                  zigzag: h._zigzag,
                  showNumbers: h._showNumbers,
                  colorScale: h._colorScale,
                  surface3D: _surface3D,
                  smooth3D: h._smooth3D,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await h._triggerScan();
                          if (mounted) setState(() {});
                        },
                        icon: const Icon(Icons.radar),
                        label: const Text('Scan'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              h._autoPulse ? Colors.teal : const Color(0xFF1F2D3D),
                        ),
                        onPressed: () async {
                          await h._toggleAutoScan(!h._autoPulse);
                          if (mounted) setState(() {});
                        },
                        icon: Icon(h._autoPulse ? Icons.stop : Icons.autorenew),
                        label: Text(h._autoPulse ? 'Stop Auto' : 'Auto Scan'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await h._triggerCalibrate(context);
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(Icons.tune),
                    label: const Text('Calibrate'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveScanPage extends StatelessWidget {
  final _ScannerHubState hub;
  const _LiveScanPage({required this.hub});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Scan')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text('Reading: ${hub._lastReading.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 22, color: Colors.cyanAccent)),
            const SizedBox(height: 6),
            Text('Raw: ${hub._lastRawLine}',
                style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: Border.all(color: Colors.cyanAccent.withOpacity(0.4)),
                ),
                child: CustomPaint(
                  painter: _WavePainter(hub._liveStream),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPage extends StatefulWidget {
  final _ScannerHubState hub;
  const _FilterPage({required this.hub});

  @override
  State<_FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<_FilterPage> {
  @override
  Widget build(BuildContext context) {
    final h = widget.hub;
    return Scaffold(
      appBar: AppBar(title: const Text('Analysis & Filter')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              title: const Text('Smoothing Filter'),
              value: h._smoothFilter,
              onChanged: (v) => setState(() => h._smoothFilter = v),
            ),
            Text('Baseline Offset: ${h._baseline.toStringAsFixed(2)}'),
            Slider(
              min: -500,
              max: 500,
              value: h._baseline,
              onChanged: (v) => setState(() => h._baseline = v),
            ),
            Text('Threshold: ${h._threshold.toStringAsFixed(2)}'),
            Slider(
              min: 0,
              max: 500,
              value: h._threshold,
              onChanged: (v) => setState(() => h._threshold = v),
            ),
            ElevatedButton(
              onPressed: () => setState(() => h._baseline = h._lastReading),
              child: const Text('Zero Baseline to Current'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilesPage extends StatelessWidget {
  final _ScannerHubState hub;
  const _FilesPage({required this.hub});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Files'),
        actions: [
          IconButton(icon: const Icon(Icons.save_alt), onPressed: hub._saveCurrentScan),
        ],
      ),
      body: hub._savedFiles.isEmpty
          ? const Center(child: Text('No saved scans yet'))
          : ListView.builder(
              itemCount: hub._savedFiles.length,
              itemBuilder: (ctx, i) {
                final name = hub._savedFiles[i];
                return ListTile(
                  leading: const Icon(Icons.insert_drive_file, color: Colors.amber),
                  title: Text(name),
                  onTap: () => hub._loadScanFile(name),
                );
              },
            ),
    );
  }
}

class _BluetoothPage extends StatefulWidget {
  final _ScannerHubState hub;
  const _BluetoothPage({required this.hub});

  @override
  State<_BluetoothPage> createState() => _BluetoothPageState();
}

class _BluetoothPageState extends State<_BluetoothPage> {
  @override
  Widget build(BuildContext context) {
    final h = widget.hub;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bluetooth (HC-05 / SPP)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await h._loadDevices();
              setState(() {});
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Pair HC-05 in Android Bluetooth settings first (1234 or 0000), then select it.',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: h._devices.length,
              itemBuilder: (ctx, i) {
                final d = h._devices[i];
                final active = h._selectedDevice?.address == d.address && h._isConnected;
                return ListTile(
                  title: Text(d.name ?? 'Bluetooth Device'),
                  subtitle: Text(d.address),
                  trailing: active
                      ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                      : const Icon(Icons.link),
                  onTap: h._connecting
                      ? null
                      : () async {
                          await h._connectDevice(d);
                          if (mounted) setState(() {});
                        },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: h._isConnected
                    ? () async {
                        await h._disconnectDevice();
                        if (mounted) setState(() {});
                      }
                    : null,
                child: const Text('Disconnect'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsPage extends StatelessWidget {
  final _ScannerHubState hub;
  const _SettingsPage({required this.hub});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Protocol: Bluetooth Classic (SPP / HC-05)'),
          const SizedBox(height: 12),
          const Text('Format: S1,S2,DIFF\\n or single value'),
          const SizedBox(height: 12),
          ListTile(
            title: const Text('Reset Grid Samples'),
            trailing: const Icon(Icons.restore),
            onTap: () => hub._gridSamples.clear(),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final List<double> samples;
  final int cols;
  final int rows;
  final bool zigzag;
  final bool showNumbers;
  final bool colorScale;
  final bool surface3D;
  final bool smooth3D;

  _GridPainter({
    required this.samples,
    required this.cols,
    required this.rows,
    required this.zigzag,
    required this.showNumbers,
    required this.colorScale,
    required this.surface3D,
    required this.smooth3D,
  });

  Color _heat(double t) {
    final c = t.clamp(0.0, 1.0);
    if (c < 0.25) return Color.lerp(Colors.blue, Colors.cyan, c / 0.25)!;
    if (c < 0.5) return Color.lerp(Colors.cyan, Colors.green, (c - 0.25) / 0.25)!;
    if (c < 0.75) return Color.lerp(Colors.green, Colors.yellow, (c - 0.5) / 0.25)!;
    return Color.lerp(Colors.yellow, Colors.red, (c - 0.75) / 0.25)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (cols <= 0 || rows <= 0) return;
    double minV = 0, maxV = 1;
    if (samples.isNotEmpty) {
      minV = samples.reduce(math.min);
      maxV = samples.reduce(math.max);
      if ((maxV - minV).abs() < 1e-6) maxV = minV + 1;
    }

    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final border = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final effCol = (zigzag && r.isOdd) ? (cols - 1 - c) : c;
        final idx = r * cols + effCol;
        final rect = Rect.fromLTWH(c * cellW, r * cellH, cellW, cellH);

        if (idx < samples.length) {
          final norm = ((samples[idx] - minV) / (maxV - minV)).clamp(0.0, 1.0);
          final col = colorScale ? _heat(norm) : Colors.amber;
          canvas.drawRect(rect, Paint()..color = col.withOpacity(0.85));

          if (surface3D) {
            final lift = norm * math.min(cellW, cellH) * (smooth3D ? 0.55 : 0.8);
            canvas.drawRect(rect.translate(0, -lift), Paint()..color = col);
          }
        }
        canvas.drawRect(rect, border);

        if (showNumbers && cellW > 22 && cellH > 14) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${idx + 1}',
              style: const TextStyle(color: Colors.white70, fontSize: 9),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(rect.left + 2, rect.top + 2));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => true;
}

class _WavePainter extends CustomPainter {
  final List<double> data;
  _WavePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;
    final minV = data.reduce(math.min);
    final maxV = data.reduce(math.max);
    final span = (maxV - minV).abs() < 1e-6 ? 1.0 : (maxV - minV);

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - (((data[i] - minV) / span) * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.cyanAccent
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}
