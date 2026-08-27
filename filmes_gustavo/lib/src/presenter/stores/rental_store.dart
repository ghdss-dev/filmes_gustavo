import 'package:filmes_gustavo/src/external/datasource/rental_datasource.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';
import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';

import 'package:flutter/material.dart';

class RentalStore extends ChangeNotifier {

  final RentalDatasource _datasource = RentalDatasource();
  final LocalStorageService _localStorage = LocalStorageService();

  List<Movie> _rentedMovies = [];
  List<Movie> get rentedMovies => _rentedMovies;

  bool _isLoading = false;
  String? _errorMessage;
  bool _success = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get success => _success;

  void _setLoading(bool value) {

    _isLoading = value;
    notifyListeners();
  }

  /// Alugar um filme (backend + persistência local)
  Future<void> rentalMovie(Rental rental) async {

    _setLoading(true);

    try {

      final result = await _datasource.rentalMovie(rental);
      _success = result;
      _errorMessage = result ? null : 'Falha ao alugar o filme';

      if (result) {

        await _localStorage.saveRentedMovie({

          'user_id': rental.userId,
          'movie_id': rental.movieId,
          'rented_at': DateTime.now().toIso8601String(),
          'watched': 0,

        });
      }
    } catch (e) {

      _errorMessage = e.toString();
      _success = false;

    } finally {

      _setLoading(false);
    }
  }

  /* Marcar como "assistido" (backend + persistência local) */
  Future<void> watchMovie(Rental rental) async {

    _setLoading(true);

    try {

      final result = await _datasource.watchMovie(rental);
      _success = result;
      _errorMessage = result ? null : 'Falha ao marcar o filme como assistido';

      if (result) {

        final db = await LocalStorageService.database;
        await db.update(

          'rentals_movies',
          {'watched': 1},
          where: 'user_id = ? AND movie_id = ?',
          whereArgs: [rental.userId, rental.movieId],
        );
      }

    } catch (e) {

      _errorMessage = e.toString();
      _success = false;

    } finally {

      _setLoading(false);
    }
  }

  /* Recuperar filmes alugados do SQLITE */
  Future<List<Map<String, dynamic>>> getLocalRentedMovies(int userId) async {

    return await _localStorage.getRentedMovies(userId);
  }

  Future<void> deleteRental(int userId, int movieId) async {

    await _localStorage.deleteRentedMovie(userId, movieId);
    _rentedMovies.removeWhere((movie) => movie.id == movieId);

    notifyListeners();
  }

}
