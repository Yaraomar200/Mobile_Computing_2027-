import 'package:cloud_firestore/cloud_firestore.dart';

import 'models.dart';

const _sampleCategories = <String, String>{
  'rackets': 'Rackets',
  'balls': 'Balls',
  'shoes': 'Shoes',
  'bags': 'Bags',
  'accessories': 'Accessories',
};

const _sampleEquipment = <(String, String, String, double, int)>[
  ('Bullpadel Vertex 04', 'rackets', '6221000000011', 150.0, 6),
  ('Head Delta Pro', 'rackets', '6221000000028', 130.0, 5),
  ('Babolat Technical Viper', 'rackets', '6221000000035', 170.0, 3),
  ('Head Padel Pro Balls (3 pack)', 'balls', '6221000000042', 40.0, 30),
  ('Wilson Padel Rush Balls (3 pack)', 'balls', '6221000000059', 35.0, 25),
  ('Asics Gel-Padel Pro 5', 'shoes', '6221000000066', 100.0, 8),
  ('Adidas Adipower Shoes', 'shoes', '6221000000073', 90.0, 6),
  ('Bullpadel Thermo Racket Bag', 'bags', '6221000000080', 60.0, 4),
  ('Overgrip Pack (3)', 'accessories', '6221000000097', 20.0, 40),
  ('Wristband Pair', 'accessories', '6221000000103', 15.0, 30),
];

Future<void> seedSampleData() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  _sampleCategories.forEach((id, name) {
    batch.set(
      db.collection('categories').doc(id),
      EquipmentCategory(id: id, name: name).toMap(),
    );
  });

  for (final item in _sampleEquipment) {
    final ref = db.collection('equipment').doc();
    final equipment = Equipment(
      id: ref.id,
      name: item.$1,
      categoryId: item.$2,
      barcode: item.$3,
      rentalPrice: item.$4,
      availableQuantity: item.$5,
      imageUrl: '',
    );
    batch.set(ref, equipment.toMap());
  }

  await batch.commit();
}
