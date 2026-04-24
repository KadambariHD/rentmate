import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/request_service.dart';

class OwnerRequestsScreen extends StatelessWidget {
  final RequestService requestService = RequestService();
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Requests for My Items")),
        body: Center(child: Text("Please login")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Requests for My Items")),

      body: StreamBuilder<QuerySnapshot>(
        stream: requestService.getRequestsForOwner(user!.uid),
        builder: (context, snapshot) {

          /// ✅ FIXED LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          /// ✅ EMPTY STATE
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No requests received"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final map = docs[index].data() as Map<String, dynamic>;
              final requestId = docs[index].id;

              return Card(
                margin: EdgeInsets.all(10),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        map['itemName'] ?? '',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 5),

                      Text("Name: ${map['requesterName'] ?? ''}"),
                      Text("Email: ${map['requesterEmail'] ?? ''}"),
                      Text("Phone: ${map['requesterPhone'] ?? ''}"),

                      SizedBox(height: 10),

                      Text(
                        "Status: ${map['status'] ?? 'pending'}",
                        style: TextStyle(
                          color: map['status'] == 'accepted'
                              ? Colors.green
                              : map['status'] == 'rejected'
                              ? Colors.red
                              : Colors.orange,
                        ),
                      ),

                      SizedBox(height: 10),

                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              requestService.updateRequestStatus(requestId, "accepted");
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            child: Text("Accept"),
                          ),

                          SizedBox(width: 10),

                          ElevatedButton(
                            onPressed: () {
                              requestService.updateRequestStatus(requestId, "rejected");
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                            child: Text("Reject"),
                          ),
                        ],
                      )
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