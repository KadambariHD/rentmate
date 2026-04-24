import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
class AdminScreen extends StatelessWidget
{
  final FirestoreService firestoreService = FirestoreService();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Panel"),
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: firestoreService.getAllItems(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Center(child: Text("No items available"));
          }

          return ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                color: Colors.grey[900],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: EdgeInsets.symmetric(vertical: 8),

                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      /// 📦 Item Name
                      Text(
                        data['name'] ?? "",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 5),

                      /// 💰 Price
                      Text("₹ ${data['price'] ?? ""}"),

                      /// 📧 Email
                      Text("Email: ${data['email'] ?? ""}"),

                      /// 📱 Phone
                      Text("Phone: ${data['phone'] ?? ""}"),

                      /// 📍 Address
                      Text("Address: ${data['address'] ?? ""}"),

                      /// 📦 Category
                      Text("Category: ${data['category'] ?? ""}"),

                      SizedBox(height: 10),

                      /// ❌ DELETE BUTTON
                      Align(
                        alignment: Alignment.centerRight,
                        child: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {

                            await firestoreService.deleteItem(doc.id);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Item deleted")),
                            );
                          },
                        ),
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