import 'package:flutter/material.dart';
import '../EndPayment/checkout_page.dart';

class CartPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  const CartPage({super.key, required this.cartItems});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<bool> selected = [];

  @override
  void initState() {
    super.initState();


    // 🔥 initialize checkbox list
    selected = List.generate(widget.cartItems.length, (_) => true);
  }

  // 🔥 TOTAL (ONLY SELECTED)
  double getTotal() {
    double total = 0;
    for (int i = 0; i < widget.cartItems.length; i++) {
      if (selected[i]) {
        total += (widget.cartItems[i]["price"] as double) *
            (widget.cartItems[i]["quantity"] as int);
      }
    }
    return total;
  }

  // 🔥 SELECT ALL
  bool isAllSelected() {
    return selected.every((item) => item);
  }

  void toggleSelectAll(bool value) {
    setState(() {
      for (int i = 0; i < selected.length; i++) {
        selected[i] = value;
      }
    });
  }

  // 🔥 REMOVE ITEM
  void removeItem(int index) {
    setState(() {
      widget.cartItems.removeAt(index);
      selected.removeAt(index);
    });
  }

  // 🔥 INCREASE QTY
  void increaseQty(int index) {
    setState(() {
      widget.cartItems[index]["quantity"] += 1;
    });
  }

  // 🔥 DECREASE QTY
  void decreaseQty(int index) {
    setState(() {
      if (widget.cartItems[index]["quantity"] > 1) {
        widget.cartItems[index]["quantity"] -= 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),

      body: Column(
        children: [

          // 🔥 SELECT ALL
          CheckboxListTile(
            value: isAllSelected(),
            onChanged: (value) {
              toggleSelectAll(value!);
            },
            title: const Text("Select All"),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [

                        // ✅ CHECKBOX
                        Checkbox(
                          value: selected[index],
                          onChanged: (value) {
                            setState(() {
                              selected[index] = value!;
                            });
                          },
                        ),

                        // 🖼️ SMALL PRODUCT IMAGE
                            (item["image"] != null && item["image"] != "")
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item["image"],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.broken_image, size: 50);
                                      },
                                    ),
                                  )
                                : const Icon(Icons.image, size: 50),

                            const SizedBox(width: 10),
                        // 📦 ITEM INFO
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item["name"],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),

                              Text(
                                "RM ${(item["price"] as double).toStringAsFixed(2)}",
                              ),

                              const SizedBox(height: 5),

                              // 🔥 QUANTITY CONTROL
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () => decreaseQty(index),
                                  ),

                                  Text(item["quantity"].toString()),

                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () => increaseQty(index),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // 💰 PRICE + DELETE
                        Column(
                          children: [
                            Text(
                              "RM ${(item["price"] * item["quantity"]).toStringAsFixed(2)}",
                            ),

                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => removeItem(index),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // 🔥 TOTAL + CHECKOUT
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  "Total: RM ${getTotal().toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 18),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // 🔥 PASS ONLY SELECTED ITEMS
                      List<Map<String, dynamic>> selectedItems = [];

                      for (int i = 0; i < widget.cartItems.length; i++) {
                        if (selected[i]) {
                          selectedItems.add(widget.cartItems[i]);
                        }
                      }

                      if (selectedItems.isEmpty) return;

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CheckoutPage(cartItems: selectedItems),
                        ),
                      );
                    },
                    child: const Text("Proceed to Checkout"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}