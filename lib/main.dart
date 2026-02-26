import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const LDAVApp());
}

class LDAVApp extends StatelessWidget {
  const LDAVApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ley de Ajuste Venezolano',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF001F3F)),
      ),
      home: const LDAVWebViewPage(),
    );
  }
}

class LDAVWebViewPage extends StatefulWidget {
  const LDAVWebViewPage({super.key});

  @override
  State<LDAVWebViewPage> createState() => _LDAVWebViewPageState();
}

class _LDAVWebViewPageState extends State<LDAVWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    final WebViewController controller = WebViewController();

    if (!kIsWeb) {
      controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      controller.setBackgroundColor(Colors.white);
    }

    if (!kIsWeb) {
      controller.setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            debugPrint('WebView is loading (progress : $progress%)');
          },
          onPageStarted: (String url) {
            debugPrint('Page started loading: $url');
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            debugPrint('Page finished loading: $url');
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('''
              Page resource error:
              code: ${error.errorCode}
              description: ${error.description}
              errorType: ${error.errorType}
              isForMainFrame: ${error.isForMainFrame}
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            final String url = request.url;

            // Allow navigation within the official domain
            if (url.contains('leydeajustevenezolano.org')) {
              debugPrint('Allowing navigation to $url');
              return NavigationDecision.navigate;
            }

            // For external links, open in an external browser
            debugPrint('Opening external link in browser: $url');
            _launchInExternalBrowser(url);
            return NavigationDecision.prevent;
          },
        ),
      );
    } else {
      // Simple fallback for web since NavigationDelegate is unimplemented
      setState(() {
        _isLoading = false;
      });
    }

    controller.loadRequest(Uri.parse('https://leydeajustevenezolano.org/'));

    _controller = controller;
  }

  Future<void> _launchInExternalBrowser(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.language,
                    size: 56,
                    color: Color(0xFF001F3F),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'El sitio oficial bloquea la carga embebida por motivos de seguridad.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Abre la página en una pestaña nueva para continuar.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _launchInExternalBrowser(
                      'https://leydeajustevenezolano.org/',
                    ),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Abrir en el navegador'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Color(0xFF001F3F)),
              ),
          ],
        ),
      ),
      // Optional: Add a back button if the user can navigate within the webview.
      // Web implementation does not support canGoBack yet, so hide FAB there.
      floatingActionButton: kIsWeb
          ? null
          : FutureBuilder<bool>(
              future: _controller.canGoBack(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data == true) {
                  return FloatingActionButton(
                    mini: true,
                    backgroundColor: const Color(0xFF001F3F).withOpacity(0.8),
                    onPressed: () => _controller.goBack(),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
    );
  }
}
