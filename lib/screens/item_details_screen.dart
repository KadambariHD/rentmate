import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/item_model.dart';
import 'request_screen.dart';

class ItemDetailsScreen extends StatelessWidget {
  final ItemModel item;

  ItemDetailsScreen({required this.item});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    // 🔥 CHECK IF CURRENT USER IS OWNER
    bool isOwner = user != null && user.uid == item.userId;

    return Scaffold(
      appBar: AppBar(title: Text(item.name)),

      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(item.name,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),

            Text("₹${item.price}"),
            Text("📧 ${item.userEmail ?? ''}"),
            Text("📞 ${item.phone ?? ''}"),
            Text("📍 ${item.address ?? ''}"),

            SizedBox(height: 10),
            Text("📝 ${item.description ?? ''}"),

            SizedBox(height: 20),

            // ✅ ONLY SHOW BUTTON IF NOT OWNER
            if (!isOwner)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestScreen(item: item),
                    ),
                  );
                },
                child: Text("Send Request"),
              )
            else
              Text(
                "This is your item",
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }
}