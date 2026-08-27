import 'package:filmes_gustavo/src/external/adapters/user_adapter.dart';
import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class UserDatasource {
  final client = http.Client();

  Future<User> login(User user) async {
    try {
      final response = await client.post(
        Uri.parse('http://127.0.0.1:8000/login'),
        body: UserAdapter.encodeUser(user),
      );

      if (response.statusCode == 200) {
        return UserAdapter.decodeProto(response.bodyBytes);
      } else {
        throw Exception('Server cant process request');
      }
    } catch (e) {
      throw Exception('Cant connect to server');
    }
  }
}
