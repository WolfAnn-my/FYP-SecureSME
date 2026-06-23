import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'cart_page.dart';
import 'cart_data.dart';

class ProductListPage extends StatefulWidget {
  final String searchText;

  const ProductListPage({
    super.key,
    this.searchText = "",
  });

  @override
  State<ProductListPage> createState() =>
      _ProductListPageState();
}

class _ProductListPageState
    extends State<ProductListPage> {

  // 🔥 ADD TO CART
  void addToCart(
      Map<String, dynamic> product,
      String size,
      String color,
      int quantity,
      ) {

    final index = cart.indexWhere(
          (item) =>
      item["name"] ==
          product["name"] &&
          item["size"] == size &&
          item["color"] == color,
    );

    setState(() {

      if (index >= 0) {

        cart[index]["quantity"] += quantity;

      } else {

        cart.add({

          "name": product["name"],

          "price": product["price"],

          "image": product["images"][0],

          "size": size,

          "color": color,

          "quantity": quantity,
        });
      }
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
        Text("Added to cart"),
      ),
    );
  }

  // 🔥 PRODUCT OPTIONS
  void showProductOptions(
      Map<String, dynamic> product,
      ) {

    List sizes =
        product["sizes"] ?? [];

    List colors =
        product["colors"] ?? [];

    String selectedSize =
    sizes.isNotEmpty
        ? sizes.first
        : "M";

    String selectedColor =
    colors.isNotEmpty
        ? colors.first
        : "Black";

    int quantity = 1;

    showModalBottomSheet(
      context: context,

      isScrollControlled: true,

      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),

      builder: (_) {

        return StatefulBuilder(
          builder:
              (context, setModalState) {

            return Padding(
              padding:
              const EdgeInsets.all(20),

              child: Column(
                mainAxisSize:
                MainAxisSize.min,

                crossAxisAlignment:
                CrossAxisAlignment
                    .start,

                children: [

                  // 🔥 PRODUCT
                  Row(
                    children: [

                      Container(
                        width: 90,
                        height: 90,

                        decoration:
                        BoxDecoration(
                          borderRadius:
                          BorderRadius.circular(
                              15),

                          color:
                          Colors.grey
                              .shade200,

                          image:
                          product["images"][0] !=
                              null &&
                              product["images"][0]
                                  .toString()
                                  .isNotEmpty
                              ? DecorationImage(
                            image:
                            NetworkImage(
                              product[
                              "images"][0],
                            ),

                            fit: BoxFit
                                .cover,
                          )
                              : null,
                        ),

                        child:
                        product["images"][0] ==
                            null ||
                            product["images"][0]
                                .toString()
                                .isEmpty
                            ? const Icon(
                          Icons.image,
                          size: 40,
                        )
                            : null,
                      ),

                      const SizedBox(
                          width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              product["name"],

                              style:
                              const TextStyle(
                                fontWeight:
                                FontWeight
                                    .bold,
                                fontSize:
                                20,
                              ),
                            ),

                            const SizedBox(
                                height: 8),

                            Text(
                              "RM ${(product["price"] as num).toDouble().toStringAsFixed(2)}",

                              style:
                              const TextStyle(
                                color:
                                Colors.cyan,

                                fontWeight:
                                FontWeight
                                    .bold,

                                fontSize:
                                18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 25),

                  // 🔥 SIZE
                  const Text(
                    "Select Size",

                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  Wrap(
                    spacing: 10,

                    children:
                    sizes.map((size) {

                      bool selected =
                          selectedSize ==
                              size;

                      return ChoiceChip(
                        label:
                        Text(size),

                        selected:
                        selected,

                        onSelected:
                            (_) {

                          setModalState(
                                  () {

                                selectedSize =
                                    size;
                              });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(
                      height: 25),

                  // 🔥 COLOR
                  const Text(
                    "Select Color",

                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  Wrap(
                    spacing: 10,

                    children:
                    colors.map((color) {

                      bool selected =
                          selectedColor ==
                              color;

                      return ChoiceChip(
                        label:
                        Text(color),

                        selected:
                        selected,

                        onSelected:
                            (_) {

                          setModalState(
                                  () {

                                selectedColor =
                                    color;
                              });
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(
                      height: 25),

                  // 🔥 QUANTITY
                  Row(
                    children: [

                      const Text(
                        "Quantity",

                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),

                      const Spacer(),

                      IconButton(
                        onPressed: () {

                          if (quantity >
                              1) {

                            setModalState(
                                    () {

                                  quantity--;
                                });
                          }
                        },

                        icon:
                        const Icon(
                          Icons.remove,
                        ),
                      ),

                      Text(
                        quantity.toString(),

                        style:
                        const TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      IconButton(
                        onPressed: () {

                          setModalState(
                                  () {

                                quantity++;
                              });
                        },

                        icon:
                        const Icon(
                          Icons.add,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 25),

                  // 🔥 BUTTON
                  SizedBox(
                    width:
                    double.infinity,

                    height: 55,

                    child:
                    ElevatedButton(
                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                        Colors.cyan,

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                      ),

                      onPressed: () {

                        addToCart(
                          product,
                          selectedSize,
                          selectedColor,
                          quantity,
                        );
                      },

                      child:
                      const Text(
                        "Add To Cart",

                        style:
                        TextStyle(
                          color:
                          Colors.white,

                          fontWeight:
                          FontWeight.bold,

                          fontSize:
                          16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                      height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // 🔥 CART BADGE
  int getCartCount() {

    int total = 0;

    for (var item in cart) {

      total +=
      item["quantity"] as int;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
        const Text("Newest Item"),

        actions: [

          Stack(
            children: [

              IconButton(
                icon: const Icon(
                  Icons.shopping_cart,
                ),

                onPressed: () {

                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          CartPage(
                            cartItems:
                            cart,
                          ),
                    ),
                  );
                },
              ),

              if (getCartCount() > 0)

                Positioned(
                  right: 5,
                  top: 5,

                  child: Container(
                    padding:
                    const EdgeInsets
                        .all(5),

                    decoration:
                    const BoxDecoration(
                      color: Colors.red,
                      shape:
                      BoxShape.circle,
                    ),

                    child: Text(
                      getCartCount()
                          .toString(),

                      style:
                      const TextStyle(
                        color:
                        Colors.white,

                        fontSize:
                        10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      body: StreamBuilder<
          QuerySnapshot>(

        stream:
        FirebaseFirestore
            .instance
            .collection(
            'products')
            .snapshots(),

        builder:
            (context, snapshot) {

          if (!snapshot.hasData) {

            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final products =
              snapshot.data!.docs.where((doc) {

            final data =
                doc.data()
                as Map<String, dynamic>;

            final name =
                data["name"]
                    .toString()
                    .toLowerCase();

            return name.contains(
              widget.searchText,
            );

          }).toList();

          return ListView.builder(
            itemCount:
            products.length,

            itemBuilder:
                (context, index) {

              final product =
              products[index];

              final data =
              product.data()
              as Map<String,
                  dynamic>;

              return Card(
                margin:
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                elevation: 4,

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                      15),
                ),

                child: ListTile(
                  contentPadding:
                  const EdgeInsets
                      .all(12),

                  leading:
                  Container(
                    width: 70,
                    height: 70,

                    decoration:
                    BoxDecoration(
                      color: Colors
                          .grey
                          .shade200,

                      borderRadius:
                      BorderRadius
                          .circular(
                          12),

                      image:
                      data["images"][0] !=
                          null &&
                          data["images"][0]
                              .toString()
                              .isNotEmpty
                          ? DecorationImage(
                        image:
                        NetworkImage(
                          data[
                          "images"][0],
                        ),

                        fit: BoxFit
                            .cover,
                      )
                          : null,
                    ),

                    child:
                    data["images"][0] ==
                        null ||
                        data["images"][0]
                            .toString()
                            .isEmpty
                        ? const Icon(
                      Icons.image,
                      size: 35,
                    )
                        : null,
                  ),

                  title: Text(
                    data["name"] ?? "",

                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  subtitle: Text(
                    "RM ${(data["price"] as num).toDouble().toStringAsFixed(2)}",

                    style:
                    const TextStyle(
                      color:
                      Colors.green,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  trailing:
                  ElevatedButton(
                    style:
                    ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.cyan,

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                            12),
                      ),
                    ),

                    onPressed: () {

                      showProductOptions(
                          data);
                    },

                    child:
                    const Text(
                      "Add",

                      style:
                      TextStyle(
                        color:
                        Colors.white,
                      ),
                    ),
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