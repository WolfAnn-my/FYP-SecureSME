import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() =>
      _EditProfilePageState();
}

class _EditProfilePageState
    extends State<EditProfilePage> {

  final nameController =
      TextEditingController();

  final emailController =
      TextEditingController();

  final phoneController =
      TextEditingController();

  File? selectedImage;

  final picker = ImagePicker();

  String imageUrl = "";

  bool isLoading = true;


  Future<void> pickImage() async {

  final pickedFile =
      await picker.pickImage(
    source: ImageSource.gallery,
  );

  if (pickedFile != null) {

    setState(() {

      selectedImage =
          File(pickedFile.path);
    });
  }
}

Future<String> uploadImage() async {

  final fileName =
      DateTime.now()
          .millisecondsSinceEpoch
          .toString();

  final ref =
      FirebaseStorage.instance
          .ref()
          .child("profiles")
          .child("$fileName.jpg");

  await ref.putFile(selectedImage!);

  return await ref.getDownloadURL();
}

  // 🔥 LOAD USER DATA
  Future<void> loadUserData() async {

    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    final userDoc =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .get();

    if (userDoc.exists) {

      final data =
          userDoc.data()!;

      nameController.text =
          data["name"] ?? "";

      emailController.text =
          data["email"] ?? "";

      phoneController.text =
          data["phone"] ?? "";

      imageUrl =
        data["image"] ?? "";

    }

    setState(() {
      isLoading = false;
    });
  }

  // 🔥 UPDATE PROFILE
  Future<void> updateProfile() async {

    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    String finalImage = imageUrl;

    if (selectedImage != null) {

      finalImage =
          await uploadImage();
    }
    
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .update({

      "name":
      nameController.text,

      "phone":
      phoneController.text,

       "image":
      finalImage,

    });

    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content:
        Text("Profile updated"),
      ),
    );

    Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();

    loadUserData();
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
          "Edit Profile",

          style: TextStyle(
            color: Colors.white,
            fontWeight:
            FontWeight.bold,
          ),
        ),
      ),

      body: isLoading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : SingleChildScrollView(
        padding:
        const EdgeInsets.all(20),

        child: Column(
          children: [

            // 🔥 PROFILE ICON
            GestureDetector(
              onTap: pickImage,

              child: CircleAvatar(
                radius: 55,

                backgroundColor:
                Colors.cyan.withOpacity(0.2),

                backgroundImage:
                selectedImage != null

                    ? FileImage(selectedImage!)

                    : imageUrl.isNotEmpty

                    ? NetworkImage(imageUrl)

                    : null,

                child:
                selectedImage == null &&
                    imageUrl.isEmpty

                    ? const Icon(
                  Icons.person,
                  size: 55,
                  color: Colors.cyan,
                )

                    : null,
              ),
            ),

            const SizedBox(height: 10),

            TextButton(
              onPressed: pickImage,

              child: const Text(
                "Change Profile Photo",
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
                "Full Name",

                prefixIcon:
                const Icon(
                  Icons.person,
                ),

                filled: true,

                fillColor:
                Colors.white,

                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                      15),

                  borderSide:
                  BorderSide.none,
                ),
              ),
            ),

            const SizedBox(
                height: 18),

            // 🔥 EMAIL
            TextField(
              controller:
              emailController,

              enabled: false,

              decoration:
              InputDecoration(
                labelText:
                "Email",

                prefixIcon:
                const Icon(
                  Icons.email,
                ),

                filled: true,

                fillColor:
                Colors.grey.shade200,

                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                      15),

                  borderSide:
                  BorderSide.none,
                ),
              ),
            ),

            const SizedBox(
                height: 18),

            // 🔥 PHONE
            TextField(
              controller:
              phoneController,

              keyboardType:
              TextInputType.phone,

              decoration:
              InputDecoration(
                labelText:
                "Phone Number",

                prefixIcon:
                const Icon(
                  Icons.phone,
                ),

                filled: true,

                fillColor:
                Colors.white,

                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                      15),

                  borderSide:
                  BorderSide.none,
                ),
              ),
            ),

            const SizedBox(
                height: 30),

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
                updateProfile,

                child:
                const Text(
                  "Save Changes",

                  style:
                  TextStyle(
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
          ],
        ),
      ),
    );
  }
}