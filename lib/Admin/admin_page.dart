import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {

  // 🔥 DELETE PRODUCT
  void deleteProduct(String id) async {
    await FirebaseFirestore.instance
        .collection('products')
        .doc(id)
        .delete();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Product deleted"),
      ),
    );
  }

  // 🔥 ADD / EDIT PRODUCT
  void showProductDialog({
    String? docId,
    Map<String, dynamic>? oldData,
  }) {

    final nameController = TextEditingController(
      text: oldData?["name"] ?? "",
    );

    final priceController = TextEditingController(
      text: oldData?["price"]?.toString() ?? "",
    );

    final descriptionController =
    TextEditingController(
      text: oldData?["description"] ?? "",
    );

    final stockController =
    TextEditingController(
      text: oldData?["stock"]?.toString() ?? "",
    );

    String selectedCategory =
        oldData?["category"] ?? "T-Shirts";

    List selectedSizes =
        oldData?["sizes"] ?? [];

    List selectedColors =
        oldData?["colors"] ?? [];

    List<File> pickedImages = [];

    List imageUrls =
        oldData?["images"] ?? [];

    final List categories = [
      "T-Shirts",
      "Hoodies",
      "Pants",
      "Dress",
      "Shoes",
    ];

    final List sizes = [
      "S",
      "M",
      "L",
      "XL",
      "XXL",
    ];

    final List colors = [
      "Black",
      "White",
      "Blue",
      "Grey",
      "Red",
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,

      builder: (_) {

        return StatefulBuilder(
          builder: (context, setModalState) {

            Future<void> pickImages()
            async {

              final pickedFiles =
                  await ImagePicker()
                      .pickMultiImage();

              if (pickedFiles.isNotEmpty) {

                setModalState(() {

                  pickedImages =
                      pickedFiles
                          .map(
                            (e) =>
                                File(e.path),
                          )
                          .toList();
                });
              }
            }

            Future<List<String>>
            uploadImages() async {

              List<String> urls = [];

              for (var image
                  in pickedImages) {

                final fileName =
                    DateTime.now()
                        .millisecondsSinceEpoch
                        .toString();

                final ref =
                    FirebaseStorage.instance
                        .ref()
                        .child(
                          "products/$fileName",
                        );

                await ref.putFile(image);

                final url =
                    await ref.getDownloadURL();

                urls.add(url);
              }

              return urls;
            }



            return Container(
              height:
              MediaQuery.of(context)
                  .size
                  .height *
                  0.92,

              padding:
              const EdgeInsets.all(20),

              decoration:
              const BoxDecoration(
                color: Colors.white,

                borderRadius:
                BorderRadius.vertical(
                  top:
                  Radius.circular(25),
                ),
              ),

              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Center(
                      child: Container(
                        width: 60,
                        height: 5,

                        decoration:
                        BoxDecoration(
                          color:
                          Colors.grey.shade300,

                          borderRadius:
                          BorderRadius.circular(
                              10),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    Text(
                      docId == null
                          ? "Add Product"
                          : "Edit Product",

                      style:
                      const TextStyle(
                        fontSize: 28,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                        height: 25),

                    // 🔥 IMAGE
                    Center(
                      child: Column(
                        children: [

                          SizedBox(

                            height: 120,

                            child: ListView.builder(

                              scrollDirection:
                                  Axis.horizontal,

                              itemCount:
                                  pickedImages.isNotEmpty

                                      ? pickedImages.length

                                      : imageUrls.length,

                              itemBuilder:
                                  (context, index) {

                                return Container(

                                  width: 120,

                                  margin:
                                      const EdgeInsets.only(
                                          right: 10),

                                  decoration: BoxDecoration(

                                    color:
                                        Colors.grey.shade200,

                                    borderRadius:
                                        BorderRadius.circular(
                                            15),

                                    image: DecorationImage(

                                      image:
                                          pickedImages.isNotEmpty

                                              ? FileImage(
                                                  pickedImages[index],
                                                )

                                              : NetworkImage(
                                                  imageUrls[index],
                                                ) as ImageProvider,

                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(
                              height: 15),

                          ElevatedButton.icon(
                            style:
                            ElevatedButton.styleFrom(
                              backgroundColor:
                              Colors
                                  .cyan,

                              shape:
                              RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(
                                    15),
                              ),
                            ),

                            onPressed:
                            pickImages,

                            icon:
                            const Icon(
                              Icons
                                  .image,
                              color: Colors
                                  .white,
                            ),

                            label:
                            const Text(
                              "Pick Image",

                              style:
                              TextStyle(
                                color: Colors
                                    .white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                        height: 25),

                    // 🔥 NAME
                    TextField(
                      controller:
                      nameController,

                      decoration:
                      InputDecoration(
                        labelText:
                        "Product Name",

                        prefixIcon:
                        const Icon(Icons
                            .shopping_bag),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    // 🔥 PRICE
                    TextField(
                      controller:
                      priceController,

                      keyboardType:
                      TextInputType
                          .number,

                      decoration:
                      InputDecoration(
                        labelText:
                        "Price",

                        prefixText:
                        "RM ",

                        prefixIcon:
                        const Icon(Icons
                            .attach_money),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    // 🔥 STOCK
                    TextField(
                      controller:
                      stockController,

                      keyboardType:
                      TextInputType
                          .number,

                      decoration:
                      InputDecoration(
                        labelText:
                        "Stock",

                        prefixIcon:
                        const Icon(Icons
                            .inventory),

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 18),

                    // 🔥 CATEGORY
                    DropdownButtonFormField<String>(
                      value: selectedCategory,

                      items: categories.map((category) {

                        return DropdownMenuItem<String>(
                          value: category,

                          child: Text(category),
                        );

                      }).toList(),

                      onChanged: (value) {

                        setModalState(() {

                          selectedCategory = value!;
                        });
                      },

                      decoration: InputDecoration(
                        labelText: "Category",

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    // 🔥 DESCRIPTION
                    TextField(
                      controller:
                      descriptionController,

                      maxLines: 4,

                      decoration:
                      InputDecoration(
                        labelText:
                        "Description",

                        alignLabelWithHint:
                        true,

                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 25),

                    // 🔥 SIZES
                    const Text(
                      "Available Sizes",

                      style:
                      TextStyle(
                        fontWeight:
                        FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    Wrap(
                      spacing: 10,

                      children:
                      sizes.map((size) {

                        bool selected =
                        selectedSizes
                            .contains(
                            size);

                        return FilterChip(
                          label:
                          Text(size),

                          selected:
                          selected,

                          onSelected:
                              (value) {

                            setModalState(
                                    () {

                                  if (value) {

                                    selectedSizes
                                        .add(
                                        size);
                                  } else {

                                    selectedSizes
                                        .remove(
                                        size);
                                  }
                                });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(
                        height: 25),

                    // 🔥 COLORS
                    const Text(
                      "Available Colors",

                      style:
                      TextStyle(
                        fontWeight:
                        FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    Wrap(
                      spacing: 10,

                      children:
                      colors.map((color) {

                        bool selected =
                        selectedColors
                            .contains(
                            color);

                        return FilterChip(
                          label:
                          Text(color),

                          selected:
                          selected,

                          onSelected:
                              (value) {

                            setModalState(
                                    () {

                                  if (value) {

                                    selectedColors
                                        .add(
                                        color);
                                  } else {

                                    selectedColors
                                        .remove(
                                        color);
                                  }
                                });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(
                        height: 35),

                    // 🔥 SAVE BUTTON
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

                        onPressed:
                            () async {

                            List<String> uploadedUrls =
                                imageUrls.cast<String>();

                            if (pickedImages
                                .isNotEmpty) {

                              uploadedUrls =
                                  await uploadImages();
                            }
                            final productData =
                            {
                            "name":
                            nameController
                                .text,

                            "price":
                            double.parse(
                              priceController
                                  .text,
                            ),

                            "description":
                            descriptionController
                                .text,

                            "category":
                            selectedCategory,

                            "sizes":
                            selectedSizes,

                            "colors":
                            selectedColors,

                            "stock":
                            int.parse(
                              stockController
                                  .text,
                            ),

                            "images": uploadedUrls,
                          };

                          if (docId ==
                              null) {

                            await FirebaseFirestore
                                .instance
                                .collection(
                                'products')
                                .add(
                                productData);
                          } else {

                            await FirebaseFirestore
                                .instance
                                .collection(
                                'products')
                                .doc(docId)
                                .update(
                                productData);
                          }

                          Navigator.pop(
                              context);

                          ScaffoldMessenger
                              .of(context)
                              .showSnackBar(
                            SnackBar(
                              content: Text(
                                docId ==
                                    null
                                    ? "Product added"
                                    : "Product updated",
                              ),
                            ),
                          );
                        },

                        child: Text(
                          docId == null
                              ? "Add Product"
                              : "Update Product",

                          style:
                          const TextStyle(
                            color:
                            Colors.white,
                            fontSize:
                            16,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 30),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF5F5F5),

      appBar: AppBar(
        backgroundColor:
        Colors.cyan,

        elevation: 0,

        title: const Text(
          "Manage Products",

          style: TextStyle(
            color: Colors.white,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      floatingActionButton:
      FloatingActionButton(
        backgroundColor:
        Colors.cyan,

        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),

        onPressed: () {
          showProductDialog();
        },
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream:
        FirebaseFirestore.instance
            .collection('products')
            .snapshots(),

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
              child:
              Text("No products"),
            );
          }

          return ListView.builder(
            padding:
            const EdgeInsets.all(15),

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

              double price =
              (data["price"]
              as num)
                  .toDouble();

              return Card(
                elevation: 3,

                margin:
                const EdgeInsets.only(
                    bottom: 15),

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(
                      18),
                ),

                child: Padding(
                  padding:
                  const EdgeInsets.all(
                      12),

                  child: Row(
                    children: [

                      // 🔥 IMAGE
                      Container(
                        width: 90,
                        height: 90,

                        decoration:
                        BoxDecoration(
                          color: Colors
                              .grey
                              .shade200,

                          borderRadius:
                          BorderRadius.circular(
                              15),

                          image:
                          data["images"] != null &&
                                  data["images"]
                                      .isNotEmpty

                              ? DecorationImage(

                                  image: NetworkImage(
                                    data["images"][0],
                                  ),

                                  fit: BoxFit.cover,
                                )

                              : null,
                        ),

                        child:
                        data["images"] ==
                            null ||
                            data["images"]
                                .isEmpty
                            ? const Icon(
                          Icons.image,
                          size: 45,
                          color:
                          Colors.grey,
                        )
                            : null,
                      ),

                      const SizedBox(
                          width: 15),

                      // 🔥 DETAILS
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                          children: [

                            Text(
                              data["name"] ??
                                  "",

                              style:
                              const TextStyle(
                                fontWeight:
                                FontWeight
                                    .bold,
                                fontSize:
                                18,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              "RM ${price.toStringAsFixed(2)}",

                              style:
                              const TextStyle(
                                color: Colors
                                    .cyan,
                                fontWeight:
                                FontWeight
                                    .bold,
                                fontSize:
                                16,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              data["category"] ??
                                  "",

                              style:
                              TextStyle(
                                color: Colors
                                    .grey
                                    .shade600,
                              ),
                            ),

                            const SizedBox(
                                height: 6),

                            Text(
                              "Stock: ${data["stock"]}",

                              style:
                              TextStyle(
                                color: Colors
                                    .grey
                                    .shade700,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 🔥 ACTIONS
                      Column(
                        children: [

                          IconButton(
                            icon:
                            const Icon(
                              Icons.edit,
                              color:
                              Colors.blue,
                            ),

                            onPressed: () {

                              showProductDialog(
                                docId:
                                product.id,

                                oldData:
                                data,
                              );
                            },
                          ),

                          IconButton(
                            icon:
                            const Icon(
                              Icons.delete,
                              color:
                              Colors.red,
                            ),

                            onPressed: () {
                              deleteProduct(
                                  product.id);
                            },
                          ),
                        ],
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