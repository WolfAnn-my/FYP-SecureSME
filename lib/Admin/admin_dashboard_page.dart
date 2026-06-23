import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sme_secure_shop/Admin/manage_order_page.dart';
import 'package:sme_secure_shop/Admin/manage_voucher_page.dart';
import 'manage_banner_page.dart';

import '../main.dart';
import 'admin_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  // 🔥 LOGOUT
  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
          (route) => false,
    );
  }

  // 🔥 DASHBOARD CARD
  Widget buildDashboardCard({
    required String title,
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),

        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          CircleAvatar(
            backgroundColor:
            color.withOpacity(0.15),

            child: Icon(
              icon,
              color: color,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            value,

            style: const TextStyle(
              fontSize: 20,
              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            title,

            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 MENU TILE
  Widget buildMenuTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,

      margin: const EdgeInsets.only(
        bottom: 12,
      ),

      shape: RoundedRectangleBorder(
        borderRadius:
        BorderRadius.circular(12),
      ),

      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
          Colors.cyan.withOpacity(0.15),

          child: Icon(
            icon,
            color: Colors.cyan,
          ),
        ),

        title: Text(
          title,

          style: const TextStyle(
            fontWeight: FontWeight.w500,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 18,
        ),

        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF5F5F5),

      appBar: AppBar(
        elevation: 0,

        backgroundColor: Colors.cyan,

        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      drawer: Drawer(
        child: Column(
          children: [

            // 🔥 HEADER
            UserAccountsDrawerHeader(
              decoration:
              const BoxDecoration(
                color: Colors.cyan,
              ),

              accountName: const Text(
                "Administrator",
              ),

              accountEmail: const Text(
                "smeadmin1@gmail.com",
              ),

              currentAccountPicture:
              const CircleAvatar(
                backgroundColor:
                Colors.white,

                child: Icon(
                  Icons.admin_panel_settings,
                  size: 40,
                  color: Colors.cyan,
                ),
              ),
            ),

            // 🔹 MENU
            ListTile(
              leading:
              const Icon(Icons.dashboard),

              title:
              const Text("Dashboard"),

              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading:
              const Icon(Icons.shopping_bag),

              title:
              const Text("Manage Products"),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const AdminPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading:
              const Icon(Icons.receipt_long),

              title:
              const Text("Manage Orders"),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ManageOrdersPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading:
              const Icon(Icons.discount),

              title:
              const Text("Manage Vouchers"),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ManageVoucherPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading:
              const Icon(Icons.campaign),

              title:
              const Text("Manage Advertisement"),

              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ManageBannerPage(),
                  ),
                );
              },
            ),

            

            const Spacer(),

            ListTile(
              leading:
              const Icon(Icons.logout),

              title:
              const Text("Logout"),

              onTap: () =>
                  logout(context),
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(15),

        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              const Text(
                "Overview",

                style: TextStyle(
                  fontSize: 24,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // 🔥 FIREBASE STATS
              StreamBuilder<QuerySnapshot>(
                stream:
                FirebaseFirestore.instance
                    .collection(
                    'products')
                    .snapshots(),

                builder:
                    (context, productSnap) {

                  int totalProducts =
                      productSnap.data?.docs
                          .length ??
                          0;

                  return StreamBuilder<
                      QuerySnapshot>(
                    stream:
                    FirebaseFirestore
                        .instance
                        .collection(
                        'payments')
                        .snapshots(),

                    builder:
                        (context,
                        orderSnap) {

                      int totalOrders =
                          orderSnap
                              .data
                              ?.docs
                              .length ??
                              0;

                      double revenue =
                      0;

                      if (orderSnap
                          .hasData) {

                        for (var doc
                        in orderSnap
                            .data!
                            .docs) {

                          final data =
                          doc.data()
                          as Map<
                              String,
                              dynamic>;

                          revenue +=
                              (data["total"]
                              as num?)
                                  ?.toDouble() ??
                                  0;
                        }
                      }

                      return GridView.count(
                        shrinkWrap: true,

                        physics:
                        const NeverScrollableScrollPhysics(),

                        crossAxisCount:
                        2,

                        crossAxisSpacing:
                        15,

                        mainAxisSpacing:
                        15,

                        childAspectRatio:
                        1.05,

                        children: [

                          buildDashboardCard(
                            title:
                            "Products",

                            icon:
                            Icons.shopping_bag,

                            color:
                            Colors.blue,

                            value:
                            totalProducts
                                .toString(),
                          ),

                          buildDashboardCard(
                            title:
                            "Orders",

                            icon:
                            Icons.receipt_long,

                            color:
                            Colors.orange,

                            value:
                            totalOrders
                                .toString(),
                          ),

                          buildDashboardCard(
                            title:
                            "Revenue",

                            icon:
                            Icons.attach_money,

                            color:
                            Colors.green,

                            value:
                            "RM ${revenue.toStringAsFixed(0)}",
                          ),

                          buildDashboardCard(
                            title:
                            "Customers",

                            icon:
                            Icons.people,

                            color:
                            Colors.purple,

                            value:
                            "Active",
                          ),
                        ],
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 30),

              const Text(
                "Management",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              buildMenuTile(
                context: context,

                icon:
                Icons.shopping_bag,

                title:
                "Manage Products",

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const AdminPage(),
                    ),
                  );
                },
              ),

              buildMenuTile(
                context: context,

                icon:
                Icons.receipt_long,

                title:
                "Manage Orders",

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const ManageOrdersPage(),
                    ),
                  );
                },
              ),

              buildMenuTile(
                context: context,

                icon:
                Icons.discount,

                title:
                "Manage Vouchers",

                onTap: () {
                  Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const ManageVoucherPage(),
                  ),
                );
                },
              ),

              buildMenuTile(
                context: context,

                icon:
                    Icons.campaign,

                title:
                    "Manage Advertisement",

                onTap: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) =>
                          const ManageBannerPage(),
                    ),
                  );
                },
              ),

             
            ],
          ),
        ),
      ),
    );
  }
}