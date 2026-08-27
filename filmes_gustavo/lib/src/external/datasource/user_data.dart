import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';

class UserData {

  final User user;

  UserData(this.user);

  String get username => user.username;
  String get password => user.password;

}