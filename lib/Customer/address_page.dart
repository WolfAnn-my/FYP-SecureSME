import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_address_page.dart';

class AddressPage extends StatelessWidget {
  const AddressPage({super.key});

  // ➕ ADD ADDRESS
  void addAddress(BuildContext context) {

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) =>
            const AddAddressPage(),
      ),
    );
  }

  // ✏️ EDIT ADDRESS
  void editAddress(
      BuildContext context,
      String docId,
      String currentAddress,
      ) {
    TextEditingController controller =
    TextEditingController(text: currentAddress);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Address"),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .collection('addresses')
                  .doc(docId)
                  .update({
                "address": controller.text.trim(),
              });

              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  // 🗑 DELETE ADDRESS
  void deleteAddress(String docId) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .collection('addresses')
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Address"),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 64, 181, 187),
        onPressed: () => addAddress(context),
        child: const Icon(Icons.add),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .collection('addresses')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final addresses = snapshot.data!.docs;

          if (addresses.isEmpty) {
            return const Center(
              child: Text("No address found"),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final doc = addresses[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),

                  leading: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 30,
                  ),

                  title: Text(
                    data["address"],
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // ✏️ EDIT
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                        ),
                        onPressed: () {

                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) =>
                                  AddAddressPage(
                                docId: doc.id,
                                data: data,
                              ),
                            ),
                          );
                        },
                      ),

                      // 🗑 DELETE
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () => deleteAddress(doc.id),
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