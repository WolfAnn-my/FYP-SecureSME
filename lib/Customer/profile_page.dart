import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sme_secure_shop/Customer/setting_page.dart';
import 'package:sme_secure_shop/Customer/voucher_page.dart';
import 'package:sme_secure_shop/main.dart';
import 'address_page.dart';
import '../EndPayment/purchase_history.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<DocumentSnapshot> getUserData() async {
    return await FirebaseFirestore.instance
        .collection('users')
        .doc(FirebaseAuth.instance.currentUser!.uid)
        .get();
  }

  void logout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginPage()),
    (route) => false,
  );
}

  Widget buildMenuItem(
      {required IconData icon,
      required String title,
      required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget buildPurchaseItem(
    String title,
    IconData icon, {
    VoidCallback? onTap,
  }) {

    return GestureDetector(
      onTap: onTap,

      child: Column(
        children: [

          Icon(
            icon,
            size: 30,
          ),

          const SizedBox(height: 8),

          Text(title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: getUserData(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var data = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            child: Column(
              children: [

                // 🔥 HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color.fromARGB(255, 54, 114, 244), Color.fromARGB(255, 0, 255, 213)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),

                      Row(
                        children: [
                          CircleAvatar(
                              radius: 30,

                              backgroundImage:
                                  data["image"] != null &&
                                          data["image"]
                                              .toString()
                                              .isNotEmpty
                                      ? NetworkImage(
                                          data["image"],
                                        )
                                      : null,

                              child:
                                  data["image"] == null ||
                                          data["image"]
                                              .toString()
                                              .isEmpty
                                      ? const Icon(
                                          Icons.person,
                                        )
                                      : null,
                            ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data["name"] ?? "User",
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold),
                              ),
                              Text(
                                data["email"] ?? "",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      ElevatedButton(
                        onPressed: () {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EditProfilePage(),
                            ),
                          );
                        },

                        child: const Text("Edit Profile"),
                      ),
                    ],
                  ),
                ),

                // 🧾 PURCHASE SECTION (YOUR HIGHLIGHT 🔥)
                Container(
                  padding: const EdgeInsets.all(15),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("My Purchases",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          buildPurchaseItem(
                            "To Verify",
                            Icons.payment,
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PurchaseHistoryPage(
                                        filterStatus: "pending",
                                      ),
                                ),
                              );
                            },
                          ),

                          buildPurchaseItem(
                            "To Ship",
                            Icons.local_shipping,
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PurchaseHistoryPage(
                                        filterStatus: "shipping",
                                      ),
                                ),
                              );
                            },
                          ),

                          buildPurchaseItem(
                            "To Receive",
                            Icons.inventory,
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PurchaseHistoryPage(
                                        filterStatus: "completed",
                                      ),
                                ),
                              );
                            },
                          ),

                          buildPurchaseItem(
                            "To Cancel",
                            Icons.cancel,
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const PurchaseHistoryPage(
                                        filterStatus: "cancelled",
                                      ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // 📦 MENU LIST
                buildMenuItem(
                  icon: Icons.location_on,
                  title: "My Address",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddressPage(),
                      ),
                    );
                  },
                ),

                buildMenuItem(
                  icon: Icons.history,
                  title: "Purchase History",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PurchaseHistoryPage(),
                      ),
                    );
                  },
                ),

                buildMenuItem(
                  icon: Icons.card_giftcard,
                  title: "My Vouchers",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const VoucherPage(),
                      ),
                    );
                  },
                ),

                buildMenuItem(
                  icon: Icons.settings,
                  title: "Settings",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SettingPage(),
                      ),
                    );
                  },
                ),

                buildMenuItem(
                  icon: Icons.logout,
                  title: "Logout",
                  onTap: () => logout(context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}