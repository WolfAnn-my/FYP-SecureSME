import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageBannerPage
    extends StatefulWidget {

  const ManageBannerPage({
    super.key,
  });

  @override
  State<ManageBannerPage>
      createState() =>
          _ManageBannerPageState();
}

class _ManageBannerPageState
    extends State<ManageBannerPage> {

  File? pickedImage;

  // 📸 PICK IMAGE
  Future<void> pickImage() async {

    final picked =
        await ImagePicker()
            .pickImage(

      source:
          ImageSource.gallery,
    );

    if (picked != null) {

      setState(() {

        pickedImage =
            File(picked.path);
      });
    }
  }

  // ☁ UPLOAD IMAGE
  Future<String> uploadImage()
      async {

    final fileName =
        DateTime.now()
            .millisecondsSinceEpoch
            .toString();

    final ref =
        FirebaseStorage.instance
            .ref()
            .child(
                "banners/$fileName");

    await ref.putFile(
      pickedImage!,
    );

    return await ref
        .getDownloadURL();
  }

  // 💾 SAVE BANNER
  Future<void> saveBanner()
      async {

    if (pickedImage == null) {
      return;
    }

    try {

      final imageUrl =
          await uploadImage();

      await FirebaseFirestore
          .instance
          .collection("banners")
          .add({

        "image": imageUrl,

        "createdAt":
            Timestamp.now(),
      });

      setState(() {

        pickedImage = null;
      });

      ScaffoldMessenger.of(
              context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            "Banner added",
          ),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(
              context)
          .showSnackBar(

        SnackBar(
          content: Text("$e"),
        ),
      );
    }
  }

  // 🗑 DELETE BANNER
  Future<void> deleteBanner(
      String docId) async {

    await FirebaseFirestore
        .instance
        .collection("banners")
        .doc(docId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Manage Banner",
        ),

        backgroundColor:
            Colors.cyan,
      ),

      body: Padding(

        padding:
            const EdgeInsets.all(15),

        child: Column(
          children: [

            // 🖼 PREVIEW
            Container(

              height: 180,
              width: double.infinity,

              decoration: BoxDecoration(

                color:
                    Colors.grey.shade300,

                borderRadius:
                    BorderRadius.circular(
                        15),

                image:
                    pickedImage != null

                        ? DecorationImage(

                            image: FileImage(
                                pickedImage!),

                            fit: BoxFit.cover,
                          )

                        : null,
              ),

              child:
                  pickedImage == null

                      ? const Center(

                          child: Text(
                            "No Banner Selected",
                          ),
                        )

                      : null,
            ),

            const SizedBox(height: 20),

            // 📸 PICK IMAGE
            SizedBox(

              width: double.infinity,

              child: ElevatedButton(

                onPressed:
                    pickImage,

                child: const Text(
                  "Choose Banner Image",
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 💾 SAVE
            SizedBox(

              width: double.infinity,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      Colors.green,
                ),

                onPressed:
                    saveBanner,

                child: const Text(
                  "Save Banner",
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Align(

              alignment:
                  Alignment.centerLeft,

              child: Text(

                "All Banners",

                style: TextStyle(

                  fontSize: 18,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 BANNER LIST
            Expanded(

              child:
                  StreamBuilder<
                      QuerySnapshot>(

                stream:
                    FirebaseFirestore
                        .instance
                        .collection(
                            "banners")
                        .orderBy(
                          "createdAt",
                          descending: true,
                        )
                        .snapshots(),

                builder:
                    (context,
                        snapshot) {

                  if (!snapshot
                      .hasData) {

                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  final banners =
                      snapshot.data!.docs;

                  if (banners
                      .isEmpty) {

                    return const Center(
                      child: Text(
                        "No banners",
                      ),
                    );
                  }

                  return ListView.builder(

                    itemCount:
                        banners.length,

                    itemBuilder:
                        (context,
                            index) {

                      final doc =
                          banners[index];

                      final data =
                          doc.data()
                              as Map<
                                  String,
                                  dynamic>;

                      return Card(

                        margin:
                            const EdgeInsets.only(
                          bottom: 12,
                        ),

                        child: Column(
                          children: [

                            ClipRRect(

                              borderRadius:
                                  const BorderRadius.vertical(
                                top:
                                    Radius.circular(
                                        12),
                              ),

                              child:
                                  Image.network(

                                data["image"],

                                height: 150,

                                width:
                                    double.infinity,

                                fit:
                                    BoxFit.cover,
                              ),
                            ),

                            Padding(

                              padding:
                                  const EdgeInsets.all(
                                      10),

                              child: Row(

                                mainAxisAlignment:
                                    MainAxisAlignment.end,

                                children: [

                                  IconButton(

                                    icon:
                                        const Icon(
                                      Icons.delete,

                                      color:
                                          Colors.red,
                                    ),

                                    onPressed:
                                        () {

                                      deleteBanner(
                                        doc.id,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}