import 'dart:nativewrappers/_internal/vm/lib/typed_data_patch.dart';

import '../../proto/lib/src/proto/packages.pb.dart';

class MovieData {

  // Converte um objeto Movie (Protobuf) para Map (SQlite)

  static Map<String, dynamic> toMap(Movie movie) {

    return {

      'id': movie.id,
      'title': movie.title,
      'year': movie.year,
      'director': movie.director,
      'price': movie.price,
      'sinopse': movie.sinopse,
      'cover': movie.cover,
    };
  }

  // Converte um Map (SQLITE) para objeto Movie (Protobuf)
  static Movie fromMap(Map<String, dynamic> map) {

    return Movie(

      id: map['id'],
      title: map['title'],
      year: map['year'],
      director: map['director'],
      price: map['price'],
      sinopse: map['sinopse'],
      cover: map['cover'] ?? Uint8List(0),
    );
  }

  // Converte uma lista de Maps (SQlite) para lista de Movies
  static List<Movie> fromMapList(List<Map<String, dynamic>> maps) {

    return maps.map((map) => fromMap(map)).toList();
  }
}