import 'dart:typed_data';

import '../../proto/lib/src/proto/packages.pb.dart';


class UserAdapter {

  static User decodeProto(Uint8List endodedUser) {

    try {

      final user = User.fromBuffer(endodedUser);
      return user;

    } catch (e) {

      throw Exception("Erro ao decodificar o proto de User");

    }

  }

  static Uint8List encodeUser(User user) {

    final encodedUser = user.writeToBuffer();
    return encodedUser;

  }
}
