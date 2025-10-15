import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rick_and_morty/models/character.dart';
import 'package:rick_and_morty/services/hive_service.dart';

part 'gallery_view_state.dart';
part 'gallery_view_event.dart';

class GalleryViewBloc extends Bloc<GalleryViewEvent, GalleryViewState> {
  int _page = 1;
  static bool _hasReachedMax = false;

  final GraphQLClient client;
  final HiveService _hiveService = HiveService();

  GalleryViewBloc({required this.client}) : super(GalleryViewEmpty()) {
    on<GalleryViewFetchData>(_fetchData);
    on<GalleryViewFavorite>(_favorite);
  }

  Future<void> _favorite(
    GalleryViewFavorite event,
    Emitter<GalleryViewState> emit,
  ) async {
    if (state is GalleryViewLoaded) {
      final prev = state as GalleryViewLoaded;
      final updatedCharacter = Character(
        id: event.character.id,
        name: event.character.name,
        image: event.character.image,
        status: event.character.status,
        species: event.character.species,
        favorite: !event.character.favorite,
      );

      final updatedCharacters = prev.characters
          .map((character) =>
              character.id == event.character.id ? updatedCharacter : character)
          .toList();

      emit(GalleryViewLoaded(
        characters: updatedCharacters,
        hasReachedMax: prev.hasReachedMax,
      ));

      await _hiveService.updateCharacter(updatedCharacter);
    }
  }

  Future<void> _fetchData(
    GalleryViewFetchData event,
    Emitter<GalleryViewState> emit,
  ) async {
    if (event.isRefresh) {
      _page = 1;
      _hasReachedMax = false;
    }

    if (_hasReachedMax && !event.isRefresh) return;

    try {
      if (_page == 1) {
        emit(GalleryViewLoading());
      }

      final connectivityResult = await Connectivity().checkConnectivity();
      final bool isConnected =
          connectivityResult.first != ConnectivityResult.none;

      List<Character> characters = [];

      if (isConnected) {
        final graphQLCharacters = await _fetchFromGraphQL();

        final existingCharacters = await _hiveService.getCharacters();
        final existingFavorites = {
          for (var char in existingCharacters) char.id: char.favorite
        };

        characters = graphQLCharacters
            .map((character) => Character(
                  id: character.id,
                  name: character.name,
                  image: character.image,
                  status: character.status,
                  species: character.species,
                  favorite: existingFavorites[character.id] ?? false,
                ))
            .toList();

        await _hiveService.addCharacters(characters);
      } else {
        characters = await _hiveService.getCharacters();
        if (characters.isEmpty) {
          emit(GalleryViewFailure('No internet connection and no cached data'));
          return;
        }
      }

      _hasReachedMax = characters.length < 20;

      if (state is GalleryViewLoaded && !event.isRefresh) {
        final prev = state as GalleryViewLoaded;
        final allCharacters = [...prev.characters, ...characters];
        final uniqueCharacters =
            allCharacters.fold<List<Character>>([], (list, character) {
          if (!list.any((c) => c.id == character.id)) {
            list.add(character);
          }
          return list;
        });

        emit(GalleryViewLoaded(
          characters: uniqueCharacters,
          hasReachedMax: _hasReachedMax,
        ));
      } else {
        emit(GalleryViewLoaded(
          characters: characters,
          hasReachedMax: _hasReachedMax,
        ));
      }

      _page++;
    } catch (e) {
      emit(GalleryViewFailure(e.toString()));
    }
  }

  Future<List<Character>> _fetchFromGraphQL() async {
    const String query = r'''
      query GetCharacters($page: Int!) {
        characters(page: $page) {
          results {
            id
            name
            image
            status
            species
          }
        }
      }
    ''';

    final QueryOptions options = QueryOptions(
      document: gql(query),
      variables: {'page': _page},
    );

    final QueryResult result = await client.query(options);

    if (result.hasException) {
      throw Exception(result.exception.toString());
    }

    final List<dynamic> charactersData =
        result.data?['characters']['results'] ?? [];

    return charactersData.map((json) {
      return Character(
        id: json['id'].toString(),
        name: json['name'],
        image: json['image'],
        status: json['status'],
        species: json['species'],
      );
    }).toList();
  }
}
