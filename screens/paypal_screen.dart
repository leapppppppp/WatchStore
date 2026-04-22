import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaypalScreen extends StatefulWidget {
  final String approvalUrl;
  final String paypalOrderId;

  const PaypalScreen({
    super.key,
    required this.approvalUrl,
    required this.paypalOrderId,
  });

  @override
  State<PaypalScreen> createState() => _PaypalScreenState();
}

class _PaypalScreenState extends State<PaypalScreen> {
  static const _dark = Color(0xFF0D0D0D);
  static const _gold = Color(0xFFD4A853);

  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onNavigationRequest: (NavigationRequest request) {
            final url = request.url;

            if (url.contains("watchstore.com/success") ||
                url.contains("token=") && url.contains("PayerID=")) {
              Navigator.pop(context, {
                "success": true,
                "paypalOrderId": widget.paypalOrderId,
              });
              return NavigationDecision.prevent;
            }

            if (url.contains("watchstore.com/cancel")) {
              Navigator.pop(context, {"success": false});
              return NavigationDecision.prevent;
            }

            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.approvalUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _dark,
      appBar: AppBar(
        backgroundColor: _dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "PayPal Payment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context, {"success": false}),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Container(
              color: _dark,
              child: const Center(
                child: CircularProgressIndicator(color: _gold),
              ),
            ),
        ],
      ),
    );
  }
}
