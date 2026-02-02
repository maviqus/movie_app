import 'package:movie_app/modules/booking/models/concession_model.dart';

/// Mock data cho concessions/combo
class MockConcessionData {
  static final List<Concession> mockConcessions = [
    Concession(
      id: 'combo_1',
      name: 'Combo 1 (Bắp + Nước)',
      description: '1 Bắp Ngọt (L) + 1 Pepsi (L)',
      price: 85000,
      image: 'assets/images/combo1.png',
      category: 'combo',
      available: true,
    ),
    Concession(
      id: 'combo_2',
      name: 'Combo 2 (Bắp + 2 Nước)',
      description: '1 Bắp Ngọt (L) + 2 Pepsi (M)',
      price: 120000,
      image: 'assets/images/combo2.png',
      category: 'combo',
      available: true,
    ),
    Concession(
      id: 'combo_3',
      name: 'Combo Couple',
      description: '2 Bắp Ngọt (L) + 2 Pepsi (L)',
      price: 150000,
      image: 'assets/images/combo_couple.png',
      category: 'combo',
      available: true,
    ),
    Concession(
      id: 'popcorn_1',
      name: 'Bắp Ngọt (L)',
      description: 'Bắp rang bơ ngọt size lớn',
      price: 50000,
      image: 'assets/images/bapngot_L.png',
      category: 'popcorn',
      available: true,
    ),
    Concession(
      id: 'drink_1',
      name: 'Pepsi (L)',
      description: 'Pepsi size lớn',
      price: 35000,
      image: 'assets/images/pepsi_L.png',
      category: 'drink',
      available: true,
    ),
    Concession(
      id: 'drink_2',
      name: 'Sprite (L)',
      description: 'Sprite size lớn',
      price: 35000,
      image: 'assets/images/Sprite_L.png',
      category: 'drink',
      available: true,
    ),
  ];

  // Get all available concessions
  static List<Concession> getAvailableConcessions() {
    return mockConcessions.where((c) => c.available).toList();
  }

  // Get concessions by category
  static List<Concession> getConcessionsByCategory(String category) {
    return mockConcessions
        .where((c) => c.category == category && c.available)
        .toList();
  }

  // Get concession by ID
  static Concession? getConcessionById(String id) {
    try {
      return mockConcessions.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
