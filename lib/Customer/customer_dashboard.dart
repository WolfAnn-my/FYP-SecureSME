import 'package:flutter/material.dart';
import 'package:sme_secure_shop/Customer/notification_page.dart';
import 'package:sme_secure_shop/Customer/voucher_page.dart';
import 'package:sme_secure_shop/ItemManagement/product_list_page.dart';
import 'package:sme_secure_shop/ItemManagement/mall_page.dart';
import 'package:sme_secure_shop/Customer/profile_page.dart';
import 'customer_support_page.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../main.dart';
import 'dart:async';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Timer? sessionTimer;
  int _selectedIndex = 0;
  String searchText = "";

  @override
  void initState() {
    super.initState();

    startSessionTimer();
  }

  final List<Widget> _pages = [
    const ProductListPage(), // your products page
    const MallPage(),
    const Center(child: Text("Live Page")),
    const NotificationPage(),
    const ProfilePage(),
  ];

  void startSessionTimer() {

  sessionTimer?.cancel();

  sessionTimer = Timer(
    const Duration(minutes: 5),

    () async {

      await FirebaseAuth.instance
          .signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,

        MaterialPageRoute(
          builder: (_) =>
              const LoginPage(),
        ),

        (route) => false,
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            "Session expired",
          ),
        ),
      );
    },
  );
}

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {

    sessionTimer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(

  behavior:
      HitTestBehavior.translucent,

  onTap: () {

    startSessionTimer();
   
  },

  child: Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 133, 228, 231),
        title: Container(
          height: 40,

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.circular(20),
          ),

          child: TextField(

            onChanged: (value) {

              setState(() {

                searchText =
                    value.toLowerCase();
              });
            },

            decoration: const InputDecoration(
              hintText: "Search product...",

              prefixIcon:
                  Icon(Icons.search),

              border: InputBorder.none,
            ),
          ),
        ),
        actions: [

          IconButton(
            icon: const Icon(Icons.chat),

            onPressed: () {

              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (_) =>
                      const CustomerSupportPage(),
                ),
              );
            },
          ),

          const SizedBox(width: 10),
        ],
      ),

      // 🔥 BODY
      body: _selectedIndex == 0
          ? SingleChildScrollView(
              child: Column(
                children: [

                  // 🔥 PROMO BANNER
                  Padding(

                    padding:
                        const EdgeInsets.all(10),

                    child: SizedBox(

                      height: 180,

                      child:
                          StreamBuilder<QuerySnapshot>(

                        stream:
                            FirebaseFirestore
                                .instance
                                .collection(
                                    "banners")
                                .snapshots(),

                        builder:
                            (context, snapshot) {

                          if (!snapshot.hasData) {

                            return const Center(
                              child:
                                  CircularProgressIndicator(),
                            );
                          }

                          final banners =
                              snapshot.data!.docs;

                          if (banners.isEmpty) {

                            return Container(

                              decoration: BoxDecoration(

                                color:
                                    Colors.grey.shade300,

                                borderRadius:
                                    BorderRadius.circular(
                                        15),
                              ),

                              child: const Center(
                                child: Text(
                                  "No Banner",
                                ),
                              ),
                            );
                          }

                          return CarouselSlider.builder(

                            itemCount:
                                banners.length,

                            options:
                                CarouselOptions(

                              height: 180,

                              autoPlay: true,

                              viewportFraction: 1,
                            ),

                            itemBuilder:
                                (
                                  context,
                                  index,
                                  realIndex,
                                ) {

                              final data =
                                  banners[index]
                                          .data()
                                      as Map<String,
                                          dynamic>;

                              return ClipRRect(

                                borderRadius:
                                    BorderRadius.circular(
                                        15),

                                child:
                                    Image.network(

                                  data["image"],

                                  fit: BoxFit.cover,

                                  width:
                                      double.infinity,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // 🔥 FEATURES ROW
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [

                      _FeatureIcon(
                        icon: Icons.local_shipping,
                        label: "Free Ship",

                        onTap: () {

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            const SnackBar(
                              content:
                              Text("Free Shipping Activated"),
                            ),
                          );
                        },
                      ),

                      _FeatureIcon(
                        icon: Icons.star,
                        label: "VIP",

                        onTap: () {

                          ScaffoldMessenger.of(context)
                              .showSnackBar(

                            const SnackBar(
                              content:
                              Text("VIP Discount Activated"),
                            ),
                          );
                        },
                      ),

                      _FeatureIcon(
                        icon: Icons.card_giftcard,
                        label: "Voucher",

                        onTap: () {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const VoucherPage(),
                            ),
);
                        },
                      ),
                    ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 🔥 PRODUCT SECTION TITLE
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Popular Products",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 🔥 PRODUCT LIST (reuse your Firestore page)
                  SizedBox(
                    height: 500,
                    child: ProductListPage(
                      searchText: searchText,
                    ),
                  ),
                ],
              ),
            )
          : _pages[_selectedIndex],

      // 🔴 BOTTOM NAV BAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color.fromARGB(255, 61, 178, 178),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: "Mall"),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle), label: "Live"),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: "Notif"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Me"),
        ],
      ),
  ),
    );
  }
}

// 🔹 FEATURE ICON WIDGET
class _FeatureIcon extends StatelessWidget {

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _FeatureIcon({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(

      onTap: onTap,

      child: Column(
        children: [

          CircleAvatar(
            radius: 28,

            backgroundColor:
            const Color.fromARGB(
                255,
                85,
                101,
                193),

            child: Icon(
              icon,

              color:
              const Color.fromARGB(
                  255,
                  92,
                  208,
                  225),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            label,

            style: const TextStyle(
              fontSize: 13,
              fontWeight:
              FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}