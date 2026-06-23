import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'online_banking_page.dart';

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CheckoutPage({
    super.key,
    required this.cartItems,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String selectedAddressText = "";
  String? selectedAddressId;
  String selectedShipping = "Standard";

  final List<Map<String, dynamic>> shippingOptions = [
    {"name": "Standard", "price": 5.00, "time": "3-5 days"},
    {"name": "Express", "price": 10.00, "time": "1-2 days"},
  ];

  double getSubtotal() {
    double total = 0;
    for (var item in widget.cartItems) {
      total += (item["price"] as double) *
          (item["quantity"] as int);
    }
    return total;
  }

  double getShippingPrice() {
    return shippingOptions
        .firstWhere((item) => item["name"] == selectedShipping)["price"];
  }

  double getTotal() {
    return getSubtotal() + getShippingPrice();
  }

  // ➕ ADD ADDRESS
  void addAddress() {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Address"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: "Address"),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('addresses')
                  .add({
                "address": controller.text,
                "createdAt": Timestamp.now(),
              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  // ✏️ EDIT ADDRESS
  void editAddress(String id, String currentAddress) {
    TextEditingController controller =
        TextEditingController(text: currentAddress);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Address"),
        content: TextField(controller: controller),
        actions: [
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('addresses')
                  .doc(id)
                  .update({
                "address": controller.text,
              });

              Navigator.pop(context);
            },
            child: const Text("Update"),
          )
        ],
      ),
    );
  }

  // 🗑 DELETE ADDRESS
  void deleteAddress(String id) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('addresses')
        .doc(id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [

            // 📍 ADDRESS TITLE
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Shipping Address",
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 ADDRESS LIST
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('addresses')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final docs = snapshot.data!.docs;

                

                return Column(
                  children: docs.map((doc) {
                    final data =
                        doc.data() as Map<String, dynamic>;

                    bool isSelected =
                        selectedAddressId == doc.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedAddressId = doc.id;
                          selectedAddressText = data["address"];
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? Colors.red
                                : Colors.grey.shade300,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: isSelected
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(data["address"]),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit,
                                  color: Colors.blue),
                              onPressed: () =>
                                  editAddress(doc.id, data["address"]),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.red),
                              onPressed: () =>
                                  deleteAddress(doc.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: addAddress,
                icon: const Icon(Icons.add),
                label: const Text("Add Address"),
              ),
            ),

            const Divider(),

            // 🚚 SHIPPING OPTION
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Shipping Option",
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            Column(
              children: shippingOptions.map((option) {
                bool isSelected =
                    selectedShipping == option["name"];

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedShipping = option["name"];
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? Colors.red
                            : Colors.grey.shade300,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_shipping,
                          color: isSelected
                              ? Colors.red
                              : Colors.grey,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                option["name"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                  "Delivery: ${option["time"]}"),
                            ],
                          ),
                        ),
                        Text(
                          "RM ${option["price"].toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const Divider(),

            // 📦 ORDER LIST WITH IMAGE
            Expanded(
              child: ListView.builder(
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];
                  String imageUrl = item["image"] ?? "";

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(10),

                      // 🖼 IMAGE
                      leading: imageUrl.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrl,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return const Icon(Icons.broken_image);
                                },
                              ),
                            )
                          : const Icon(Icons.image, size: 50),

                      title: Text(item["name"]),

                      subtitle: Text(
                        "RM ${(item["price"]).toStringAsFixed(2)} × ${item["quantity"]}",
                      ),

                      trailing: Text(
                        "RM ${(item["price"] * item["quantity"]).toStringAsFixed(2)}",
                      ),
                    ),
                  );
                },
              ),
            ),

            // 💰 TOTAL
            Text("Subtotal: RM ${getSubtotal().toStringAsFixed(2)}"),
            Text("Shipping: RM ${getShippingPrice().toStringAsFixed(2)}"),

            const SizedBox(height: 5),

            Text(
              "Total: RM ${getTotal().toStringAsFixed(2)}",
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (selectedAddressId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Select address")),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OnlineBankingPage(
                        subtotal: getSubtotal(),          // 🧾 total item price
                        shippingFee: getShippingPrice(),  // 🚚 shipping
                        address: selectedAddressText,     // 📍 selected address
                      ),
                    ),
                  );
                },
                child: const Text("Proceed to Payment"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}