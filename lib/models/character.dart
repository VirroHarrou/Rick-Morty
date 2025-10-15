import 'package:hive/hive.dart';

part 'character.g.dart';

@HiveType(typeId: 0)
class Character {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final String? status;

  @HiveField(4)
  final String? species;

  @HiveField(5, defaultValue: false)
  final bool favorite;

  Character({
    required this.id,
    required this.name,
    required this.image,
    required this.status,
    required this.species,
    this.favorite = false,
  });
}
