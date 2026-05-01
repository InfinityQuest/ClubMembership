import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';
import 'admin_member_detail_screen.dart';

class AdminQrScannerScreen extends StatefulWidget {
  const AdminQrScannerScreen({super.key});

  @override
  State<AdminQrScannerScreen> createState() =>
      _AdminQrScannerScreenState();
}

class _AdminQrScannerScreenState
    extends State<AdminQrScannerScreen> {
  bool _handled = false;
  bool _loading = false;
  String? _error;
  MobileScannerController? _controller;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handled || _loading) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null) return;

    final rawValue = barcode.rawValue;
    if (rawValue == null) return;

    if (!rawValue.startsWith('MEMBER_TOKEN:')) {
      setState(() {
        _error = 'Invalid QR. Not a club membership QR code.';
      });
      return;
    }

    final token =
        rawValue.replaceFirst('MEMBER_TOKEN:', '').trim();
    if (token.isEmpty) {
      setState(() => _error = 'QR token is empty.');
      return;
    }

    setState(() {
      _handled = true;
      _loading = true;
      _error = null;
    });

    await _controller?.stop();

    try {
      final client = context.read<ApiClient>();
      final service = AdminService(client);
      final data = await service.lookupQrToken(token);

      if (!mounted) return;

      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              AdminMemberDetailScreen(data: data),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'QR lookup failed: ${e.toString()}';
        _handled = false;
        _loading = false;
      });
      await _controller?.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Member QR'),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            tooltip: 'Toggle torch',
            onPressed: () => _controller?.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            tooltip: 'Switch camera',
            onPressed: () => _controller?.switchCamera(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(
                    color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_loading)
                  const CircularProgressIndicator(
                      color: Colors.white),
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 24),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade700,
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white),
                    ),
                  ),
                if (!_loading && _error == null)
                  Container(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 24),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius:
                          BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Point camera at member QR code',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.all(8),
        child: Text(
          'Developed by Niraj Kumar Choudhary',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.grey),
        ),
      ),
    );
  }
}