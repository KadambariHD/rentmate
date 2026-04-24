class ItemModel {
  String id;
  String name;
  String price;

  String? email;
  String? phone;
  String? address;
  String? description;
  String? category;
  String? imageUrl;

  String? userId;
  String? userEmail;

  ItemModel({
    required this.id,
    required this.name,
    required this.price,
    this.email,
    this.phone,
    this.address,
    this.description,
    this.category,
    this.imageUrl,
    this.userId,
    this.userEmail,
  });

  factory ItemModel.fromMap(String id, Map<String, dynamic> data) {
    return ItemModel(
      id: id,
      name: data['name'] ?? '',
      price: data['price'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      userId: data['userId'] ?? '',
      userEmail: data['userEmail'] ?? '',
    );
  }
}