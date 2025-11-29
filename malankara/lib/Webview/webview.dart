import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

class WebView extends StatefulWidget {
  final String initialUrl;
  const WebView({super.key, required this.initialUrl});

  @override
  State<WebView> createState() => _WebViewState();
}

class _WebViewState extends State<WebView> {
  InAppWebViewController? webViewController;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(
            url: WebUri(widget.initialUrl),
          ),
          // ---------------------------------------------------------
                  // HANDLE WHATSAPP, INTENT, TEL, MAILTO
                  // ---------------------------------------------------------
                  shouldOverrideUrlLoading:
                      (controller, navigationAction) async {
                    final uri = navigationAction.request.url;
                    if (uri == null) {
                      return NavigationActionPolicy.ALLOW;
                    }

                    final url = uri.toString();

                    // WhatsApp API, wa.me, whatsapp://
                    if (url.contains("api.whatsapp.com") ||
                        url.contains("wa.me") ||
                        url.startsWith("whatsapp://")) {
                      if (await canLaunchUrl(Uri.parse(url))) {
                        await launchUrl(Uri.parse(url),
                            mode: LaunchMode.externalApplication);
                      }
                      return NavigationActionPolicy.CANCEL;
                    }

                    // Tel
                    if (url.startsWith("tel:")) {
                      await launchUrl(Uri.parse(url),
                          mode: LaunchMode.externalApplication);
                      return NavigationActionPolicy.CANCEL;
                    }

                    // Mailto
                    if (url.startsWith("mailto:")) {
                      await launchUrl(Uri.parse(url),
                          mode: LaunchMode.externalApplication);
                      return NavigationActionPolicy.CANCEL;
                    }

                    // intent:// (Android deep links)
                    if (url.startsWith("intent://")) {
                      try {
                        await launchUrl(Uri.parse(url),
                            mode: LaunchMode.externalApplication);
                      } catch (_) {}
                      return NavigationActionPolicy.CANCEL;
                    }

                    return NavigationActionPolicy.ALLOW;
                  },

        
          onWebViewCreated: (controller) {
            webViewController = controller;
          },
        ),
      ),
    );
  }
}
