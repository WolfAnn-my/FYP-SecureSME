import 'package:flutter/material.dart';

class CustomerSupportPage
    extends StatelessWidget {

  const CustomerSupportPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: const Text(
          "Customer Support",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(20),

        child: Column(
          children: [

            const Icon(
              Icons.support_agent,
              size: 100,
              color: Colors.cyan,
            ),

            const SizedBox(height: 20),

            const Text(
              "Need Help?",

              style: TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Contact our support team for assistance.",
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            ListTile(
              leading:
                  const Icon(Icons.email),

              title:
                  const Text("Email"),

              subtitle: const Text(
                "support@smeshop.com",
              ),
            ),

            ListTile(
              leading:
                  const Icon(Icons.phone),

              title:
                  const Text("Phone"),

              subtitle:
                  const Text("+60 12-345 6789"),
            ),
          ],
        ),
      ),
    );
  }
}