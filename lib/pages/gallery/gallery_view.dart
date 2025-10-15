import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:graphql_flutter/graphql_flutter.dart';
import 'package:rick_and_morty/models/character.dart';
import 'package:rick_and_morty/pages/gallery/bloc/bloc.dart';
import 'package:rick_and_morty/widgets/gallery_item.dart';
import 'package:rick_and_morty/src/settings/settings_view.dart';
import 'package:rick_and_morty/widgets/custom_appbar.dart';

class GalleryView extends StatelessWidget {
  const GalleryView({super.key});

  static const routeName = '/gallery';

  @override
  Widget build(BuildContext context) {
    final GraphQLClient client = GraphQLProvider.of(context).value;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: const Text('Rick & Morty'),
        action: IconButton(
          onPressed: () =>
              Navigator.restorablePushNamed(context, SettingsView.routeName),
          icon: const Icon(Icons.settings),
        ),
      ),
      body: BlocProvider(
        create: (context) => GalleryViewBloc(client: client),
        child: const _GalleryBody(),
      ),
    );
  }
}

class _GalleryBody extends StatefulWidget {
  const _GalleryBody();

  @override
  State<_GalleryBody> createState() => _GalleryBodyState();
}

class _GalleryBodyState extends State<_GalleryBody> {
  final _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<GalleryViewBloc>().add(GalleryViewFetchData());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isLoading) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (currentScroll >= (maxScroll * 0.9)) {
      _isLoading = true;
      context.read<GalleryViewBloc>().add(GalleryViewFetchData());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GalleryViewBloc, GalleryViewState>(
      listener: (context, state) {
        if (state is! GalleryViewLoading) {
          _isLoading = false;
        }
      },
      builder: (context, state) {
        switch (state) {
          case GalleryViewEmpty():
            return _buildEmptyBody(context);
          case GalleryViewLoading():
            return _buildLoadingBody();
          case GalleryViewLoaded():
            return _buildLoadedBody(state.characters, state.hasReachedMax);
          case GalleryViewFailure():
            return _buildFailureBody(state.error);
        }
      },
    );
  }

  Widget _buildEmptyBody(BuildContext context) {
    return const Center(
      child: Text('No characters found'),
    );
  }

  Widget _buildLoadingBody() {
    return const Center(child: CupertinoActivityIndicator());
  }

  Widget _buildLoadedBody(List<Character> characters, bool hasReachedMax) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: RefreshIndicator(
        onRefresh: () async {
          context
              .read<GalleryViewBloc>()
              .add(GalleryViewFetchData(isRefresh: true));
        },
        child: GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(8),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 0.7,
          ),
          itemCount: characters.length + (hasReachedMax ? 0 : 1),
          itemBuilder: (context, index) {
            if (index >= characters.length) {
              return const Center(child: CupertinoActivityIndicator());
            }
            return GalleryItem(
              character: characters[index],
              onFavoriteTap: () => context
                  .read<GalleryViewBloc>()
                  .add(GalleryViewFavorite(character: characters[index])),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFailureBody(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Error: $error'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<GalleryViewBloc>().add(GalleryViewFetchData());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
