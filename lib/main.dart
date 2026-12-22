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
    child: RichText(
      textAlign: TextAlign.center,
      text: const TextSpan(
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          letterSpacing: 1.0,
        ),
        children: [
          TextSpan(
            text: 'PI SCAN 4D ',
            style: TextStyle(color: Colors.amber),
          ),
          TextSpan(
            text: 'M',
            style: TextStyle(color: Colors.red),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(Icons.star, color: Colors.green, size: 17),
          ),
          TextSpan(
            text: 'R',
            style: TextStyle(color: Colors.red),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(Icons.star, color: Colors.green, size: 17),
          ),
          TextSpan(
            text: 'C',
            style: TextStyle(color: Colors.red),
          ),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(Icons.star, color: Colors.green, size: 17),
          ),
        ],
      ),
    ),
  ),
),
