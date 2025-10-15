import 'package:hive/hive.dart';
import 'package:rick_and_morty/models/character.dart';

class HiveService {
  static const String _charactersBox = 'characters';

  Future<Box<Character>> _openBox() async {
    return await Hive.openBox<Character>(_charactersBox);
  }

  Future<List<Character>> getCharacters() async {
    final box = await _openBox();
    return box.values.toList();
  }

  Future<void> saveCharacters(List<Character> characters) async {
    final box = await _openBox();
    await box.clear();

    final Map<String, Character> characterMap = {};
    for (var character in characters) {
      characterMap[character.id] = character;
    }

    await box.putAll(characterMap);
  }

  Future<void> updateCharacter(Character character) async {
    final box = await _openBox();
    await box.put(character.id, character);
  }

  Future<Character?> getCharacter(String id) async {
    final box = await _openBox();
    return box.get(id);
  }

  Future<void> addCharacters(List<Character> characters) async {
    final box = await _openBox();

    for (var character in characters) {
      final existing = await getCharacter(character.id);
      if (existing != null) {
        await box.put(
            character.id,
            Character(
              id: character.id,
              name: character.name,
              image: character.image,
              status: character.status,
              species: character.species,
              favorite: existing.favorite,
            ));
      } else {
        await box.put(character.id, character);
      }
    }
  }
}
