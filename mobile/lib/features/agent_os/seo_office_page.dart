import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Native SEO Office runs on the existing NovaMaster service.
///
/// The tailnet address keeps the app private without duplicating the SEO
/// backend or putting credentials in the APK. A browser fallback is provided
/// for devices where WebView or the tailnet session is unavailable.
class SeoOfficePage extends StatefulWidget {
  const SeoOfficePage({super.key});

  /// Override at build time with:
  /// `--dart-define=NOVA_SEO_OFFICE_URL=https://.../office`.
  ///
  /// Keep the currently working tailnet endpoint as the safe default so
  /// existing APKs remain compatible when no build-time override is passed.
  static const nativeUri = String.fromEnvironment(
    'NOVA_SEO_OFFICE_URL',
    defaultValue: 'http://100.93.248.34:3010/office',
  );

  @override
  State<SeoOfficePage> createState() => _SeoOfficePageState();
}

class _SeoOfficePageState extends State<SeoOfficePage> {
  late final WebViewController _controller;
  int _progress = 0;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() {
            _error = null;
            _progress = 0;
          }),
          onProgress: (progress) => setState(() => _progress = progress),
          onWebResourceError: (error) => setState(() {
            _error = error.description;
            _progress = 100;
          }),
        ),
      )
      ..loadRequest(Uri.parse(SeoOfficePage.nativeUri));
  }

  Future<void> _openInBrowser() async {
    final opened = await launchUrl(
      Uri.parse(SeoOfficePage.nativeUri),
      mode: LaunchMode.externalApplication,
    );
    if (!opened || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SEO Office geopend in je browser.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SEO Office'),
        actions: [
          IconButton(
            tooltip: 'Vernieuwen',
            onPressed: () => _controller.reload(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Open in browser',
            onPressed: _openInBrowser,
            icon: const Icon(Icons.open_in_browser),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 100)
            LinearProgressIndicator(
              value: _progress == 0 ? null : _progress / 100,
            ),
          if (_error != null)
            MaterialBanner(
              content: Text(
                'SEO Office is niet bereikbaar via Tailscale. $_error',
              ),
              actions: [
                TextButton(
                  onPressed: _openInBrowser,
                  child: const Text('Browser'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _error = null);
                    _controller.reload();
                  },
                  child: const Text('Opnieuw'),
                ),
              ],
            ),
          Expanded(child: WebViewWidget(controller: _controller)),
        ],
      ),
    );
  }
}
