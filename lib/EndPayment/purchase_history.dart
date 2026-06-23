import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PurchaseHistoryPage extends StatelessWidget {
  final String? filterStatus;
  const PurchaseHistoryPage({
        super.key,
    this.filterStatus,
  });

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return Colors.orange;
      case "shipping":
        return Colors.blue;
      case "completed":
        return Colors.green;
      case "cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Purchase History"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('payments')
            .where(
              "userId",
              isEqualTo:
                  FirebaseAuth.instance
                      .currentUser!
                      .uid,
            )
            .orderBy(
              'timestamp',
              descending: true,
            )
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final allOrders = snapshot.data!.docs;

          final orders = filterStatus == null
              ? allOrders
              : allOrders.where((order) {

                  final data =
                      order.data()
                      as Map<String, dynamic>;

                  return data["status"]
                          .toString()
                          .toLowerCase() ==
                      filterStatus!
                          .toLowerCase();
                }).toList();

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                "No purchase history",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: orders.length,
            itemBuilder: (context, index) {

              final doc = orders[index];
              final data = doc.data() as Map<String, dynamic>;

              String status = data["status"] ?? "pending";

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // 🔥 TOP ROW
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [

                          const Text(
                            "Order",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: getStatusColor(status)
                                  .withOpacity(0.15),
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: getStatusColor(status),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      // 📍 ADDRESS
                      Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.location_on,
                              color: Colors.red),
                          const SizedBox(width: 8),

                          Expanded(
                            child: Text(
                              data["address"] ?? "-",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // 💳 PAYMENT METHOD
                      Row(
                        children: [
                          const Icon(Icons.payment,
                              color: Colors.blue),
                          const SizedBox(width: 8),

                          Text(
                            data["method"] ?? "-",
                          ),
                        ],
                      ),

                      const Divider(height: 25),

                      // 💰 DETAILS
                      buildRow(
                        "Subtotal",
                        data["subtotal"] ?? 0,
                      ),

                      buildRow(
                        "Shipping Fee",
                        data["shipping"] ?? 0,
                      ),

                      buildRow(
                        "SST",
                        data["tax"] ?? 0,
                      ),

                      buildRow(
                        "Discount",
                        -(data["discount"] ?? 0),
                      ),

                      const Divider(),

                      buildRow(
                        "Total",
                        data["total"] ?? 0,
                        isBold: true,
                      ),

                      if (data["status"] ==
                          "shipping")

                        Padding(
                          padding:
                              const EdgeInsets.only(
                            top: 15,
                            bottom: 10,
                          ),

                          child: SizedBox(
                            width: double.infinity,

                            child: ElevatedButton(

                              style:
                                  ElevatedButton.styleFrom(

                                backgroundColor:
                                    const Color.fromARGB(255, 78, 218, 82),
                              ),

                              onPressed: () async {

                                await FirebaseFirestore
                                    .instance
                                    .collection(
                                        'payments')
                                    .doc(doc.id)
                                    .update({

                                  "status":
                                      "completed",
                                });

                                ScaffoldMessenger.of(
                                        context)
                                    .showSnackBar(

                                  const SnackBar(
                                    content: Text(
                                      "Order completed",
                                    ),
                                  ),
                                );
                              },

                              child: const Text(
                                "ORDER RECEIVED",
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),

                      // 🔐 TOKEN
                      Text(
                        "Token: ${data["token"] ?? "-"}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget buildRow(
      String title,
      dynamic amount, {
        bool isBold = false,
      }) {
    double value = (amount as num).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,
        children: [
          Text(title),

          Text(
            "RM ${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight:
              isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: isBold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
