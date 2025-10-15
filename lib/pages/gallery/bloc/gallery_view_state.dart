part of 'bloc.dart';

sealed class GalleryViewState {}

class GalleryViewEmpty extends GalleryViewState {}

class GalleryViewLoading extends GalleryViewState {}

class GalleryViewLoaded extends GalleryViewState {
  final List<Character> characters;
  final bool hasReachedMax;

  GalleryViewLoaded({required this.characters, this.hasReachedMax = false});
}

class GalleryViewFailure extends GalleryViewState {
  final String error;

  GalleryViewFailure(this.error);
}
