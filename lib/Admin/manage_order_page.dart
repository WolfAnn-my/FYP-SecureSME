import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ManageOrdersPage extends StatefulWidget {
  const ManageOrdersPage({super.key});

  @override
  State<ManageOrdersPage> createState() =>
      _ManageOrdersPageState();
}

class _ManageOrdersPageState
    extends State<ManageOrdersPage> {

  String selectedFilter = "All";

  // 🔥 UPDATE STATUS
  Future<void> updateOrderStatus(
      String docId,
      String status,
      Map<String, dynamic> data,
      ) async {

    await FirebaseFirestore.instance
        .collection('payments')
        .doc(docId)
        .update({
      "status": status,
    });

    await FirebaseFirestore.instance
    .collection('notifications')
    .add({

  "userId": data["userId"],

  "title": "Order Update",

  "message":
      "Your order is now $status",

  "status": status,

  "timestamp":
      FieldValue.serverTimestamp(),
});

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(
          "Order marked as $status",
        ),
      ),
    );
  }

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

Widget buildFilterButton(
    String status,
    ) {

  bool selected =
      selectedFilter == status;

  return Padding(
    padding:
    const EdgeInsets.only(
      right: 10,
    ),

    child: ElevatedButton(

      style:
      ElevatedButton.styleFrom(

        backgroundColor:
        selected
            ? Colors.cyan
            : Colors.grey.shade300,
      ),

      onPressed: () {

        setState(() {

          selectedFilter =
              status;
        });
      },

      child: Text(
        status.toUpperCase(),
      ),
    ),
  );
}
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor: Colors.cyan,

        elevation: 0,

        title: const Text(
          "Manage Orders",

          style: TextStyle(
            color: Colors.white,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body: Column(
  children: [

    // 🔥 FILTER BUTTONS
    Padding(
      padding: const EdgeInsets.all(10),

      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,

        child: Row(
          children: [

            buildFilterButton("All"),
            buildFilterButton("pending"),
            buildFilterButton("shipping"),
            buildFilterButton("cancelled"),
          ],
        ),
      ),
    ),

    Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream:
        FirebaseFirestore.instance
            .collection('payments')
            .orderBy(
          "timestamp",
          descending: true,
        )
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {

            return Center(
              child: Text(
                snapshot.error.toString(),
              ),
            );
          }

          if (!snapshot.hasData) {

            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          List orders =
              snapshot.data!.docs;

          if (selectedFilter != "All") {

            orders = orders.where((doc) {

              final data =
              doc.data()
              as Map<String, dynamic>;

              return data["status"] ==
                  selectedFilter;

            }).toList();
          }

          if (orders.isEmpty) {

            return const Center(
              child:
              Text("No orders found"),
            );
          }

          return ListView.builder(
            padding:
            const EdgeInsets.all(15),

            itemCount: orders.length,

            itemBuilder:
                (context, index) {

              final order =
              orders[index];

              final data =
              order.data()
              as Map<String,
                  dynamic>;

              double amount =
              (data["total"]
              as num?)
                  ?.toDouble() ??
                  0;

              String status =
                  data["status"] ??
                      "pending";

              Timestamp? timestamp =
              data["timestamp"];

              String formattedDate =
                  "";

              if (timestamp != null) {

                formattedDate =
                    DateFormat(
                      'dd MMM yyyy • hh:mm a',
                    ).format(
                      timestamp.toDate(),
                    );
              }

              return Card(
                elevation: 3,

                margin:
                const EdgeInsets.only(
                    bottom: 15),

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                      18),
                ),

                child: Padding(
                  padding:
                  const EdgeInsets.all(
                      15),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                    children: [

                      // 🔥 ORDER HEADER
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,

                        children: [

                          Text(
                            "Order #${order.id.substring(0, 6)}",

                            style:
                            const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              fontSize:
                              18,
                            ),
                          ),

                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal:
                              12,
                              vertical:
                              6,
                            ),

                            decoration:
                            BoxDecoration(
                              color:
                              getStatusColor(
                                status,
                              ).withOpacity(
                                0.15,
                              ),

                              borderRadius:
                              BorderRadius.circular(
                                  30),
                            ),

                            child: Text(
                              status.toUpperCase(),

                              style:
                              TextStyle(
                                color:
                                getStatusColor(
                                  status,
                                ),

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 15),

                      // 🔥 ORDER INFO
                      Row(
                        children: [

                          const Icon(
                            Icons.person,
                            color:
                            Colors.grey,
                          ),

                          const SizedBox(
                              width: 8),

                          Expanded(
                            child: Text(
                              data["customerName"] ??
                                  "Customer",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Row(
                        children: [

                          const Icon(
                            Icons.location_on,
                            color:
                            Colors.grey,
                          ),

                          const SizedBox(
                              width: 8),

                          Expanded(
                            child: Text(
                              data["address"] ??
                                  "No address",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Row(
                        children: [

                          const Icon(
                            Icons.payment,
                            color:
                            Colors.grey,
                          ),

                          const SizedBox(
                              width: 8),

                          Text(
                            data["paymentMethod"] ??
                                "Online Banking",
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Row(
                        children: [

                          const Icon(
                            Icons.key,
                            color: Colors.grey,
                          ),

                          const SizedBox(width: 8),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Text(
                                  "Token: ${data["token"] ?? "N/A"}",
                                ),

                                Text(
                                  "Bill Code: ${data["billCode"] ?? "N/A"}",
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 10),

                      Row(
                        children: [

                          const Icon(
                            Icons.calendar_month,
                            color:
                            Colors.grey,
                          ),

                          const SizedBox(
                              width: 8),

                          Text(
                            formattedDate,
                          ),
                        ],
                      ),

                      const Divider(
                          height: 30),

                      // 🔥 TOTAL
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,

                        children: [

                          const Text(
                            "Total Amount",

                            style:
                            TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              fontSize:
                              16,
                            ),
                          ),

                          Text(
                            "RM ${amount.toStringAsFixed(2)}",

                            style:
                            const TextStyle(
                              color:
                              Colors.cyan,

                              fontWeight:
                              FontWeight.bold,
                              fontSize:
                              18,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                          height: 20),

                      // 🔥 STATUS BUTTONS
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,

                        children: [

                          ElevatedButton(
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              Colors.orange,
                            ),

                            onPressed: () {

                              updateOrderStatus(
                                order.id,
                                "pending",
                                data,
                              );
                            },

                            child:
                            const Text(
                              "Pending",
                              style:
                              TextStyle(
                                color: Colors
                                    .white,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              Colors.blue,
                            ),

                            onPressed: () {

                              updateOrderStatus(
                                order.id,
                                "shipping",
                                data,
                              );
                            },

                            child:
                            const Text(
                              "Shipping",
                              style:
                              TextStyle(
                                color: Colors
                                    .white,
                              ),
                            ),
                          ),

                          
                          ElevatedButton(
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              Colors.red,
                            ),

                            onPressed: () {

                              updateOrderStatus(
                                order.id,
                                "cancelled",
                                data,
                              );
                            },

                            child:
                            const Text(
                              "Cancel",
                              style:
                              TextStyle(
                                color: Colors
                                    .white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  ],
    ),
    );
  }
}