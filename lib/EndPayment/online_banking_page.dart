import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sme_secure_shop/Customer/customer_dashboard.dart';
import 'package:sme_secure_shop/ItemManagement/cart_data.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'payment_webview_page.dart';

class OnlineBankingPage extends StatefulWidget {
  final double subtotal;
  final double shippingFee;
  final String address;

  const OnlineBankingPage({
    super.key,
    required this.subtotal,
    required this.shippingFee,
    required this.address,
  });

  @override
  State<OnlineBankingPage> createState() => _OnlineBankingPageState();
}

class _OnlineBankingPageState extends State<OnlineBankingPage> {
  String paymentMethod = "Online Banking";
  String selectedBank = "Maybank";
  String selectedVoucher = "";

  double discount = 0;
  final TextEditingController voucherController = TextEditingController();

String customerName = "";

Future<void> getCustomerName() async {

  final uid =
      FirebaseAuth.instance.currentUser!.uid;

  final userDoc =
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

  if (userDoc.exists) {

    setState(() {

      customerName =
          userDoc["name"] ?? "";
    });
  }
}

@override
void initState() {
  super.initState();

  getCustomerName();
}
  // 🧾 SST 6%
  double getTax() {
    return widget.subtotal * 0.06;
  }

  double getTotal() {
    return widget.subtotal + widget.shippingFee + getTax() - discount;
  }

  Future<void> makePayment() async {

    final response = await http.post(

      Uri.parse(
        "https://dev.toyyibpay.com/index.php/api/createBill",
      ),

      body: {

        "userSecretKey":
            "pku01q9h-ansi-le4a-dfnn-ekoygz1yqpzm",

        "categoryCode":
            "4dhnduof",

        "billName":
            "SME Secure Shop",

        "billDescription":
            "Fashion Purchase",

        "billPriceSetting": "1",

        "billPayorInfo": "1",

        "billAmount":
            (getTotal() * 100)
                .toInt()
                .toString(),

        "billReturnUrl":
            "https://toyyibpay.com",

        "billCallbackUrl":
            "https://toyyibpay.com",

        "billExternalReferenceNo":
            DateTime.now()
                .millisecondsSinceEpoch
                .toString(),

        "billTo":
            customerName,

        "billEmail":
            FirebaseAuth.instance
                .currentUser!
                .email,

        "billPhone":
            "0123456789",
      },
    );

    final data =
        json.decode(response.body);

    String billCode =
        data[0]["BillCode"];

    final paymentUrl =
        "https://dev.toyyibpay.com/$billCode";

    final result =
        await Navigator.push(

      context,

      MaterialPageRoute(
        builder: (_) =>
            PaymentWebViewPage(
          paymentUrl: paymentUrl,
        ),
      ),
    );

    if (result == true) {

      String token =
          "TXN-${DateTime.now().millisecondsSinceEpoch}";

      await savePayment(token,billCode,);

      // 🔥 SAVE USED VOUCHER
      if (selectedVoucher.isNotEmpty) {

        final snapshot =
            await FirebaseFirestore.instance
                .collection('vouchers')
                .where(
                  "code",
                  isEqualTo:
                      selectedVoucher,
                )
                .get();

        if (snapshot.docs.isNotEmpty) {

          await FirebaseFirestore.instance
              .collection('vouchers')
              .doc(snapshot.docs.first.id)
              .update({

            "usedBy":
            FieldValue.arrayUnion([
              FirebaseAuth
                  .instance
                  .currentUser!
                  .uid
            ]),
          });
        }
      }

      cart.clear();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content:
              Text(
                "Payment Successful\n"
                "Token: $token",
              ),
        ),
      );

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(
          builder: (_) =>
              const DashboardPage(),
        ),

        (route) => false,
      );
    }
  }

  // 🎟 Voucher
  Future<void> applyVoucher() async {

  String code =
      voucherController.text
          .trim()
          .toLowerCase();

  final snapshot =
      await FirebaseFirestore.instance
          .collection('vouchers')
          .get();

  bool found = false;

  for (var doc in snapshot.docs) {

    final data = doc.data();

    String voucherCode =
        data["code"]
            .toString()
            .trim()
            .toLowerCase();

    if (voucherCode == code) {

    final uid = 
      FirebaseAuth.instance.currentUser!.uid;

    List usedBy =
        data["usedBy"] ?? [];

    if (usedBy.contains(uid)) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content:
          Text("Voucher already used"),
        ),
      );

      return;
    }

      double minSpend =
          (data["minimumSpend"] ?? 0)
              .toDouble();

      if (widget.subtotal <
          minSpend) {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          SnackBar(
            content: Text(
              "Minimum spend RM ${minSpend.toStringAsFixed(2)}",
            ),
          ),
        );

        return;
      }

      setState(() {

        selectedVoucher = data["code"];

        discount =
            (data["discount"] ?? 0)
                .toDouble();
      });

      found = true;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            "Voucher applied: RM ${discount.toStringAsFixed(2)} OFF",
          ),
        ),
      );

      break;
    }
  }

  if (!found) {

    setState(() {

      discount = 0;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(

      const SnackBar(
        content:
        Text("Invalid voucher"),
      ),
    );
  }
}

  // 🔥 SAVE PAYMENT
  Future<void> savePayment(
    String token,
    String billCode,
    ) async {
    await FirebaseFirestore.instance.collection('payments').add({
      "userId": FirebaseAuth.instance.currentUser!.uid,
      "customerName": customerName,
      "address": widget.address,
      "subtotal": widget.subtotal,
      "shipping": widget.shippingFee,
      "tax": getTax(),
      "discount": discount,
      "total": getTotal(),
      "billCode": billCode,
      "method": paymentMethod,
      "bank": paymentMethod == "Online Banking" ? selectedBank : "COD",
      "token": token,
      "status": "pending",
      "timestamp": FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 📍 ADDRESS
            const Text("Shipping Address",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(widget.address),

            const SizedBox(height: 20),

            // 💳 PAYMENT METHOD
            const Text("Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold)),

            RadioListTile(
              value: "Online Banking",
              groupValue: paymentMethod,
              title: const Text("Online Banking"),
              onChanged: (value) {
                setState(() {
                  paymentMethod = value!;
                });
              },
            ),

            RadioListTile(
              value: "Cash",
              groupValue: paymentMethod,
              title: const Text("Cash on Delivery"),
              onChanged: (value) {
                setState(() {
                  paymentMethod = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            // 🎟 VOUCHER
            const Text("Voucher",
                style: TextStyle(fontWeight: FontWeight.bold)),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: voucherController,
                    decoration: const InputDecoration(
                      hintText: "Enter code",
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: applyVoucher,
                  child: const Text("Apply"),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 💰 PAYMENT DETAILS
            const Text("Payment Details",
                style: TextStyle(fontWeight: FontWeight.bold)),

            const SizedBox(height: 10),

            _row("Subtotal", widget.subtotal),
            _row("Shipping Fee", widget.shippingFee),
            _row("SST (6%)", getTax()),
            _row("Discount", -discount),

            const Divider(),

            _row("Total", getTotal(), isBold: true),

            const Spacer(),

            // 💸 PAY BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {

                    await makePayment();

                    ScaffoldMessenger.of(context)
                        .showSnackBar(

                      const SnackBar(
                        content: Text(
                          "Redirecting to payment gateway...",
                        ),
                      ),
                    );
                  },
                child: const Text("Pay Now"),

              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          Text(
            "RM ${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}