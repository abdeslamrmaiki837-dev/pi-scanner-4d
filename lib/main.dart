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
        scaffoldBackgroundColor: const Color(0xFF0A131C),
      ),
      home: const HomeDashboardScreen(),
    );
  }
}

enum TransportMode { hybrid, bluetoothOnly, wifiOnly }
enum LinkStatus { disconnected, connecting, connected, error }
enum AppLanguage { en, ar, fr, es }

class AppStrings {
  static const Map<AppLanguage, Map<String, String>> _data = {
    AppLanguage.en: {
      'scan3d': '3D Scan',
      'liveScan': 'Live Scan',
      'saved': 'Saved Sessions',
      'filters': 'Filters & Grid',
      'settings': 'Settings',
      'bluetooth': 'Bluetooth',
      'btDisconnected': 'BT: Disconnected',
      'btConnected': 'BT',
      'wifiOk': 'Wi-Fi: OK',
      'wifiOff': 'Wi-Fi: --',
      'language': 'Language',
      'transportMode': 'Transport Mode',
      'wifiIp': 'Wi-Fi IP',
      'port': 'Port',
      'connectWifi': 'Connect Wi-Fi TCP',
      'smoothing': 'Signal Smoothing',
      'scaleSpan': 'Scale Span',
      'gridSize': 'Grid Size',
      'cells': 'cells',
      'zeroCal': 'Zero Calibration',
      'startScan': 'Start Scan',
      'stopSave': 'Stop & Save',
      'start': 'Start',
      'stop': 'Stop',
      'points': 'Points',
      'dragRotate': 'Drag to rotate 360° • Pinch to zoom',
      'noSessions': 'No saved sessions yet.',
      'session': 'Session',
      'noPaired': 'No paired devices found. Pair HC-05 or GER 3D in Android Bluetooth settings first.',
      'connectedTo': 'Connected to',
      'failedConnect': 'Failed to connect',
      'value': 'Value',
      'baseline': 'Baseline',
    },
    AppLanguage.ar: {
      'scan3d': 'المسح ثلاثي الأبعاد',
      'liveScan': 'المسح المباشر',
      'saved': 'الملفات المحفوظة',
      'filters': 'التحليل والشبكة',
      'settings': 'الإعدادات',
      'bluetooth': 'البلوتوث',
      'btDisconnected': 'بلوتوث: غير متصل',
      'btConnected': 'بلوتوث',
      'wifiOk': 'واي فاي: متصل',
      'wifiOff': 'واي فاي: --',
      'language': 'اللغة',
      'transportMode': 'وضع الاتصال',
      'wifiIp': 'عنوان Wi-Fi IP',
      'port': 'المنفذ Port',
      'connectWifi': 'اتصال Wi-Fi TCP',
      'smoothing': 'تنعيم الإشارة',
      'scaleSpan': 'مدى المقياس',
      'gridSize': 'أبعاد الشبكة',
      'cells': 'مربع',
      'zeroCal': 'معايرة الصفر',
      'startScan': 'بدء المسح',
      'stopSave': 'إيقاف وحفظ',
      'start': 'بدء',
      'stop': 'إيقاف',
      'points': 'النقاط',
      'dragRotate': 'اسحب للدوران 360° • قرّب للتكبير',
      'noSessions': 'لا توجد جلسات محفوظة بعد.',
      'session': 'جلسة',
      'noPaired': 'لا توجد أجهزة مقترنة. قم بإقران HC-05 أو GER 3D من إعدادات البلوتوث أولاً.',
      'connectedTo': 'تم الاتصال بـ',
      'failedConnect': 'تعذر الاتصال',
      'value': 'القيمة',
      'baseline': 'الأساس',
    },
    AppLanguage.fr: {
      'scan3d': 'Scan 3D',
      'liveScan': 'Scan direct',
      'saved': 'Sessions enregistrées',
      'filters': 'Filtres & Grille',
      'settings': 'Paramètres',
      'bluetooth': 'Bluetooth',
      'btDisconnected': 'BT : Déconnecté',
      'btConnected': 'BT',
      'wifiOk': 'Wi-Fi : OK',
      'wifiOff': 'Wi-Fi : --',
      'language': 'Langue',
      'transportMode': 'Mode de connexion',
      'wifiIp': 'IP Wi-Fi',
      'port': 'Port',
      'connectWifi': 'Connexion Wi-Fi TCP',
      'smoothing': 'Lissage du signal',
      'scaleSpan': 'Échelle',
      'gridSize': 'Taille de grille',
      'cells': 'cellules',
      'zeroCal': 'Calibration zéro',
      'startScan': 'Démarrer scan',
      'stopSave': 'Arrêter & Sauver',
      'start': 'Démarrer',
      'stop': 'Arrêter',
      'points': 'Points',
      'dragRotate': 'Glisser 360° • Pincer pour zoomer',
      'noSessions': 'Aucune session enregistrée.',
      'session': 'Session',
      'noPaired': 'Aucun appareil appairé. Associez HC-05 ou GER 3D dans les paramètres Bluetooth.',
      'connectedTo': 'Connecté à',
      'failedConnect': 'Échec de connexion',
      'value': 'Valeur',
      'baseline': 'Base',
    },
    AppLanguage.es: {
      'scan3d': 'Escaneo 3D',
      'liveScan': 'Escaneo en vivo',
      'saved': 'Sesiones guardadas',
      'filters': 'Filtros y Cuadrícula',
      'settings': 'Ajustes',
      'bluetooth': 'Bluetooth',
      'btDisconnected': 'BT: Desconectado',
      'btConnected': 'BT',
      'wifiOk': 'Wi-Fi: OK',
      'wifiOff': 'Wi-Fi: --',
      'language': 'Idioma',
      'transportMode': 'Modo de conexión',
      'wifiIp': 'IP Wi-Fi',
      'port': 'Puerto',
      'connectWifi': 'Conectar Wi-Fi TCP',
      'smoothing': 'Suavizado de señal',
      'scaleSpan': 'Rango de escala',
      'gridSize': 'Tamaño de cuadrícula',
      'cells': 'celdas',
      'zeroCal': 'Calibración cero',
      'startScan': 'Iniciar escaneo',
      'stopSave': 'Detener y guardar',
      'start': 'Iniciar',
      'stop': 'Detener',
      'points': 'Puntos',
      'dragRotate': 'Arrastra 360° • Pellizca para zoom',
      'noSessions': 'Sin sesiones guardadas.',
      'session': 'Sesión',
      'noPaired': 'No hay dispositivos emparejados. Empareja HC-05 o GER 3D en Ajustes Bluetooth.',
      'connectedTo': 'Conectado a',
      'failedConnect': 'Error de conexión',
      'value': 'Valor',
      'baseline': 'Base',
    },
  };

