import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import '../models/item_model.dart';
import '../widgets/item_card.dart';

import 'add_item_screen.dart';
import 'item_details_screen.dart';
import 'request_list_screen.dart';
import 'my_requests_screen.dart';
import 'login_screen.dart'; // ✅ MAKE SURE THIS EXISTS

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final FirestoreService firestoreService = FirestoreService();

  final TextEditingController searchController = TextEditingController();
  String searchText = "";

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  /// 🔥 LOGOUT FUNCTION
  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
          (route) => false,
    );
  }

  /// 🔐 CONFIRM LOGOUT (OPTIONAL)
  Future<void> confirmLogout() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Do you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      /// 🔥 APP BAR
      appBar: AppBar(
        title: const Text("RentMate"),
        centerTitle: true,

        actions: [

          /// 🔔 OWNER REQUESTS
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: "Requests for my items",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RequestListScreen(),
                ),
              );
            },
          ),

          /// 📤 MY REQUESTS
          IconButton(
            icon: const Icon(Icons.assignment),
            tooltip: "My requests",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MyRequestsScreen(),
                ),
              );
            },
          ),

          /// 🚪 LOGOUT BUTTON (NEW)
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: confirmLogout,
          ),
        ],
      ),

      body: Column(
        children: [

          /// 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search items...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),

          /// 📦 ITEMS LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getAllItems(),
              builder: (context, snapshot) {

                /// 🔵 LOADING
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                /// 🔴 EMPTY
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No items available"));
                }

                final docs = snapshot.data!.docs;

                /// 🔍 FILTER
                final filteredDocs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '')
                      .toString()
                      .toLowerCase();

                  return name.contains(searchText);
                }).toList();

                /// 🔴 NO SEARCH RESULT
                if (filteredDocs.isEmpty) {
                  return const Center(child: Text("No items found"));
                }

                /// 🟢 LIST
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {

                    final doc = filteredDocs[index];

                    final item = ItemModel.fromMap(
                      doc.id,
                      doc.data() as Map<String, dynamic>,
                    );

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ItemDetailsScreen(item: item),
                          ),
                        );
                      },
                      child: ItemCard(item: item),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      /// ➕ ADD ITEM
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF0F79AF),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddItemScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}