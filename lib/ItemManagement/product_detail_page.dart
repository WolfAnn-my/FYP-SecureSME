import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';


class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailPage> createState() =>
      _ProductDetailPageState();
}

class _ProductDetailPageState
    extends State<ProductDetailPage> {

  String selectedSize = "";
  String selectedColor = "";

  @override
  Widget build(BuildContext context) {

    double price =
    (widget.product["price"] as num).toDouble();

    List sizes =
        widget.product["sizes"] ?? [];

    List colors =
        widget.product["colors"] ?? [];

    List images =
    widget.product["images"] ?? [];

    print(images.length);

    String image =
        images.isNotEmpty
            ? images[0]
            : "";

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.product["name"],
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(15),

        child: SizedBox(
          height: 55,

          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(15),
              ),
            ),

            onPressed: () {

              // 🚫 REQUIRE SIZE
              if (selectedSize.isEmpty) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content:
                    Text("Select size"),
                  ),
                );
                return;
              }

              // 🚫 REQUIRE COLOR
              if (selectedColor.isEmpty) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content:
                    Text("Select color"),
                  ),
                );
                return;
              }

              // ✅ RETURN PRODUCT DATA
              Navigator.pop(context, {
                "name": widget.product["name"],
                "price": price,
                "image": images[0],
                "size": selectedSize,
                "color": selectedColor,
                "quantity": 1,
              });
            },

            child: const Text(
              "Add To Cart",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // 🔥 PRODUCT IMAGE
            SizedBox(

              height: 320,

              child: CarouselSlider.builder(

                itemCount:
                    images.length,

                options:
                    CarouselOptions(

                  height: 320,

                  viewportFraction: 1,

                  enableInfiniteScroll: false,
                ),

                itemBuilder:
                    (
                      context,
                      index,
                      realIndex,
                    ) {

                  return Container(

                    width: double.infinity,

                    decoration: BoxDecoration(

                      image: DecorationImage(

                        image: NetworkImage(
                          images[index],
                        ),

                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding:
              const EdgeInsets.all(16),

              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  // 🔥 PRODUCT NAME
                  Text(
                    widget.product["name"],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 💰 PRICE
                  Text(
                    "RM ${price.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 22,
                      color: Colors.cyan,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 📝 DESCRIPTION
                  const Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    widget.product["description"] ??
                        "No description",
                    style: TextStyle(
                      color:
                      Colors.grey.shade700,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 📏 SIZE
                  const Text(
                    "Select Size",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 10,

                    children: sizes.map((size) {

                      bool selected =
                          selectedSize == size;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSize = size;
                          });
                        },

                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),

                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.cyan
                                : Colors.white,

                            borderRadius:
                            BorderRadius.circular(
                                10),

                            border: Border.all(
                              color: selected
                                  ? Colors.cyan
                                  : Colors.grey,
                            ),
                          ),

                          child: Text(
                            size,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.black,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  // 🎨 COLOR
                  const Text(
                    "Select Color",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 10,

                    children: colors.map((color) {

                      bool selected =
                          selectedColor == color;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = color;
                          });
                        },

                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),

                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.cyan
                                : Colors.white,

                            borderRadius:
                            BorderRadius.circular(
                                10),

                            border: Border.all(
                              color: selected
                                  ? Colors.cyan
                                  : Colors.grey,
                            ),
                          ),

                          child: Text(
                            color,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : Colors.black,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}