  static String get(AppLanguage lang, String key) {
    return _data[lang]?[key] ?? _data[AppLanguage.en]![key] ?? key;
  }

  static String label(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.ar:
        return 'العربية';
      case AppLanguage.fr:
        return 'Français';
      case AppLanguage.es:
        return 'Español';
      case AppLanguage.en:
        return 'English';
    }
  }
}

class ScanSession {
  final String id;
  final DateTime createdAt;
  final int rows;
  final int cols;
  final List<double> grid;

  ScanSession({
    required this.id,
    required this.createdAt,
    required this.rows,
    required this.cols,
    required this.grid,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'rows': rows,
        'cols': cols,
        'grid': grid,
      };

  factory ScanSession.fromJson(Map<String, dynamic> json) {
    return ScanSession(
      id: json['id'] as String? ?? 'scan',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      rows: json['rows'] as int? ?? 5,
      cols: json['cols'] as int? ?? 5,
      grid: ((json['grid'] as List?) ?? [])
          .map((e) => (e as num).toDouble())
          .toList(),
    );
  }
}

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

  String statusSummary(AppLanguage lang) {
    final bt = bluetoothStatus == LinkStatus.connected
        ? '${AppStrings.get(lang, 'btConnected')}: $bluetoothDeviceLabel'
        : AppStrings.get(lang, 'btDisconnected');
    final wf = wifiStatus == LinkStatus.connected
        ? AppStrings.get(lang, 'wifiOk')
        : AppStrings.get(lang, 'wifiOff');
    return '$bt  •  $wf';
  }

