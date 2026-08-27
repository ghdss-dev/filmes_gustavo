import 'package:filmes_gustavo/src/external/datasource/user_datasource.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';
import 'package:flutter/foundation.dart';

import '../../proto/lib/src/proto/packages.pb.dart';

class UserStore extends ChangeNotifier {

  final userdatasource = UserDatasource();
  final LocalStorageService _localStorage = LocalStorageService();

  User _user = User(username: '', password: '');

  User get user => _user;

  /* Função para logar no sistema (backend + persistência local) */

  /*Future<bool> login(String username, String password) async {

    try {

      _user.username = username;
      _user.password = password;

      _user = await userdatasource.login(_user);

      // Salvar no SQLITE
      await _localStorage.saveUser(_user.id, _user.username, _user.password);

      notifyListeners();

      return true;

    } on Exception catch (e) {

      return false;
    }
  }*/

  Future<bool> login(String username, String password) async {
    try {
      // tenta buscar no SQLite
      final localUser = await _localStorage.getUser(username, password);

      if (localUser != null) {

        _user = User(

          id: localUser['id'],
          username: localUser['username'],
          password: localUser['password'],
        );

        print(
          "Login local realizado: ${_user.username} - ID: ${_user.id}",
        );

        notifyListeners();
        return true;
      }

      // se não encontrou no SQLite, tenta backend
      _user.username = username;
      _user.password = password;
      _user = await userdatasource.login(_user);

      await _localStorage.saveUser(_user.id, _user.username, _user.password);
      notifyListeners();

      return true;

    } catch (e) {

      print("Erro no login: $e");
      return false;
    }
  }

  // Recuperar usuário salvo no SQlite (para manter sessão ativa)
  /*Future<void> loadUserFromLocal() async {

    final localUser = await _localStorage.getSavedUser();

    if (localUser != null) {

      _user = User(

        id: localUser['id'],
        username: localUser['username'],
        password: localUser['password'],
      );

      notifyListeners();
    }
  }*/

  // Logout: limpar usuário do SQLITE
  Future<void> logout() async {

    final db = await LocalStorageService.database;
    //await db.delete('user');
    _user = User(username: '', password: '');
    notifyListeners();
  }
}
