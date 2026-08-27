import 'package:filmes_gustavo/src/external/datasource/movie_datasource.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';
import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';

import 'package:flutter/material.dart';

class MovieStore extends ChangeNotifier {

  final MovieDatasource _movieDatasource = MovieDatasource();
  final LocalStorageService _localStorage = LocalStorageService();

  List<Movie> _availableMovies = [];
  List<Movie> _rentedMovies = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Movie> get availableMovies => _availableMovies;
  List<Movie> get rentedMovies => _rentedMovies;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// método interno para atualizar estado de loading
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// Buscar todos os filmes disponíveis (backend + cache local)
  Future<void> fetchAvailableMovies() async {

    _setLoading(true);

    try {
      final movies = await _movieDatasource.getavailableMovies();
      _availableMovies = movies;
      _errorMessage = null;

      // salvar no SQlite
      for (var movie in movies) {

        await _localStorage.saveMovies({

          'id': movie.id,
          'title': movie.title,
          'year': movie.year,
          'director': movie.director,
          'price': movie.price,
          'sinopse': movie.sinopse,
          'cover': movie.cover,
        });
      }

    } catch (e) {

      _errorMessage = e.toString();

      // fallback: carregar do SQlite
      final cached = await _localStorage.getMovies();
      _availableMovies = cached.map((m) => Movie(

        id: m['id'],
        title: m['title'],
        year: m['year'],
        director: m['director'],
        price: m['price'],
        sinopse: m['sinopse'],
        cover: m['cover']
      )).toList();

    } finally {

      _setLoading(false);
    }
  }

  // Registrar filmes alugados por usuário
  Future<void> registerMoviesRentalByUser(User user) async {

    _setLoading(true);

    try {

      final movies = await _movieDatasource.registermoviesRentalByUser(user);
      _rentedMovies = movies;
      _errorMessage = null;

      // Salvar no SQlite
      for (var movie in movies) {

        await _localStorage.saveMovies({

          'user_id': user.id,
          'movie_id': movie.id,
          'rented_at': DateTime.now().toIso8601String(),
          'watched': 0,
        });
      }

    } catch (e) {

      _errorMessage = e.toString();

    } finally {

      _setLoading(false);
    }
  }

  void addRentedMovie(Movie movie, User user) async {

    if (!_rentedMovies.contains(movie)) {

     _rentedMovies.add(movie);
     notifyListeners();

     // Salvar no SQlite
      await _localStorage.saveRentedMovie({

        'user_id': user.id,
        'movie_id': movie.id,
        'rented_at': DateTime.now().toIso8601String(),
        'watched': 0,
      });
    }
  }
}
