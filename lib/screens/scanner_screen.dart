import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api_service.dart';
import 'member_home_screen.dart';

class ScannerScreen extends StatefulWidget {
  final String token;
  const ScannerScreen({super.key, required this.token});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool handled = false;

  Future<void> onDetect(BarcodeCapture capture) async {
    if (handled) return;

    final raw = capture.barcodes.first.rawValue;
    if (raw == null) return;

    handled = true;
    final tokenValue = raw.replaceFirst('MEMBER_TOKEN:', '');

    try {
      final api = ApiService(widget.token);
      final data = await api.lookupQr(tokenValue);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MemberDetailScreen(
            token: widget.token,
            data: data,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
      handled = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR')),
      body: MobileScanner(
        onDetect: onDetect,
      ),
    );
  }
}