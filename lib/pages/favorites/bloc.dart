import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty/models/character.dart';
import 'package:rick_and_morty/services/hive_service.dart';

class FavoritesViewBloc extends Bloc<FavoritesViewEvent, FavoritesViewState> {
  final HiveService _hiveService = HiveService();

  FavoritesViewBloc() : super(FavoritesViewInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavorites);
    on<ToggleSortEvent>(_onToggleSort);
    on<UnfavoriteCharactedEvent>(_unfavoriteCharacter);
  }

  void _unfavoriteCharacter(
      UnfavoriteCharactedEvent event, Emitter<FavoritesViewState> emit) async {
    if (state is FavoritesViewLoaded) {
      final prev = state as FavoritesViewLoaded;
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

      emit(FavoritesViewLoaded(
        characters: updatedCharacters,
        sortAscending: prev.sortAscending,
      ));

      await _hiveService.updateCharacter(updatedCharacter);
    }
  }

  void _onLoadFavorites(
    LoadFavoritesEvent event,
    Emitter<FavoritesViewState> emit,
  ) async {
    try {
      final characters = await _hiveService.getCharacters();
      final favorites = characters.where((c) => c.favorite).toList();
      favorites.sort((a, b) => a.name.compareTo(b.name));
      emit(FavoritesViewLoaded(
        characters: favorites,
        sortAscending: true,
      ));
    } catch (e) {
      emit(FavoritesViewError(e.toString()));
    }
  }

  void _onToggleSort(
    ToggleSortEvent event,
    Emitter<FavoritesViewState> emit,
  ) {
    if (state is FavoritesViewLoaded) {
      final currentState = state as FavoritesViewLoaded;
      final sortedCharacters = List<Character>.from(currentState.characters)
        ..sort((a, b) => currentState.sortAscending
            ? b.name.compareTo(a.name)
            : a.name.compareTo(b.name));

      emit(FavoritesViewLoaded(
        characters: sortedCharacters,
        sortAscending: !currentState.sortAscending,
      ));
    }
  }
}

sealed class FavoritesViewState {}

class FavoritesViewInitial extends FavoritesViewState {}

class FavoritesViewLoaded extends FavoritesViewState {
  final List<Character> characters;
  final bool sortAscending;

  FavoritesViewLoaded({
    required this.characters,
    required this.sortAscending,
  });
}

class FavoritesViewError extends FavoritesViewState {
  final String message;
  FavoritesViewError(this.message);
}

sealed class FavoritesViewEvent {}

class LoadFavoritesEvent extends FavoritesViewEvent {}

class ToggleSortEvent extends FavoritesViewEvent {}

class UnfavoriteCharactedEvent extends FavoritesViewEvent {
  final Character character;

  UnfavoriteCharactedEvent({required this.character});
}
