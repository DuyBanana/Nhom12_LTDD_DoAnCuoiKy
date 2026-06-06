import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

import '../../../core/utils/helpers.dart';

class PdfViewerScreen extends StatefulWidget {
  final String pdfUrl;
  final String title;

  const PdfViewerScreen({super.key, required this.pdfUrl, required this.title});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  bool _isLoading = true;
  String? _error;

  String _displayUrl = '';

  @override
  void initState() {
    super.initState();
    _displayUrl = getDirectPdfUrl(widget.pdfUrl) ?? widget.pdfUrl;
    _validatePdfUrl();
  }

  Future<void> _validatePdfUrl() async {
    try {
      if (widget.pdfUrl.isEmpty) {
        setState(() {
          _error = 'URL sách không hợp lệ';
          _isLoading = false;
        });
        return;
      }
      
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Lỗi tải sách: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), elevation: 0),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Quay lại'),
                ),
                const SizedBox(width: 16),
                FilledButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(widget.pdfUrl);
                    url_launcher.launchUrl(uri, mode: url_launcher.LaunchMode.inAppBrowserView);
                  },
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('Mở web'),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return SfPdfViewer.network(
      _displayUrl,
      onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
        showAppMessage(context, 'Lỗi tải sách: ${details.error}');
      },
      canShowPaginationDialog: true,
      canShowScrollHead: true,
    );
  }
}
