
import 'package:filmes_gustavo/src/external/adapters/user_adapter.dart';
import 'package:http/http.dart' as http;
import 'package:filmes_gustavo/src/external/adapters/movie_adapter.dart';

import '../../proto/lib/src/proto/packages.pb.dart';


class MovieDatasource {

  final client = http.Client();

  Future<List<Movie>> getavailableMovies() async {
    try {
      final response = await client.get(
        Uri.parse('http://127.0.0.1:8000/available-movies'),
      );

      if (response.statusCode == 200) {

        return MovieAdapter.decodeProto(response.bodyBytes);

      } else {

        throw Exception('Server cant process request');

      }

    } catch (e) {

      throw Exception('Cant connet to server');
    }

  }

  Future<List<Movie>> registermoviesRentalByUser(User user) async {

    try {

      final response = await client.post(

        Uri.parse('http://127.0.0.1:8000/movies-rental-by-user'),

        body: UserAdapter.encodeUser(user),
      );

      if (response.statusCode == 200) {

        return MovieAdapter.decodeProto(response.bodyBytes);

      } else {

        throw Exception('Server cant process request');
      }

    } catch (e) {

      throw Exception('Cant connet to server');

    }
  }

}
