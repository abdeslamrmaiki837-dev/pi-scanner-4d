  Future<void> _sendCommand(String cmd) async {
    final conn = _conn;
    if (conn == null || !conn.isConnected) return;
    try {
      conn.output.add(utf8.encode('$cmd\n'));
      await conn.output.allSent;
    } catch (_) {}
  }

  Future<void> _triggerScan() async {
    await _sendCommand('SCAN');
    _recordPoint();
  }

  Future<void> _toggleAutoScan(bool enabled) async {
    await _sendCommand(enabled ? 'AUTOSCAN_ON' : 'AUTOSCAN_OFF');
    _toggleAutoPulse(enabled);
  }

  Future<void> _triggerCalibrate() async {
    await _sendCommand('CAL');
    if (!mounted) return;
    setState(() {
      _baseline = _lastReading;
      _lastRawLine = 'تمت المعايرة عند ${_baseline.toStringAsFixed(2)}';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت معايرة نقطة الأساس للجهاز')),
    );
  }
