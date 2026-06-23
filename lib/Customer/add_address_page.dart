import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddAddressPage extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? data;

  const AddAddressPage({
    super.key,
    this.docId,
    this.data,
  });

  @override
  State<AddAddressPage> createState() =>
      _AddAddressPageState();
}

class _AddAddressPageState
    extends State<AddAddressPage> {
      

  final TextEditingController
      addressController =
      TextEditingController();

  final TextEditingController
      postalController =
      TextEditingController();

  final TextEditingController
      notesController =
      TextEditingController();

  bool isDefault = false;

  String label = "Home";

  @override
  void initState() {
    super.initState();

    if (widget.data != null) {

      addressController.text =
          widget.data!["address"] ?? "";

      postalController.text =
          widget.data!["postalCode"] ?? "";

      notesController.text =
          widget.data!["notes"] ?? "";

      label =
          widget.data!["label"] ?? "Home";

      isDefault =
          widget.data!["default"] ?? false;
    }
  }

  Future<void> saveAddress() async {

    final uid =
        FirebaseAuth.instance
            .currentUser!
            .uid;

  if (widget.docId == null) {

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .add({

      "address":
      addressController.text.trim(),

      "postalCode":
      postalController.text.trim(),

      "notes":
      notesController.text.trim(),

      "label": label,

      "default": isDefault,

      "timestamp":
      FieldValue.serverTimestamp(),
    });

  } else {

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .doc(widget.docId)
        .update({

      "address":
      addressController.text.trim(),

      "postalCode":
      postalController.text.trim(),

      "notes":
      notesController.text.trim(),

      "label": label,

      "default": isDefault,
    });
  }

    Navigator.pop(context);
  }

  Widget buildLabelButton(String text) {

    bool selected = label == text;

    return GestureDetector(

      onTap: () {

        setState(() {

          label = text;
        });
      },

      child: Container(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 12,
        ),

        decoration: BoxDecoration(

          color: selected
              ? const Color.fromARGB(255, 0, 255, 153)
              : Colors.grey.shade200,

          borderRadius:
              BorderRadius.circular(10),
        ),

        child: Text(
          text,

          style: TextStyle(
            color: selected
                ? const Color.fromARGB(255, 26, 11, 11)
                : Colors.black,
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          Colors.grey.shade100,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Color.fromARGB(255, 34, 251, 255),
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          "New Address",

          style: TextStyle(
            color: Colors.black,
            fontWeight:
                FontWeight.w500,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(15),

        child: Column(
          children: [

            // 🔥 ADDRESS CARD
            Container(
              padding:
                  const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Address",

                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,

                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller:
                        addressController,

                    maxLines: 3,

                    decoration:
                        const InputDecoration(

                      hintText:
                          "House No., Building, Street Name",

                      border: InputBorder.none,
                    ),
                  ),

                  const Divider(),

                  TextField(
                    controller:
                        postalController,

                    keyboardType:
                        TextInputType.number,

                    decoration:
                        const InputDecoration(

                      hintText:
                          "Postal Code",

                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 NOTES
            Container(
              padding:
                  const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(20),
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  const Text(
                    "Notes (optional)",

                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller:
                        notesController,

                    maxLines: 4,

                    decoration:
                        const InputDecoration(

                      hintText:
                          "Add any delivery notes",

                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 🔥 DEFAULT + LABEL
            Container(
              padding:
                  const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(20),
              ),

              child: Column(
                children: [

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .spaceBetween,

                    children: [

                      const Text(
                        "Set as Default Address",

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.w500,
                        ),
                      ),

                      Switch(
                        value: isDefault,

                        onChanged: (value) {

                          setState(() {

                            isDefault =
                                value;
                          });
                        },
                      ),
                    ],
                  ),

                  const Divider(),

                  const SizedBox(height: 15),

                  Row(
                    children: [

                      const Text(
                        "Label As:",

                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),

                      const Spacer(),

                      buildLabelButton(
                        "Home",
                      ),

                      const SizedBox(width: 10),

                      buildLabelButton(
                        "Work",
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 🔥 SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor:
                      const Color.fromARGB(255, 73, 242, 197),

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            15),
                  ),
                ),

                onPressed: saveAddress,

                child: const Text(
                  "Submit",

                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}