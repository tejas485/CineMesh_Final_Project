// lib/recommendation_grid.dart
import 'package:flutter/material.dart';
import 'package:standalone_cine_mesh/components/movie_card.dart';

class MeshRecommendationGrid extends StatelessWidget {
  final List<Map<String, dynamic>> movies;
  final String userUid;
  final Color currentAccent;
  final Function(String key, int id, String dataValue) onPreferenceSave;

  const MeshRecommendationGrid({
    super.key,
    required this.movies,
    required this.userUid,
    required this.currentAccent,
    required this.onPreferenceSave,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        // Enforces an elegant layout wrapper to handle fade shifts smoothly
        return AnimatedMovieCardWrapper(
          movieMap: movies[index],
          index: index,
          accent: currentAccent,
          actionCallback: onPreferenceSave,
        );
      },
    );
  }
}

class AnimatedMovieCardWrapper extends StatefulWidget {
  final Map<String, dynamic> movieMap;
  final int index;
  final Color accent;
  final Function(String key, int id, String dataValue) actionCallback;

  const AnimatedMovieCardWrapper({
    super.key,
    required this.movieMap,
    required this.index,
    required this.accent,
    required this.actionCallback,
  });

  @override
  State<AnimatedMovieCardWrapper> createState() => _AnimatedMovieCardWrapperState();
}

class _AnimatedMovieCardWrapperState extends State<AnimatedMovieCardWrapper> {
  double _opacityLevel = 0.0;

  @override
  void initState() {
    super.initState();
    // Creates a slight layout step increment delay based on the card positioning index
    Future.delayed(Duration(milliseconds: widget.index * 120), () {
      if (mounted) setState(() => _opacityLevel = 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _opacityLevel,
      duration: const Duration(milliseconds: 600), // Smooth 0.6 seconds bloom profile
      curve: Curves.easeInOutCubic,
      child: TmdbMovieDisplayCard(
        movieData: widget.movieMap,
        fallbackIndex: widget.index,
        currentAccent: widget.accent,
        isDark: Theme.of(context).brightness == Brightness.dark,
        onAction: widget.actionCallback,
      ),
    );
  }
}