  void setMode(TransportMode newMode) {
    mode = newMode;
    notifyListeners();
  }

  Future<List<BluetoothDevice>> getBondedDevices() async {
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

    if (mode != TransportMode.wifiOnly &&
        bluetoothStatus == LinkStatus.connected &&
        _btConnection != null &&
        _btConnection!.isConnected) {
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

class ScannerController extends ChangeNotifier {
  final HybridConnectionService service = HybridConnectionService();

  AppLanguage language = AppLanguage.ar;
  int gridRows = 5;
  int gridCols = 5;
  double baseline = 0;
  double scaleSpan = 100;
  bool smoothingEnabled = true;
  bool isScanning = false;

  final List<double> liveSeries = [];
  final List<double> gridValues = List<double>.filled(25, 0);
  final List<ScanSession> savedSessions = [];

  StreamSubscription<double>? _sub;
  Timer? _simTimer;
  final math.Random _rng = math.Random();
  int _cursor = 0;

  ScannerController() {
    _sub = service.samplesStream.listen(_onSample);
    _loadSessions();
  }

  String tr(String key) => AppStrings.get(language, key);

  TextDirection get textDirection =>
      language == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr;

  void setLanguage(AppLanguage lang) {
    language = lang;
    notifyListeners();
  }

  int get totalCells => gridRows * gridCols;

  void _onSample(double raw) {
    final calibrated = raw - baseline;
    final val = smoothingEnabled && liveSeries.isNotEmpty
        ? (liveSeries.last * 0.45 + calibrated * 0.55)
        : calibrated;

    liveSeries.add(val);
    if (liveSeries.length > 240) liveSeries.removeAt(0);

    if (isScanning) {
      if (gridValues.length != totalCells) {
        gridValues
          ..clear()
          ..addAll(List<double>.filled(totalCells, 0));
      }
      gridValues[_cursor % totalCells] = calibrated;
      _cursor++;
      if (_cursor >= totalCells) {
        stopScan(autoSave: true);
      }
    }
    notifyListeners();
  }

  Future<void> startScan({bool simulateIfDisconnected = true}) async {
    _cursor = 0;
    gridValues
      ..clear()
      ..addAll(List<double>.filled(totalCells, 0));
    isScanning = true;
    await service.sendCommand('START');
    notifyListeners();

    final hasLiveLink = service.bluetoothStatus == LinkStatus.connected ||
        service.wifiStatus == LinkStatus.connected;

    _simTimer?.cancel();
    if (!hasLiveLink && simulateIfDisconnected) {
      _simTimer = Timer.periodic(const Duration(milliseconds: 220), (_) {
        if (!isScanning) return;
        final r = _cursor ~/ gridCols;
        final c = _cursor % gridCols;
        final distCenter = math.sqrt(
          math.pow(r - gridRows / 2, 2) + math.pow(c - gridCols / 2, 2),
        );
        final peak = math.max(0.0, 52.0 - distCenter * 18.0);
        final noise = (_rng.nextDouble() - 0.5) * 10.0;
        _onSample(peak + noise + baseline);
      });
    }
  }

  Future<void> stopScan({bool autoSave = false}) async {
    _simTimer?.cancel();
    isScanning = false;
    await service.sendCommand('STOP');
    if (autoSave) {
      await saveCurrentSession();
    }
    notifyListeners();
  }

  void resetGrid() {
    _cursor = 0;
    gridValues
      ..clear()
      ..addAll(List<double>.filled(totalCells, 0));
    liveSeries.clear();
    notifyListeners();
  }

  void setGridSize(int size) {
    final clamped = size.clamp(1, 10);
    gridRows = clamped;
    gridCols = clamped;
    resetGrid();
  }

  void calibrateZero() {
    if (liveSeries.isNotEmpty) {
      baseline += liveSeries.last;
    }
    notifyListeners();
  }

  Future<File> _sessionsFile() async {
    return File('${Directory.systemTemp.path}/pi_scanner_4d_sessions.json');
  }

  Future<void> _loadSessions() async {
    try {
      final file = await _sessionsFile();
      if (!await file.exists()) return;
      final list = jsonDecode(await file.readAsString()) as List;
      savedSessions
        ..clear()
        ..addAll(
          list.map((e) => ScanSession.fromJson(e as Map<String, dynamic>)),
        );
      notifyListeners();
    } catch (_) {}
  }

  Future<void> saveCurrentSession() async {
    final session = ScanSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      createdAt: DateTime.now(),
      rows: gridRows,
      cols: gridCols,
      grid: List<double>.from(gridValues),
    );
    savedSessions.insert(0, session);
    try {
      final file = await _sessionsFile();
      await file.writeAsString(
        jsonEncode(savedSessions.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
    notifyListeners();
  }

  void loadSession(ScanSession session) {
    gridRows = session.rows.clamp(1, 10);
    gridCols = session.cols.clamp(1, 10);
    gridValues
      ..clear()
      ..addAll(session.grid);
    _cursor = session.grid.length;
    notifyListeners();
  }

  @override
  void dispose() {
    _simTimer?.cancel();
    _sub?.cancel();
    service.dispose();
    super.dispose();
  }
}

Color scannerHeatColor(double value, double span) {
  final t = ((value + span) / (2 * span)).clamp(0.0, 1.0);
  if (t < 0.25) {
    return Color.lerp(const Color(0xFF0A1F66), const Color(0xFF00B4D8), t * 4)!;
  }
  if (t < 0.5) {
    return Color.lerp(
        const Color(0xFF00B4D8), const Color(0xFF16DB65), (t - 0.25) * 4)!;
  }
  if (t < 0.78) {
    return Color.lerp(
        const Color(0xFF16DB65), const Color(0xFFFFBE0B), (t - 0.5) / 0.28)!;
  }
  return Color.lerp(
      const Color(0xFFFFBE0B), const Color(0xFFD62828), (t - 0.78) / 0.22)!;
}

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final ScannerController _ctrl = ScannerController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _openBluetoothSheet() async {
    final devices = await _ctrl.service.getBondedDevices();
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF122230),
      builder: (ctx) {
        if (devices.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text(_ctrl.tr('noPaired')),
          );
        }
        return ListView.separated(
          shrinkWrap: true,
          itemCount: devices.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final d = devices[i];
            return ListTile(
              leading: const Icon(Icons.bluetooth, color: Colors.cyanAccent),
              title: Text(d.name ?? 'Bluetooth Device'),
              subtitle: Text(d.address),
              onTap: () async {
                Navigator.pop(ctx);
                final ok = await _ctrl.service.connectBluetooth(d);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok
                          ? '${_ctrl.tr('connectedTo')} ${d.name ?? d.address}'
                          : _ctrl.tr('failedConnect'),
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
      animation: Listenable.merge([_ctrl, _ctrl.service]),
      builder: (context, _) {
        final connected = _ctrl.service.bluetoothStatus == LinkStatus.connected ||
            _ctrl.service.wifiStatus == LinkStatus.connected;

        final tiles = [
          _MenuTileData(
            title: _ctrl.tr('scan3d'),
            icon: Icons.view_in_ar,
            accent: const Color(0xFF00D4FF),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => Scan3DScreen(ctrl: _ctrl)),
            ),
          ),
          _MenuTileData(
            title: _ctrl.tr('liveScan'),
            icon: Icons.show_chart,
            accent: const Color(0xFF16DB65),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LiveScanScreen(ctrl: _ctrl)),
            ),
          ),
          _MenuTileData(
            title: _ctrl.tr('saved'),
            icon: Icons.folder_copy,
            accent: const Color(0xFFFFBE0B),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SavedSessionsScreen(ctrl: _ctrl)),
            ),
          ),
          _MenuTileData(
            title: _ctrl.tr('filters'),
            icon: Icons.tune,
            accent: const Color(0xFF4CC9F0),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FilterAnalysisScreen(ctrl: _ctrl),
              ),
            ),
          ),
          _MenuTileData(
            title: _ctrl.tr('settings'),
            icon: Icons.settings,
            accent: const Color(0xFF90E0EF),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen(ctrl: _ctrl)),
            ),
          ),
          _MenuTileData(
            title: _ctrl.tr('bluetooth'),
            icon: Icons.bluetooth_searching,
            accent: const Color(0xFF3A86FF),
            onTap: _openBluetoothSheet,
          ),
        ];

        return Directionality(
          textDirection: _ctrl.textDirection,
          child: Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF142737),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF159A74),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'PI 4D PRO',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: connected
                                ? () {
                                    _ctrl.service.disconnectBluetooth();
                                    _ctrl.service.disconnectWifi();
                                  }
                                : _openBluetoothSheet,
                            icon: const Icon(Icons.bluetooth),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: _openBluetoothSheet,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: connected
                                      ? const Color(0xFF14452F)
                                      : const Color(0xFF5A1D24),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: connected
                                        ? Colors.greenAccent.withOpacity(0.5)
                                        : Colors.redAccent.withOpacity(0.6),
                                  ),
                                ),
                                child: Text(
                                  _ctrl.service.statusSummary(_ctrl.language),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: GridView.builder(
                        itemCount: tiles.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.92,
                        ),
                        itemBuilder: (_, i) {
                          final t = tiles[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: t.onTap,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    t.accent.withOpacity(0.24),
                                    const Color(0xFF11202D),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: t.accent.withOpacity(0.45),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(18),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: t.accent,
                                        width: 2.5,
                                      ),
                                      color: Colors.black.withOpacity(0.25),
                                    ),
                                    child:
                                        Icon(t.icon, size: 42, color: t.accent),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    t.title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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

class _MenuTileData {
  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  _MenuTileData({
    required this.title,
    required this.icon,
    required this.accent,
    required this.onTap,
  });
}

class Scan3DScreen extends StatefulWidget {
  final ScannerController ctrl;
  const Scan3DScreen({super.key, required this.ctrl});

  @override
  State<Scan3DScreen> createState() => _Scan3DScreenState();
}

class _Scan3DScreenState extends State<Scan3DScreen> {
  double _rotX = 1.05;
  double _rotZ = 0.65;
  double _zoom = 1.0;
  bool _showGridValues = true;
  bool _showQuadFrame = true;

  void _resetView() {
    setState(() {
      _rotX = 1.05;
      _rotZ = 0.65;
      _zoom = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        final filledCount = c.gridValues.where((v) => v != 0).length;
        return Directionality(
          textDirection: c.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Text('${c.tr('scan3d')} (${c.gridRows}×${c.gridCols})'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.tune),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FilterAnalysisScreen(ctrl: c),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _resetView,
                ),
                IconButton(
                  icon: Icon(
                    Icons.grid_on,
                    color: _showGridValues ? Colors.cyanAccent : null,
                  ),
                  onPressed: () =>
                      setState(() => _showGridValues = !_showGridValues),
                ),
                IconButton(
                  icon: Icon(
                    Icons.view_in_ar,
                    color: _showQuadFrame ? Colors.cyanAccent : null,
                  ),
                  onPressed: () =>
                      setState(() => _showQuadFrame = !_showQuadFrame),
                ),
              ],
            ),
            body: Column(
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${c.tr('points')}: $filledCount / ${c.totalCells}'),
                      Text(c.tr('dragRotate')),
                    ],
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onScaleStart: (_) {},
                    onScaleUpdate: (details) {
                      setState(() {
                        _rotZ += details.focalPointDelta.dx * 0.012;
                        _rotX = (_rotX - details.focalPointDelta.dy * 0.012)
                            .clamp(0.25, 1.45);
                        if (details.scale != 1.0) {
                          _zoom = (_zoom * details.scale).clamp(0.65, 2.2);
                        }
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF070C12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: CustomPaint(
                        painter: _Surface3DPainter(
                          values: c.gridValues,
                          rows: c.gridRows,
                          cols: c.gridCols,
                          scaleSpan: c.scaleSpan,
                          rotX: _rotX,
                          rotZ: _rotZ,
                          zoom: _zoom,
                          showValues: _showGridValues,
                          showQuadFrame: _showQuadFrame,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF159A74),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: c.isScanning ? null : () => c.startScan(),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(c.tr('startScan')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFD62828),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: c.isScanning
                              ? () => c.stopScan(autoSave: true)
                              : null,
                          icon: const Icon(Icons.stop),
                          label: Text(c.tr('stopSave')),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Surface3DPainter extends CustomPainter {
  final List<double> values;
  final int rows;
  final int cols;
  final double scaleSpan;
  final double rotX;
  final double rotZ;
  final double zoom;
  final bool showValues;
  final bool showQuadFrame;

  _Surface3DPainter({
    required this.values,
    required this.rows,
    required this.cols,
    required this.scaleSpan,
    required this.rotX,
    required this.rotZ,
    required this.zoom,
    required this.showValues,
    required this.showQuadFrame,
  });

  Offset _project(double x, double y, double z, Size size) {
    final cosZ = math.cos(rotZ);
    final sinZ = math.sin(rotZ);
    final xr = x * cosZ - y * sinZ;
    final yr = x * sinZ + y * cosZ;

    final cosX = math.cos(rotX);
    final sinX = math.sin(rotX);
    final y2 = yr * cosX - z * sinX;
    final z2 = yr * sinX + z * cosX;

    final perspective = 520.0 / (520.0 - z2 * 0.55);
    final baseUnit = rows == 1 && cols == 1 ? 0.55 : 0.145;
    final scale = (size.shortestSide * baseUnit) * zoom * perspective;
    return Offset(
      size.width * 0.5 + xr * scale,
      size.height * 0.54 + y2 * scale,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = (cols - 1) / 2.0;
    final cy = (rows - 1) / 2.0;

    final gridPts = List.generate(rows, (r) {
      return List.generate(cols, (c) {
        final idx = r * cols + c;
        final v = idx < values.length ? values[idx] : 0.0;
        final h = (v / scaleSpan).clamp(-1.5, 1.5) * 1.45;
        return _project(c - cx, r - cy, h, size);
      });
    });

    if (rows == 1 && cols == 1) {
      final v = values.isNotEmpty ? values[0] : 0.0;
      final h = (v / scaleSpan).clamp(-1.5, 1.5) * 1.45;
      final p00 = _project(-0.5, -0.5, h, size);
      final p10 = _project(0.5, -0.5, h, size);
      final p11 = _project(0.5, 0.5, h, size);
      final p01 = _project(-0.5, 0.5, h, size);

      final path = Path()
        ..moveTo(p00.dx, p00.dy)
        ..lineTo(p10.dx, p10.dy)
        ..lineTo(p11.dx, p11.dy)
        ..lineTo(p01.dx, p01.dy)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = scannerHeatColor(v, scaleSpan).withOpacity(0.86)
          ..style = PaintingStyle.fill,
      );
      if (showQuadFrame) {
        canvas.drawPath(
          path,
          Paint()
            ..color = Colors.white.withOpacity(0.45)
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke,
        );
      }
    } else {
      for (int r = 0; r < rows - 1; r++) {
        for (int c = 0; c < cols - 1; c++) {
          final p00 = gridPts[r][c];
          final p10 = gridPts[r][c + 1];
          final p11 = gridPts[r + 1][c + 1];
          final p01 = gridPts[r + 1][c];

          final v00 = values[r * cols + c];
          final v10 = values[r * cols + c + 1];
          final v11 = values[(r + 1) * cols + c + 1];
          final v01 = values[(r + 1) * cols + c];
          final avg = (v00 + v10 + v11 + v01) / 4.0;

          final path = Path()
            ..moveTo(p00.dx, p00.dy)
            ..lineTo(p10.dx, p10.dy)
            ..lineTo(p11.dx, p11.dy)
            ..lineTo(p01.dx, p01.dy)
            ..close();

          canvas.drawPath(
            path,
            Paint()
              ..color = scannerHeatColor(avg, scaleSpan).withOpacity(0.86)
              ..style = PaintingStyle.fill,
          );

          if (showQuadFrame) {
            canvas.drawPath(
              path,
              Paint()
                ..color = Colors.white.withOpacity(0.32)
                ..strokeWidth = 1.0
                ..style = PaintingStyle.stroke,
            );
          }
        }
      }
    }

    if (showValues) {
      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          final idx = r * cols + c;
          final v = idx < values.length ? values[idx] : 0.0;
          final pt = gridPts[r][c];
          final tp = TextPainter(
            text: TextSpan(
              text: v.toStringAsFixed(0),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(blurRadius: 4, color: Colors.black)],
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(
            canvas,
            Offset(pt.dx - tp.width / 2, pt.dy - tp.height / 2),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Surface3DPainter old) => true;
}

class LiveScanScreen extends StatelessWidget {
  final ScannerController ctrl;
  const LiveScanScreen({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final current = ctrl.liveSeries.isEmpty ? 0.0 : ctrl.liveSeries.last;
        return Directionality(
          textDirection: ctrl.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Text(ctrl.tr('liveScan')),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: ctrl.resetGrid,
                ),
              ],
            ),
            body: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Text(
                    '${ctrl.tr('value')}: ${current.toStringAsFixed(2)}  •  ${ctrl.tr('baseline')}: ${ctrl.baseline.toStringAsFixed(1)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C1722),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: CustomPaint(
                        painter: _WavePainter(ctrl.liveSeries, ctrl.scaleSpan),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: ctrl.isScanning ? null : () => ctrl.startScan(),
                          child: Text(ctrl.tr('start')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: ctrl.calibrateZero,
                          child: Text(ctrl.tr('zeroCal')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                          ),
                          onPressed: ctrl.isScanning ? () => ctrl.stopScan() : null,
                          child: Text(ctrl.tr('stop')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  final List<double> series;
  final double span;

  _WavePainter(this.series, this.span);

  @override
  void paint(Canvas canvas, Size size) {
    final midY = size.height * 0.5;
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      Paint()..color = Colors.white24,
    );
    if (series.length < 2) return;

    final path = Path();
    for (int i = 0; i < series.length; i++) {
      final x = i * (size.width / (series.length - 1));
      final norm = (series[i] / span).clamp(-1.0, 1.0);
      final y = midY - norm * (size.height * 0.42);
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
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => true;
}

class FilterAnalysisScreen extends StatelessWidget {
  final ScannerController ctrl;
  const FilterAnalysisScreen({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (context, _) {
        final size = ctrl.gridRows;
        return Directionality(
          textDirection: ctrl.textDirection,
          child: Scaffold(
            appBar: AppBar(title: Text(ctrl.tr('filters'))),
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile(
                    title: Text(ctrl.tr('smoothing')),
                    value: ctrl.smoothingEnabled,
                    onChanged: (v) {
                      ctrl.smoothingEnabled = v;
                      ctrl.notifyListeners();
                    },
                  ),
                  const SizedBox(height: 12),
                  Text('${ctrl.tr('scaleSpan')}: ±${ctrl.scaleSpan.toInt()}'),
                  Slider(
                    min: 20,
                    max: 300,
                    value: ctrl.scaleSpan,
                    onChanged: (v) {
                      ctrl.scaleSpan = v;
                      ctrl.notifyListeners();
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ctrl.tr('gridSize')}: $size×$size (${size * size} ${ctrl.tr('cells')})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: size > 1
                                ? () => ctrl.setGridSize(size - 1)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          IconButton(
                            onPressed: size < 10
                                ? () => ctrl.setGridSize(size + 1)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Slider(
                    min: 1,
                    max: 10,
                    divisions: 9,
                    label: '$size×$size',
                    value: size.toDouble(),
                    onChanged: (v) => ctrl.setGridSize(v.round()),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: ctrl.calibrateZero,
                    child: Text(ctrl.tr('zeroCal')),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SavedSessionsScreen extends StatelessWidget {
  final ScannerController ctrl;
  const SavedSessionsScreen({super.key, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: ctrl.textDirection,
      child: Scaffold(
        appBar: AppBar(title: Text(ctrl.tr('saved'))),
        body: ctrl.savedSessions.isEmpty
            ? Center(child: Text(ctrl.tr('noSessions')))
            : ListView.builder(
                itemCount: ctrl.savedSessions.length,
                itemBuilder: (_, i) {
                  final s = ctrl.savedSessions[i];
                  return ListTile(
                    leading: const Icon(Icons.grid_view, color: Colors.amber),
                    title: Text('${ctrl.tr('session')} ${s.rows}×${s.cols}'),
                    subtitle: Text(s.createdAt.toLocal().toString()),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      ctrl.loadSession(s);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => Scan3DScreen(ctrl: ctrl),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  final ScannerController ctrl;
  const SettingsScreen({super.key, required this.ctrl});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _ipCtrl;
  late final TextEditingController _portCtrl;

  @override
  void initState() {
    super.initState();
    _ipCtrl = TextEditingController(text: widget.ctrl.service.wifiHost);
    _portCtrl =
        TextEditingController(text: widget.ctrl.service.wifiPort.toString());
  }

  @override
  void dispose() {
    _ipCtrl.dispose();
    _portCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.ctrl;
    final svc = c.service;

    return AnimatedBuilder(
      animation: Listenable.merge([c, svc]),
      builder: (context, _) {
        return Directionality(
          textDirection: c.textDirection,
          child: Scaffold(
            appBar: AppBar(title: Text(c.tr('settings'))),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  c.tr('language'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppLanguage.values.map((lang) {
                    final selected = c.language == lang;
                    return ChoiceChip(
                      label: Text(AppStrings.label(lang)),
                      selected: selected,
                      onSelected: (_) => c.setLanguage(lang),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text(
                  c.tr('transportMode'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<TransportMode>(
                  segments: const [
                    ButtonSegment(
                      value: TransportMode.hybrid,
                      label: Text('Hybrid'),
                    ),
                    ButtonSegment(
                      value: TransportMode.bluetoothOnly,
                      label: Text('BT'),
                    ),
                    ButtonSegment(
                      value: TransportMode.wifiOnly,
                      label: Text('Wi-Fi'),
                    ),
                  ],
                  selected: {svc.mode},
                  onSelectionChanged: (v) => svc.setMode(v.first),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _ipCtrl,
                  decoration: InputDecoration(
                    labelText: c.tr('wifiIp'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _portCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: c.tr('port'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    final port = int.tryParse(_portCtrl.text) ?? 8080;
                    svc.connectWifi(host: _ipCtrl.text, port: port);
                  },
                  child: Text(c.tr('connectWifi')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
