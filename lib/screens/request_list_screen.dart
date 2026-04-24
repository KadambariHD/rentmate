import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/request_service.dart';

class RequestListScreen extends StatelessWidget {
  final RequestService requestService = RequestService();
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text("Requests")),
        body: Center(child: Text("Login required")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Requests")),

      body: StreamBuilder<QuerySnapshot>(
        stream: requestService.getRequestsForOwner(user!.uid),
        builder: (context, snapshot) {

          /// ✅ FIXED LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          /// ✅ EMPTY STATE
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No requests"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final requestId = docs[index].id;

              return Card(
                margin: EdgeInsets.all(10),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        data['itemName'] ?? '',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),

                      SizedBox(height: 5),

                      Text("👤 ${data['requesterName'] ?? ''}"),
                      Text("📧 ${data['requesterEmail'] ?? ''}"),
                      Text("📞 ${data['requesterPhone'] ?? ''}"),

                      SizedBox(height: 10),

                      Text("Status: ${data['status'] ?? 'pending'}"),

                      SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                requestService.updateRequestStatus(requestId, "accepted");
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              child: Text("Accept"),
                            ),
                          ),

                          SizedBox(width: 10),

                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                requestService.updateRequestStatus(requestId, "rejected");
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: Text("Reject"),
                            ),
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