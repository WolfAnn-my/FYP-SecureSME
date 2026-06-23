import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageVoucherPage extends StatefulWidget {
  const ManageVoucherPage({super.key});

  @override
  State<ManageVoucherPage> createState() =>
      _ManageVoucherPageState();
}

class _ManageVoucherPageState
    extends State<ManageVoucherPage> {

  final descriptionController =
    TextEditingController();

  final codeController =
      TextEditingController();

  final discountController =
      TextEditingController();

  final minimumController =
      TextEditingController();

  Future<void> addVoucher() async {

    if (codeController.text.isEmpty ||
        discountController.text.isEmpty) {
      return;
    }

    await FirebaseFirestore.instance
        .collection('vouchers')
        .add({
        "usedBy": [],

      "code":
      codeController.text.trim(),

      "description":
      descriptionController.text.trim(),

      "discount":
      double.parse(
        discountController.text,
      ),

      "minimumSpend":
      minimumController.text.isEmpty
          ? 0
          : double.parse(
              minimumController.text,
            ),

      
      "active": true,

      "claimedBy": [],


      "createdAt":
      FieldValue.serverTimestamp(),
    });

    

    codeController.clear();
    discountController.clear();
    minimumController.clear();
    minimumController.clear();

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text("Voucher added"),
      ),
    );
  }

  void showAddVoucherDialog() {

    showDialog(
      context: context,
      builder: (_) {

        return AlertDialog(
          title: const Text(
            "Add Voucher",
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [

                TextField(
                  controller:
                  codeController,
                  decoration:
                  const InputDecoration(
                    labelText:
                    "Voucher Code",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller:
                  discountController,
                  keyboardType:
                  TextInputType.number,
                  decoration:
                  const InputDecoration(
                    labelText:
                    "Discount (RM)",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller:
                  minimumController,
                  keyboardType:
                  TextInputType.number,
                  decoration:
                  const InputDecoration(
                    labelText:
                    "Minimum Spend",
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller:
                      descriptionController,
                  decoration:
                      const InputDecoration(
                    labelText:
                        "Description",
                  ),
                ),
              ],
            ),
          ),

          actions: [
            ElevatedButton(
              onPressed: addVoucher,
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteVoucher(
      String docId) async {

    await FirebaseFirestore.instance
        .collection('vouchers')
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.cyan,
        title: const Text(
          "Manage Vouchers",
          style: TextStyle(
            color: Colors.white,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton:
      FloatingActionButton(
        backgroundColor: Colors.cyan,
        onPressed:
        showAddVoucherDialog,
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream:
        FirebaseFirestore.instance
            .collection('vouchers')
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final vouchers =
              snapshot.data!.docs;

          if (vouchers.isEmpty) {
            return const Center(
              child: Text(
                "No vouchers yet",
              ),
            );
          }

          return ListView.builder(
            itemCount: vouchers.length,
            itemBuilder: (context, index) {

              final voucher = vouchers[index];

              final data =
                  voucher.data()
                  as Map<String, dynamic>;

              return Card(
                margin:
                const EdgeInsets.all(12),

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),

                child: ListTile(
                  contentPadding:
                  const EdgeInsets.all(15),

                  leading: CircleAvatar(
                    backgroundColor:
                    Colors.cyan,
                    child: const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                    ),
                  ),

                  title: Text(
                    data["code"],
                    style: const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      const SizedBox(height: 5),

                      Text(
                        "Discount: RM ${data["discount"]}",
                      ),

                      Text(
                        "Minimum Spend: RM ${data["minimumSpend"]}",
                      ),
                    ],
                  ),

                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      deleteVoucher(voucher.id);
                    },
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