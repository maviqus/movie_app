import 'package:cloud_firestore/cloud_firestore.dart';

/// Model cho items trong combo
class ConcessionItem {
  final String item;
  final String size;
  final int quantity;

  ConcessionItem({
    required this.item,
    required this.size,
    required this.quantity,
  });

  factory ConcessionItem.fromJson(Map<String, dynamic> json) {
    return ConcessionItem(
      item: json['item'] ?? '',
      size: json['size'] ?? '',
      quantity: json['quantity'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {'item': item, 'size': size, 'quantity': quantity};
  }
}

/// Model cho combo bắp nước
class Concession {
  final String id;
  final String name;
  final String description;
  final int price;
  final String image;
  final String category; // "combo", "popcorn", "drink", "snack"
  final List<ConcessionItem>? items; // Chỉ có khi category là "combo"
  final String? size; // Chỉ có khi là single item
  final bool available;

  Concession({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    this.items,
    this.size,
    this.available = true,
  });

  factory Concession.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Concession(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: data['price'] ?? 0,
      image: data['image'] ?? '',
      category: data['category'] ?? 'combo',
      items:
          data['items'] != null
              ? (data['items'] as List<dynamic>)
                  .map(
                    (i) => ConcessionItem.fromJson(i as Map<String, dynamic>),
                  )
                  .toList()
              : null,
      size: data['size'],
      available: data['available'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'category': category,
      if (items != null) 'items': items!.map((i) => i.toJson()).toList(),
      if (size != null) 'size': size,
      'available': available,
    };
  }
}

/// Model cho concession đã chọn trong booking
class BookedConcession {
  final String id;
  final String name;
  final int quantity;
  final int price;

  BookedConcession({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  int get total => quantity * price;

  factory BookedConcession.fromJson(Map<String, dynamic> json) {
    return BookedConcession(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      quantity: json['quantity'] ?? 1,
      price: json['price'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'quantity': quantity, 'price': price};
  }
}
