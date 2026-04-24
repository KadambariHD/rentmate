import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddItemScreen extends StatefulWidget {
  @override
  _AddItemScreenState createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {

  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  final FirestoreService firestoreService = FirestoreService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  File? _image;
  String category = "Rent";

  /// 📸 PICK IMAGE
  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }


  Future<void> uploadItem() async {
    final user = _auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    if (nameController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill required fields")),
      );
      return;
    }

    try {
      await firestoreService.items.add({
        /// 📦 ITEM DATA
        'name': nameController.text.trim(),
        'price': priceController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': category,

        /// 🖼 IMAGE (optional)
        'imageUrl': "",

        /// 🔥 OWNER DATA (MOST IMPORTANT FIX)
        'userId': user.uid,
        'userEmail': user.email ?? "",

        /// ⏱ TIME
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Item Uploaded Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      /// CLEAR FIELDS
      nameController.clear();
      priceController.clear();
      phoneController.clear();
      addressController.clear();
      descriptionController.clear();

      setState(() {
        _image = null;
        category = "Rent";
      });

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload Failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Item")),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [

            /// IMAGE PICKER
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 160,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _image == null
                    ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 40),
                    SizedBox(height: 10),
                    Text("Tap to add image"),
                  ],
                )
                    : ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_image!, fit: BoxFit.cover),
                ),
              ),
            ),

            SizedBox(height: 20),

            /// NAME
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Item Name"),
            ),

            SizedBox(height: 10),

            /// PRICE
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Price"),
            ),

            SizedBox(height: 10),

            /// PHONE
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: "Phone"),
            ),

            SizedBox(height: 10),

            /// ADDRESS
            TextField(
              controller: addressController,
              decoration: InputDecoration(labelText: "Address"),
            ),

            SizedBox(height: 10),

            /// DESCRIPTION
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: InputDecoration(labelText: "Description"),
            ),

            SizedBox(height: 15),

            /// CATEGORY
            DropdownButtonFormField<String>(
              value: category,
              items: ["Rent", "Sell"].map((value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  category = value!;
                });
              },
              decoration: InputDecoration(labelText: "Category"),
            ),

            SizedBox(height: 25),

            /// UPLOAD BUTTON
            ElevatedButton(
              onPressed: uploadItem,
              child: Text("Upload Item"),
            ),
          ],
        ),
      ),
    );
  }
}