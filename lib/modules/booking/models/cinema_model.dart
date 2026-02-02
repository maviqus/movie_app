import 'package:cloud_firestore/cloud_firestore.dart';

/// Model cho sơ đồ ghế ngồi của phòng chiếu
class SeatLayout {
  final List<String> rows;
  final int columns;
  final Map<String, String>
  seatTypes; // seat range -> type (vip, regular, couple)
  final List<String> disabledSeats;

  SeatLayout({
    required this.rows,
    required this.columns,
    required this.seatTypes,
    required this.disabledSeats,
  });

  factory SeatLayout.fromJson(Map<String, dynamic> json) {
    return SeatLayout(
      rows: List<String>.from(json['rows'] ?? []),
      columns: json['columns'] ?? 0,
      seatTypes: Map<String, String>.from(json['seatTypes'] ?? {}),
      disabledSeats: List<String>.from(json['disabledSeats'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rows': rows,
      'columns': columns,
      'seatTypes': seatTypes,
      'disabledSeats': disabledSeats,
    };
  }
}

/// Model cho phòng chiếu
class Screen {
  final String id;
  final String name;
  final int capacity;
  final SeatLayout seatLayout;

  Screen({
    required this.id,
    required this.name,
    required this.capacity,
    required this.seatLayout,
  });

  factory Screen.fromJson(Map<String, dynamic> json) {
    return Screen(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      capacity: json['capacity'] ?? 0,
      seatLayout: SeatLayout.fromJson(json['seatLayout'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'capacity': capacity,
      'seatLayout': seatLayout.toJson(),
    };
  }
}

/// Model cho rạp chiếu
class Cinema {
  final String id;
  final String name;
  final String location;
  final String city;
  final List<Screen> screens;

  Cinema({
    required this.id,
    required this.name,
    required this.location,
    required this.city,
    required this.screens,
  });

  factory Cinema.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Cinema(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'] ?? '',
      city: data['city'] ?? '',
      screens:
          (data['screens'] as List<dynamic>?)
              ?.map((s) => Screen.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'location': location,
      'city': city,
      'screens': screens.map((s) => s.toJson()).toList(),
    };
  }
}
