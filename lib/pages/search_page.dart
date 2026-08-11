import 'package:animations/animations.dart';
import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../redux/app_state.dart';
import '../service/tv_service.dart';
import '../util/toast_utils.dart';
import '../widget/tv_show_card_search.dart';
import 'tv_show_details_search.dart';
import '../util/theme_extension.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  List<TvShow> _results = [];
  bool _isLoading = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _isSearching = _searchController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) async {
    if (query.isEmpty) {
      setState(() {
        _results = [];
        _isSearching = false;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final results = await TvService().searchTvShows(query);
      if (mounted) {
        setState(() {
          _results = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      ToastUtils.showErrorMessage('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedTvShows = context.select((AppState state) => state.tvShows);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: SearchBar(
                controller: _searchController,
                autoFocus: true,
                leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
                hintText: 'Search series...',
                onSubmitted: _search,
                elevation: WidgetStateProperty.all(0),
                backgroundColor: WidgetStateProperty.all(context.colors.surfaceContainerHigh),
                trailing: [
                  if (_isSearching)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _results = [];
                          _isSearching = false;
                        });
                      },
                    )
                  else
                    IconButton(icon: const Icon(Icons.search), onPressed: () => _search(_searchController.text)),
                ],
              ),
            ),
            Expanded(
              child: PageTransitionSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation, secondaryAnimation) {
                  return FadeThroughTransition(
                    fillColor: Colors.transparent,
                    animation: animation,
                    secondaryAnimation: secondaryAnimation,
                    child: child,
                  );
                },
                child: _isLoading
                    ? const Center(key: ValueKey('loading_search'), child: CircularProgressIndicator())
                    : _results.isEmpty && _isSearching
                    ? const Center(key: ValueKey('no_results'), child: Text('No results found'))
                    : _results.isEmpty && !_isSearching
                    ? const Center(key: ValueKey('initial'), child: Text('Search for a TV Show'))
                    : ListView.builder(
                        key: const ValueKey('results_list'),
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final tvShow = _results[index];
                          return TvShowCardSearch(
                            key: ValueKey(tvShow.id),
                            tvShow: tvShow,
                            isSaved: savedTvShows.any((savedShow) => savedShow.id == tvShow.id),
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => TvShowDetailsSearch(tvShowId: tvShow.id!)));
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
