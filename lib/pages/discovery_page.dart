import 'package:flutter/material.dart';

import '../entity/tv_show.dart';
import '../redux/app_state.dart';
import '../service/tv_service.dart';
import '../widget/tv_show_card_search.dart';
import 'tv_show_details_search.dart';

class DiscoveryPage extends StatefulWidget {
  const DiscoveryPage({super.key});

  @override
  State<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<DiscoveryPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<TvShow> _trending = [];
  List<TvShow> _onTheAir = [];
  List<TvShow> _popular = [];
  List<TvShow> _topRated = [];
  bool _isTrendingLoading = true;
  bool _isOnTheAirLoading = true;
  bool _isPopularLoading = true;
  bool _isTopRatedLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDiscoveryData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadDiscoveryData() async {
    try {
      final trending = await TvService().getTrendingTvShows();
      if (mounted) {
        setState(() {
          _trending = trending;
          _isTrendingLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isTrendingLoading = false);
    }

    try {
      final onTheAir = await TvService().getOnTheAirTvShows();
      if (mounted) {
        setState(() {
          _onTheAir = onTheAir;
          _isOnTheAirLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isOnTheAirLoading = false);
    }

    try {
      final popular = await TvService().getPopularTvShows();
      if (mounted) {
        setState(() {
          _popular = popular;
          _isPopularLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isPopularLoading = false);
    }

    try {
      final topRated = await TvService().getTopRatedTvShows();
      if (mounted) {
        setState(() {
          _topRated = topRated;
          _isTopRatedLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isTopRatedLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final savedTvShows = context.select((AppState state) => state.tvShows);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          dividerColor: Colors.transparent,
          onTap: (index) {
            setState(() {});
          },
          tabs: const [
            Tab(text: "Trending"),
            Tab(text: "On The Air"),
            Tab(text: "Popular"),
            Tab(text: "Top Rated"),
          ],
        ),
      ),
      body: Builder(
        builder: (context) {
          List<TvShow> currentList;
          bool isLoading;

          if (_tabController.index == 0) {
            currentList = _trending;
            isLoading = _isTrendingLoading;
          } else if (_tabController.index == 1) {
            currentList = _onTheAir;
            isLoading = _isOnTheAirLoading;
          } else if (_tabController.index == 2) {
            currentList = _popular;
            isLoading = _isPopularLoading;
          } else {
            currentList = _topRated;
            isLoading = _isTopRatedLoading;
          }

          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (currentList.isEmpty) {
            return const Center(child: Text('Could not load series'));
          }

          return ListView.builder(
            key: PageStorageKey('discovery_list_${_tabController.index}'),
            itemCount: currentList.length,
            padding: EdgeInsets.only(top: 4, bottom: 75),
            itemBuilder: (context, index) {
              final tvShow = currentList[index];
              return TvShowCardSearch(
                key: ValueKey(tvShow.id),
                tvShow: tvShow,
                isSaved: savedTvShows.any((savedShow) => savedShow.id == tvShow.id),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => TvShowDetailsSearch(tvShowId: tvShow.id!)));
                },
              );
            },
          );
        },
      ),
    );
  }
}
