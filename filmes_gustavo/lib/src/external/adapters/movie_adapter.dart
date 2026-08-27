import 'dart:typed_data';

import '../../proto/lib/src/proto/packages.pb.dart';

class MovieAdapter {

  static List<Movie> decodeProto(Uint8List encodedMovies) {

    try {

      final moviesWrapper = Movies.fromBuffer(encodedMovies);

      return moviesWrapper.movies;

    } catch (e) {

      throw Exception('Erro ao decodificar o proto de Movie');

    }

  }

  static Uint8List encodeMovie(Movie movie) {

    return movie.writeToBuffer();
  }
}
