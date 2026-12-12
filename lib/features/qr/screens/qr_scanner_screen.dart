import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:routemaster/routemaster.dart';
import 'package:campus_connect/core/utils.dart';
import 'package:campus_connect/features/auth/controlller/auth_controller.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  bool _hasHandledScan = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  void _processQrValue(String rawValue) {
    if (_hasHandledScan) return;
    final trimmed = rawValue.trim();

    if (trimmed.startsWith('campus_connect://community/')) {
      final communityName =
          trimmed.replaceFirst('campus_connect://community/', '').trim();
      if (communityName.isNotEmpty) {
        _hasHandledScan = true;
        HapticFeedback.mediumImpact();
        showSnackBar(context, 'Opening r/$communityName...');
        Routemaster.of(context).replace('/r/$communityName');
        return;
      }
    } else if (trimmed.startsWith('campus_connect://user/')) {
      final uid = trimmed.replaceFirst('campus_connect://user/', '').trim();
      if (uid.isNotEmpty) {
        _hasHandledScan = true;
        HapticFeedback.mediumImpact();
        showSnackBar(context, 'Opening member profile...');
        Routemaster.of(context).replace('/u/$uid');
        return;
      }
    }

    // Fallback for any general campus/external QR code scanned
    _hasHandledScan = true;
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QR Code Detected'),
        content: SelectableText(trimmed),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: trimmed));
              Navigator.of(ctx).pop();
              showSnackBar(context, 'Copied scanned text!');
              setState(() => _hasHandledScan = false);
            },
            child: const Text('Copy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _hasHandledScan = false);
            },
            child: const Text('Scan Again'),
          ),
        ],
      ),
    );
  }

  Future<void> _scanFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final found = await _scannerController.analyzeImage(picked.path);
    if (!found && mounted) {
      showSnackBar(context, 'No valid QR code found in that image.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Campus QR'),
        actions: [
          IconButton(
            tooltip: 'Toggle Flash',
            icon: ValueListenableBuilder(
              valueListenable: _scannerController.torchState,
              builder: (context, state, child) {
                switch (state as TorchState) {
                  case TorchState.off:
                    return const Icon(Icons.flash_off);
                  case TorchState.on:
                    return const Icon(Icons.flash_on, color: Colors.amber);
                }
              },
            ),
            onPressed: () => _scannerController.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Switch Camera',
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _scannerController.switchCamera(),
          ),
          IconButton(
            tooltip: 'Scan from Gallery',
            icon: const Icon(Icons.photo_library_outlined),
            onPressed: _scanFromGallery,
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            allowDuplicates: false,
            onDetect: (barcode, args) {
              final code = barcode.rawValue;
              if (code != null && code.isNotEmpty) {
                _processQrValue(code);
              }
            },
          ),
          Center(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.blueAccent, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 32,
            left: 20,
            right: 20,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.72),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Point camera at a Community or Student QR Pass\n(or tap the gallery icon above to scan a saved QR image)',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (user != null && user.isAuthenticated) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Routemaster.of(context).push(
                        '/qr-pass/use${user.uid}?title=${Uri.encodeComponent(user.name)}',
                      );
                    },
                    icon: const Icon(Icons.qr_code),
                    label: const Text('Show My QR Pass'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
