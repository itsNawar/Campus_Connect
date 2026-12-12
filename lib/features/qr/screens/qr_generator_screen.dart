import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:routemaster/routemaster.dart';
import 'package:campus_connect/core/utils.dart';

class QrGeneratorScreen extends StatelessWidget {
  final String type; // 'community' or 'user'
  final String targetId;
  final String displayTitle;

  const QrGeneratorScreen({
    super.key,
    required this.type,
    required this.targetId,
    required this.displayTitle,
  });

  String get _qrPayload => 'campus_connect://$type/$targetId';

  @override
  Widget build(BuildContext context) {
    final isCommunity = type == 'community';

    return Scaffold(
      appBar: AppBar(
        title: Text(isCommunity ? 'Community QR Pass' : 'My Campus QR'),
        actions: [
          IconButton(
            tooltip: 'Scan QR Code',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              Routemaster.of(context).push('/qr-scan');
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isCommunity ? 'r/$displayTitle' : displayTitle,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isCommunity
                          ? 'Scan with EDU Campus Connect to open & join'
                          : 'Scan with EDU Campus Connect to view profile & connect',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    QrImage(
                      data: _qrPayload,
                      version: QrVersions.auto,
                      size: 220,
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _qrPayload,
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _qrPayload));
                      showSnackBar(context, 'QR invite code copied!');
                    },
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Copy Code'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Routemaster.of(context).push('/qr-scan');
                    },
                    icon: const Icon(Icons.qr_code_scanner, size: 18),
                    label: const Text('Scan Another'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
