part of 'bloc.dart';

sealed class GalleryViewEvent {}

class GalleryViewFetchData extends GalleryViewEvent {
  final bool isRefresh;

  GalleryViewFetchData({this.isRefresh = false});
}

class GalleryViewFavorite extends GalleryViewEvent {
  final Character character;

  GalleryViewFavorite({required this.character});
}
