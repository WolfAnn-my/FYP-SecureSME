import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  Color getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case "payment":
        return Colors.green;

      case "security":
        return Colors.red;

      case "shipping":
        return Colors.blue;

      case "voucher":
        return Colors.orange;

      default:
        return Colors.grey;
    }
  }

  IconData getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case "payment":
        return Icons.payment;

      case "security":
        return Icons.security;

      case "shipping":
        return Icons.local_shipping;

      case "voucher":
        return Icons.card_giftcard;

      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
          .collection('notifications')
          .where(
            "userId",
            isEqualTo: uid,
          )
          .orderBy(
            'timestamp',
            descending: true,
          )
          .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return const Center(
              child: Text("Failed to load notifications"),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final notifications = snapshot.data!.docs;

          if (notifications.isEmpty) {
            return const Center(
              child: Text(
                "No notifications yet",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,

            itemBuilder: (context, index) {

              final doc = notifications[index];

              final data =
              doc.data() as Map<String, dynamic>;

              String type = data["type"] ?? "general";

              Timestamp? timestamp = data["timestamp"];

              String formattedTime = "";

              if (timestamp != null) {
                formattedTime = DateFormat(
                  'dd MMM yyyy • hh:mm a',
                ).format(timestamp.toDate());
              }

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(14),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(15),

                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      // 🔥 ICON
                      Container(
                        padding: const EdgeInsets.all(12),

                        decoration: BoxDecoration(
                          color: getTypeColor(type)
                              .withOpacity(0.15),

                          borderRadius:
                          BorderRadius.circular(12),
                        ),

                        child: Icon(
                          getTypeIcon(type),
                          color: getTypeColor(type),
                          size: 30,
                        ),
                      ),

                      const SizedBox(width: 15),

                      // 📄 CONTENT
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            // 🔹 TITLE
                            Text(
                              data["title"] ?? "",
                              style: const TextStyle(
                                fontWeight:
                                FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 5),

                            // 🔹 MESSAGE
                            Text(
                              data["message"] ?? "",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                              ),
                            ),

                            const SizedBox(height: 10),

                            // 🔹 TIME
                            Text(
                              formattedTime,
                              style: TextStyle(
                                color: Colors.grey.shade500,
                                fontSize: 12,
                              ),
                            ),
                          ],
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
}