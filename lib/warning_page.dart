import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WarningPage extends StatefulWidget {
  const WarningPage({super.key});

  @override
  State<WarningPage> createState() => _WarningPageState();
}

class _WarningPageState extends State<WarningPage> {
  late final WebViewController _controller;

  // 🌐 URL yang akan ditampilkan
  final String url =
      'https://www.publichealthlawcenter.org/resources/us-e-cigarette-regulations-50-state-review/tx?utm_source';

  @override
  void initState() {
    super.initState();

    // 🌍 Jika berjalan di web browser, langsung buka tab baru
    if (kIsWeb) {
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      return;
    }

    // 🎯 Inisialisasi controller WebView untuk native
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    // 🧩 Jika dijalankan di web browser
    if (kIsWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Vape Usage Regulation')),
        body: Center(
          child: Text(
            'WebView tidak didukung di Web.\n'
            'Halaman aturan vape telah dibuka di tab baru.\n\n$url',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // 🪟 Untuk platform native (Android/iOS/Windows/macOS)
    return Scaffold(
      appBar: AppBar(title: const Text('Vape Usage Regulation')),
      body: WebViewWidget(controller: _controller),
    );
  }
}
