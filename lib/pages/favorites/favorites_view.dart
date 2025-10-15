import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty/widgets/custom_appbar.dart';
import 'package:rick_and_morty/widgets/gallery_item.dart';
import 'bloc.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: const Text('Rick & Morty Favorites'),
        action: IconButton(
          onPressed: () {
            context.read<FavoritesViewBloc>().add(ToggleSortEvent());
          },
          icon: const Icon(Icons.sort_by_alpha),
        ),
      ),
      body: BlocBuilder<FavoritesViewBloc, FavoritesViewState>(
        builder: (context, state) {
          if (state is FavoritesViewInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is FavoritesViewError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          if (state is FavoritesViewLoaded) {
            final characters = state.characters;

            if (characters.isEmpty) {
              return const Center(
                child: Text('No favorites yet'),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.7,
              ),
              itemCount: characters.length,
              itemBuilder: (context, index) {
                return GalleryItem(
                  character: characters[index],
                  onFavoriteTap: () => context.read<FavoritesViewBloc>().add(
                      UnfavoriteCharactedEvent(character: characters[index])),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
