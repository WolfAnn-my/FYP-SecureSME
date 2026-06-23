import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewPage
    extends StatefulWidget {

  final String paymentUrl;

  const PaymentWebViewPage({
    super.key,
    required this.paymentUrl,
  });

  @override
  State<PaymentWebViewPage>
      createState() =>
      _PaymentWebViewPageState();
}

class _PaymentWebViewPageState
    extends State<PaymentWebViewPage> {

  late final WebViewController
      controller;

  @override
  void initState() {
    super.initState();

    controller =
        WebViewController()

          ..setJavaScriptMode(
            JavaScriptMode.unrestricted,
          )

          ..setNavigationDelegate(

            NavigationDelegate(

              onPageFinished: (url) {

                // ✅ detect success page
                if (url.contains(
                    "Toyyibpay")) {

                  Navigator.pop(
                    context,
                    true,
                  );
                }
              },
            ),
          )

          ..loadRequest(
            Uri.parse(
              widget.paymentUrl,
            ),
          );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
            const Text("Secure Payment"),
      ),

      body: Column(
        children: [

          Expanded(
            child: WebViewWidget(
              controller: controller,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(15),

            child: SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(

                onPressed: () {

                  Navigator.pop(
                    context,
                    true,
                  );
                },

                child: const Text(
                  "DONE PAYMENT",
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}