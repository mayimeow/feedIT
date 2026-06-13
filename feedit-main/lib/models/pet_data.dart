class PetProfileModel {
  final String name;
  final String age;
  final String breed;
  final double weight;
  final int targetWaterMl;
  final String photoUrl;

  PetProfileModel({
    required this.name,
    required this.age,
    required this.breed,
    required this.weight,
    required this.targetWaterMl,
    required this.photoUrl,
  });

  factory PetProfileModel.fromMap(Map<String, dynamic> map) {
    return PetProfileModel(
      name: map['pet_name'] ?? 'Luna',
      age: map['pet_age'] ?? '2 years',
      breed: map['pet_breed'] ?? 'Siamese Cat',
      weight: (map['pet_weight'] ?? 4.2).toDouble(),
      targetWaterMl: map['target_water_ml'] ?? 250,
      photoUrl: map['photo_url'] ?? '',
    );
  }
}