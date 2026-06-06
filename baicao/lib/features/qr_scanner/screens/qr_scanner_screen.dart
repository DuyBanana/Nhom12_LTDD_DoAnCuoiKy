import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/borrow_repository.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quet ma QR giao nhan')),
      body: MobileScanner(
        onDetect: (capture) {
          if (isScanned) return;
          final barcodes = capture.barcodes;
          if (barcodes.isEmpty || barcodes.first.rawValue == null) return;

          final code = barcodes.first.rawValue!;
          setState(() => isScanned = true);
          Navigator.pop(context, code);
        },
      ),
    );
  }
}
