import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:otaku_tracker/widgets/section_widget.dart';
import 'package:otaku_tracker/widgets/poster_card.dart';
import 'package:otaku_tracker/ui/detail_anime_page.dart';
import 'package:otaku_tracker/ui/detail_manga_page.dart';
import 'package:otaku_tracker/ui/detail_movie_page.dart';
import 'package:otaku_tracker/ui/detail_book_page.dart';
import 'package:otaku_tracker/ui/detail_tv_page.dart';
import 'package:otaku_tracker/controllers/search_controller.dart';
import 'package:otaku_tracker/services/providers.dart';
import 'package:otaku_tracker/services/open_library_service.dart';
import 'package:otaku_tracker/models/anime_manga.dart';
import 'package:otaku_tracker/models/movie.dart';
import 'package:otaku_tracker/models/book.dart';
import 'package:otaku_tracker/models/tv_show.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void dispose() {
    ref.read(homeControllerProvider.notifier).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncHomeData = ref.watch(homeDataProvider);
    final homeState = ref.watch(homeControllerProvider);
    final controller = ref.read(homeControllerProvider.notifier);
    final ol = ref.read(openLibraryServiceProvider);

    return asyncHomeData.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, stack) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text('Erreur: $error'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => ref.refresh(homeDataProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
      data: (homeData) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Otaku Tracker'),
            actions: [
              if (homeState.tabIndex == 0)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.movie),
                        label: Text('Anime'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.tv),
                        label: Text('Séries'),
                      ),
                    ],
                    selected: {homeState.animeSeriesFilter},
                    onSelectionChanged: (set) {
                      controller.setAnimeSeriesFilter(set.first);
                    },
                  ),
                ),
              if (homeState.tabIndex == 1)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.auto_stories),
                        label: Text('Manga'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.menu_book),
                        label: Text('Livres'),
                      ),
                    ],
                    selected: {homeState.mangaBooksFilter},
                    onSelectionChanged: (set) {
                      controller.setMangaBooksFilter(set.first);
                    },
                  ),
                ),
            ],
          ),
          body: PageView(
            controller: controller.pageController,
            onPageChanged: (index) {
              controller.goToTab(index);
            },
            children: [
              _buildAnimeSeriesTab(
                context,
                homeState.animeSeriesFilter,
                homeData,
                ref,
                ol,
              ),
              _buildTabContentMangaBooks(
                context,
                homeState.mangaBooksFilter,
                homeData,
                ref,
                ol,
              ),
              _buildTabContent(context, 2, 0, homeData, ref, ol),
              _buildSearchTab(context, ref, ol),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: homeState.tabIndex,
            type: BottomNavigationBarType.fixed,
            onTap: (index) => controller.goToTab(index),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.movie),
                label: 'Anime & Séries',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.book),
                label: 'Manga & Livres',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.local_movies),
                label: 'Films',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.search),
                label: 'Recherche',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabContent(
    BuildContext context,
    int tabIndex,
    int filterIndex,
    HomeData homeData,
    WidgetRef ref,
    OpenLibraryService ol,
  ) {
    if (tabIndex == 2) {
      return SectionWidget(
        title: 'Films Tendances',
        items: homeData.movies,
        imageUrlGetter: (item) => (item as Movie).poster,
        titleGetter: (item) => item.title ?? 'Inconnu',
        onTap: (item) => _navigateToDetail(context, item, 'Films'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildTabContentMangaBooks(
    BuildContext context,
    int filterIndex,
    HomeData homeData,
    WidgetRef ref,
    OpenLibraryService ol,
  ) {
    return filterIndex == 0
        ? SectionWidget(
            title: 'Manga Tendances',
            items: homeData.manga,
            imageUrlGetter: (item) => (item as Manga).coverImageLarge,
            titleGetter: (item) =>
                item.titleRomaji ?? item.titleNative ?? 'Inconnu',
            onTap: (item) => _navigateToDetail(context, item, 'Manga'),
          )
        : SectionWidget(
            title: 'Livres Tendances',
            items: homeData.books,
            imageUrlGetter: (item) => (item as Book).coverImage,
            titleGetter: (item) => item.title ?? 'Inconnu',
            onTap: (item) => _navigateToDetail(context, item, 'Livres'),
          );
  }

  Widget _buildAnimeSeriesTab(
    BuildContext context,
    int filterIndex,
    HomeData homeData,
    WidgetRef ref,
    OpenLibraryService ol,
  ) {
    return filterIndex == 0
        ? SectionWidget(
            title: 'Anime Tendances',
            items: homeData.anime,
            imageUrlGetter: (item) => (item as Anime).coverImageLarge,
            titleGetter: (item) =>
                item.titleRomaji ?? item.titleNative ?? 'Inconnu',
            onTap: (item) => _navigateToDetail(context, item, 'Anime'),
          )
        : SectionWidget(
            title: 'Séries Tendances',
            items: homeData.tv,
            imageUrlGetter: (item) => (item as TvShow).poster,
            titleGetter: (item) => item.name ?? 'Inconnu',
            onTap: (item) => _navigateToDetail(context, item, 'Séries'),
          );
  }

  void _navigateToDetail(BuildContext context, dynamic item, String type) {
    switch (type) {
      case 'Anime':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailAnimePage(anime: item as Anime),
          ),
        );
        break;
      case 'Séries':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailTvPage(show: item as TvShow),
          ),
        );
        break;
      case 'Manga':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMangaPage(manga: item as Manga),
          ),
        );
        break;
      case 'Livres':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailBookPage(book: item as Book),
          ),
        );
        break;
      case 'Films':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMoviePage(movie: item as Movie),
          ),
        );
        break;
    }
  }

  Widget _buildSearchTab(
    BuildContext context,
    WidgetRef ref,
    OpenLibraryService ol,
  ) {
    final searchState = ref.watch(searchControllerProvider);
    final searchController = ref.read(searchControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              labelText: 'Rechercher',
              suffixIcon: IconButton(
                onPressed: () => _performSearch(ref),
                icon: const Icon(Icons.search),
              ),
            ),
            onChanged: (query) => searchController.setQuery(query),
            onSubmitted: (_) => _performSearch(ref),
          ),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Anime', label: Text('Anime')),
              ButtonSegment(value: 'Manga', label: Text('Manga')),
              ButtonSegment(value: 'Films', label: Text('Films')),
              ButtonSegment(value: 'Livres', label: Text('Livres')),
            ],
            selected: {searchState.type},
            onSelectionChanged: (set) {
              searchController.setType(set.first);
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children:
                const [
                      'Action',
                      'Adventure',
                      'Comedy',
                      'Drama',
                      'Fantasy',
                      'Horror',
                      'Mystery',
                      'Romance',
                      'Sci-Fi',
                      'Slice of Life',
                      'Sports',
                    ]
                    .map(
                      (genre) => FilterChip(
                        label: Text(genre),
                        selected: searchState.selectedGenres.contains(genre),
                        onSelected: (selected) =>
                            searchController.toggleGenre(genre),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: 12),
          Expanded(child: _buildSearchResults(context, ref, ol)),
        ],
      ),
    );
  }

  Future<void> _performSearch(WidgetRef ref) async {
    final state = ref.read(searchControllerProvider);
    final controller = ref.read(searchControllerProvider.notifier);
    final ani = ref.read(anilistServiceProvider);
    final omdb = ref.read(omdbServiceProvider);
    final gb = ref.read(googleBooksServiceProvider);

    if (state.query.trim().isEmpty) {
      controller.setResults([]);
      return;
    }

    controller.setLoading(true);
    try {
      List<dynamic> results = [];
      switch (state.type) {
        case 'Anime':
          results = await ani.searchAnime(state.query.trim(), perPage: 30);
          if (state.selectedGenres.isNotEmpty) {
            results = results
                .where(
                  (e) =>
                      e is Anime &&
                      (e.genres ?? []).any(
                        (g) => state.selectedGenres.contains(g),
                      ),
                )
                .toList();
          }
          break;
        case 'Manga':
          results = await ani.searchManga(state.query.trim(), perPage: 30);
          if (state.selectedGenres.isNotEmpty) {
            results = results
                .where(
                  (e) =>
                      e is Manga &&
                      (e.genres ?? []).any(
                        (g) => state.selectedGenres.contains(g),
                      ),
                )
                .toList();
          }
          break;
        case 'Films':
          results = await omdb.searchMovies(state.query.trim());
          break;
        case 'Livres':
          results = await gb.searchBooks(state.query.trim());
          break;
      }
      controller.setResults(results);
    } catch (_) {
      controller.setResults([]);
    } finally {
      controller.setLoading(false);
    }
  }

  Widget _buildSearchResults(
    BuildContext context,
    WidgetRef ref,
    OpenLibraryService ol,
  ) {
    final searchState = ref.watch(searchControllerProvider);

    if (searchState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (searchState.results.isEmpty && searchState.query.isNotEmpty) {
      return const Center(child: Text('Aucun résultat'));
    }
    if (searchState.results.isEmpty) {
      return const Center(child: Text('Effectuez une recherche'));
    }

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2 / 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 0.5,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      itemCount: searchState.results.length,
      itemBuilder: (context, i) {
        final item = searchState.results[i];
        return PosterCard(
          imageUrl: _searchImageFor(item, searchState.type, ol),
          title: _searchTitleFor(item, searchState.type),
          index: i,
          onTap: () => _onSearchResultTap(context, item, searchState.type),
          item: item,
        );
      },
    );
  }

  String? _searchImageFor(dynamic item, String type, OpenLibraryService ol) {
    switch (type) {
      case 'Anime':
        if (item is Anime) return item.coverImageLarge;
        return null;
      case 'Manga':
        if (item is Manga) return item.coverImageLarge;
        return null;
      case 'Films':
        if (item is Movie) return item.poster;
        return null;
      case 'Livres':
        if (item is Book) {
          return item.coverImage;
        }
        return null;
      default:
        return null;
    }
  }

  String? _searchTitleFor(dynamic item, String type) {
    switch (type) {
      case 'Anime':
        if (item is Anime) {
          return item.titleRomaji ?? item.titleNative ?? 'Unknown';
        }
        return 'Unknown';
      case 'Manga':
        if (item is Manga) {
          return item.titleRomaji ?? item.titleNative ?? 'Unknown';
        }
        return 'Unknown';
      case 'Films':
        if (item is Movie) return item.title ?? 'Unknown';
        return 'Unknown';
      case 'Livres':
        if (item is Book) return item.title ?? 'Unknown';
        return 'Unknown';
      default:
        return 'Unknown';
    }
  }

  void _onSearchResultTap(BuildContext context, dynamic item, String type) {
    switch (type) {
      case 'Anime':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailAnimePage(anime: item as Anime),
          ),
        );
        break;
      case 'Manga':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMangaPage(manga: item as Manga),
          ),
        );
        break;
      case 'Films':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailMoviePage(movie: item as Movie),
          ),
        );
        break;
      case 'Livres':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailBookPage(book: item as Book),
          ),
        );
        break;
    }
  }
}
