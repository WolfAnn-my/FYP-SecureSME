import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sme_secure_shop/ItemManagement/cart_page.dart';
import 'product_detail_page.dart';
import 'cart_data.dart';
import 'package:carousel_slider/carousel_slider.dart';


class MallPage extends StatefulWidget {
  const MallPage({super.key});

  @override
  State<MallPage> createState() => _MallPageState();
}

class _MallPageState extends State<MallPage> {

  String selectedCategory = "All";
  

  void addToCart(Map<String, dynamic> product,int quantity) {
  
    final index = cart.indexWhere(
          (item) =>
      item["name"] == product["name"] &&
          item["size"] == product["size"] &&
          item["color"] == product["color"],
    );

    setState(() {

      if (index >= 0) {
        cart[index]["quantity"] += quantity;
      } else {
        cart.add(product);
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    Query productsQuery =
    FirebaseFirestore.instance.collection('products');

    // 🔥 FILTER CATEGORY
    if (selectedCategory != "All") {
      productsQuery = productsQuery.where(
        "category",
        isEqualTo: selectedCategory,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fashion Show"),
        backgroundColor:
        const Color.fromARGB(255, 74, 173, 206),

        actions: [

          // 🛒 CART
          Stack(
            children: [

              IconButton(
                icon: const Icon(Icons.shopping_cart),

                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartPage(
                            cartItems: cart,
                          ),
                    ),
                  );
                },
              ),

              if (cart.isNotEmpty)
                Positioned(
                  right: 5,
                  top: 5,

                  child: Container(
                    padding: const EdgeInsets.all(5),

                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),

                    child: Text(
                      cart.length.toString(),

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // 🔥 BANNER
            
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


            // 🔥 CATEGORY
            Padding(
              padding:
              const EdgeInsets.symmetric(
                  horizontal: 10),

              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceAround,

                children: [

                  CategoryIcon(
                    icon: Icons.all_inbox,
                    label: "All",
                    selected:
                    selectedCategory == "All",

                    onTap: () {
                      setState(() {
                        selectedCategory = "All";
                      });
                    },
                  ),

                  CategoryIcon(
                    icon: Icons.checkroom,
                    label: "T-Shirts",
                    selected:
                    selectedCategory ==
                        "T-Shirts",

                    onTap: () {
                      setState(() {
                        selectedCategory =
                        "T-Shirts";
                      });
                    },
                  ),

                  CategoryIcon(
                    icon: Icons.dry_cleaning,
                    label: "Hoodies",
                    selected:
                    selectedCategory ==
                        "Hoodies",

                    onTap: () {
                      setState(() {
                        selectedCategory =
                        "Hoodies";
                      });
                    },
                  ),

                  CategoryIcon(
                    icon: Icons.accessibility_new,
                    label: "Pants",
                    selected:
                    selectedCategory ==
                        "Pants",

                    onTap: () {
                      setState(() {
                        selectedCategory =
                        "Pants";
                      });
                    },
                  ),

                  CategoryIcon(
                    icon: Icons.woman,
                    label: "Dress",
                    selected:
                    selectedCategory ==
                        "Dress",

                    onTap: () {
                      setState(() {
                        selectedCategory =
                        "Dress";
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 TITLE
            const Padding(
              padding:
              EdgeInsets.symmetric(
                  horizontal: 10),

              child: Text(
                "Popular Products",

                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 PRODUCTS
            StreamBuilder<QuerySnapshot>(
              stream:
              productsQuery.snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final products =
                    snapshot.data!.docs;

                if (products.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding:
                      EdgeInsets.all(30),
                      child: Text(
                        "No products found",
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,

                  physics:
                  const NeverScrollableScrollPhysics(),

                  itemCount: products.length,

                  gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                  ),

                  itemBuilder:
                      (context, index) {

                    final data =
                    products[index].data()
                    as Map<String,
                        dynamic>;

                    double price =
                    (data["price"]
                    as num)
                        .toDouble();

                    String imageUrl =
                        data["images"] != null &&
                                data["images"]
                                    .isNotEmpty

                            ? data["images"][0]

                            : "";

                    return GestureDetector(

                      // 🔥 OPEN DETAIL PAGE
                      onTap: () async {

                        final result =
                        await Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailPage(
                                  product: data,
                                ),
                          ),
                        );

                        // 🔥 ADD TO CART
                        if (result != null) {

                          addToCart(
                          result,
                          1,
                          );

                          ScaffoldMessenger.of(
                              context)
                              .showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Added to cart",
                              ),
                            ),
                          );
                        }
                      },

                      child: Card(
                        margin:
                        const EdgeInsets.all(8),

                        elevation: 3,

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              12),
                        ),

                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            // 🖼 IMAGE
                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                const BorderRadius.vertical(
                                  top:
                                  Radius.circular(
                                      12),
                                ),

                                child:
                                imageUrl.isNotEmpty
                                    ? Image.network(
                                  imageUrl,
                                  width: double
                                      .infinity,
                                  fit: BoxFit
                                      .cover,

                                  errorBuilder:
                                      (
                                      context,
                                      error,
                                      stackTrace) {
                                    return const Icon(
                                      Icons
                                          .broken_image,
                                    );
                                  },
                                )
                                    : const Center(
                                  child: Icon(
                                    Icons
                                        .image,
                                    size: 60,
                                  ),
                                ),
                              ),
                            ),

                            Padding(
                              padding:
                              const EdgeInsets.all(
                                  8),

                              child: Text(
                                data["name"] ??
                                    "",

                                maxLines: 1,

                                overflow:
                                TextOverflow
                                    .ellipsis,

                                style:
                                const TextStyle(
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                ),
                              ),
                            ),

                            Padding(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal:
                                  8),

                              child: Text(
                                "RM ${price.toStringAsFixed(2)}",

                                style:
                                const TextStyle(
                                  color: Colors
                                      .cyan,
                                  fontWeight:
                                  FontWeight
                                      .bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),

                            const SizedBox(
                                height: 10),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// 🔥 CATEGORY
class CategoryIcon extends StatelessWidget {

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const CategoryIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: onTap,

      child: Column(
        children: [

          CircleAvatar(
            radius: 25,

            backgroundColor:
            selected
                ? Colors.cyan
                : const Color.fromARGB(
                255,
                48,
                64,
                139),

            child: Icon(
              icon,

              color: selected
                  ? Colors.white
                  : const Color.fromARGB(
                  255,
                  72,
                  215,
                  244),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            label,

            style: TextStyle(
              fontSize: 12,

              fontWeight: selected
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}