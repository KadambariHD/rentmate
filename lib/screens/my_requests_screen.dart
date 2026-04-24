import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/request_service.dart';

class MyRequestsScreen extends StatelessWidget {
  final RequestService requestService = RequestService();
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text("My Requests")),
        body: Center(child: Text("Please login")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("My Requests")),

      body: StreamBuilder<QuerySnapshot>(
        stream: requestService.getRequestsForRequester(user!.uid),
        builder: (context, snapshot) {

          /// ✅ FIXED LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          /// ✅ EMPTY STATE
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No requests sent"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final map = docs[index].data() as Map<String, dynamic>;

              return Card(
                margin: EdgeInsets.all(10),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        map['itemName'] ?? '',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 5),

                      Text("Status: ${map['status'] ?? 'pending'}"),

                      SizedBox(height: 5),

                      Text(
                        map['status'] == 'accepted'
                            ? "✅ Accepted"
                            : map['status'] == 'rejected'
                            ? "❌ Rejected"
                            : "⏳ Pending",
                        style: TextStyle(
                          color: map['status'] == 'accepted'
                              ? Colors.green
                              : map['status'] == 'rejected'
                              ? Colors.red
                              : Colors.orange,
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