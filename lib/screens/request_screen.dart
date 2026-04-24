import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/item_model.dart';
import '../services/request_service.dart';

class RequestScreen extends StatefulWidget {
  final ItemModel item;

  const RequestScreen({Key? key, required this.item}) : super(key: key);

  @override
  _RequestScreenState createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  final RequestService requestService = RequestService();
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();

    /// Autofill email
    emailController.text = user?.email ?? "";
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  /// 🚀 SEND REQUEST
  Future<void> submitRequest() async {

    /// 🔴 VALIDATION
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    /// 🚫 OWNER CANNOT REQUEST OWN ITEM
    if (user?.uid == widget.item.userId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("You cannot request your own item"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {

      /// ✅ CALL FIXED SERVICE
      await requestService.sendRequest(
        itemId: widget.item.id,
        itemName: widget.item.name,
        ownerId: widget.item.userId ?? "",
        ownerEmail: widget.item.userEmail ?? "",

        /// 👇 REQUIRED FIELDS
        requesterName: nameController.text.trim(),
        requesterEmail: emailController.text.trim(),
        requesterPhone: phoneController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Request Sent Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: ${e.toString()}"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Send Request"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// ITEM NAME (READ ONLY)
            TextFormField(
              initialValue: widget.item.name,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Item",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            /// NAME
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Your Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            /// EMAIL
            TextField(
              controller: emailController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Your Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            /// PHONE
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Phone Number",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            /// SEND BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: submitRequest,
                child: const Text(
                  "Send Request",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}