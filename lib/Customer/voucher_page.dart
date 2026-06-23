import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class VoucherPage extends StatelessWidget {
  const VoucherPage({super.key});

  Future<void> claimVoucher(
      BuildContext context,
      String voucherId,
      List claimedBy,
      ) async {

    String uid = FirebaseAuth.instance.currentUser!.uid;

    // 🚫 Already claimed
    if (claimedBy.contains(uid)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Voucher already claimed"),
        ),
      );
      return;
    }

    // ✅ Claim voucher
    await FirebaseFirestore.instance
        .collection('vouchers')
        .doc(voucherId)
        .update({
      "claimedBy": FieldValue.arrayUnion([uid]),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Voucher claimed successfully"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Vouchers"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vouchers')
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final vouchers = snapshot.data!.docs;

          if (vouchers.isEmpty) {
            return const Center(
              child: Text("No vouchers available"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: vouchers.length,
            itemBuilder: (context, index) {

              final doc = vouchers[index];
              final data =
              doc.data() as Map<String, dynamic>;

              List claimedBy = data["claimedBy"] ?? [];

              bool isClaimed = claimedBy.contains(
                FirebaseAuth.instance.currentUser!.uid,
              );

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [

                      // 🎟 ICON
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius:
                          BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.card_giftcard,
                          color: Colors.red,
                          size: 30,
                        ),
                      ),

                      const SizedBox(width: 15),

                      // 📄 DETAILS
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              data["title"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              data["description"] ?? "",
                            ),

                            const SizedBox(height: 8),

                            Text(
                              "Min Spend RM ${data["minimumSpend"]}",

                              style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              "Discount RM ${data["discount"]}",

                              style: const TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius:
                                BorderRadius.circular(20),
                              ),
                              child: Text(
                                data["code"] ?? "",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // 🔥 CLAIM BUTTON
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          isClaimed
                              ? Colors.grey
                              : Colors.red,
                        ),
                        onPressed: isClaimed
                            ? null
                            : () => claimVoucher(
                          context,
                          doc.id,
                          claimedBy,
                        ),
                        child: Text(
                          isClaimed
                              ? "Claimed"
                              : "Claim",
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