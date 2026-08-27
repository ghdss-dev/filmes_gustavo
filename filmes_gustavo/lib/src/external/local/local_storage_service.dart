
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class LocalStorageService {

  static Database? _db;

  static Future<Database> get database async {

    if (_db != null) return _db!;
    _db = await _initdb();

    return _db!;
  }

  static Future<Database> _initdb() async {

    final dbPath = await getDatabasesPath();

    print("DB Path: $dbPath");

    final path = join(dbPath, 'movies_app.db');

    return await openDatabase(

      path,
      version: 2,
      onCreate: (db, version)  async {

        await db.execute(

            '''
            CREATE TABLE user(
              
              id INTEGER PRIMARY KEY, 
              username TEXT, 
              password TEXT
            )
          '''
        );

        // Inserir usuário inicial
        await db.insert('user', {
          'id': 1,
          'username': 'admin',
          'password': '1234',
        });

        // Inserir usuário inicial
        await db.insert('user', {
          'id': 2,
          'username': 'ad',
          'password': '1234',
        });

        await db.execute(

          '''
            CREATE TABLE movies(
              
              id INTEGER PRIMARY KEY, 
              title TEXT, 
              year INTEGER,
              director TEXT, 
              price REAL, 
              sinopse TEXT, 
              cover BLOB
            )
          '''
        );

        await db.execute(

            '''
            CREATE TABLE rentals_movies(
              
              id INTEGER PRIMARY KEY AUTOINCREMENT, 
              user_id INTEGER, 
              movie_id INTEGER,
              rented_at TEXT, 
              watched INTEGER DEFAULT 0,
              FOREIGN KEY(movie_id) REFERENCES movies(id), 
              FOREIGN KEY(user_id) REFERENCES user(id)
            )
          '''
        );
      },

      onUpgrade: (db, oldVersion, newVersion) async {

        if (oldVersion < 2) {

          await db.insert('user', {

            'id': 2,
            'username': 'ad',
            'password': '1234',
          });
        }
      }
    );
  }


  // Operações de usuário
  Future<void> saveUser(int id, String username, String password) async {

    final db = await LocalStorageService.database;
    await db.insert('user', {

      'id': id,
      'username': username,
      'password': password,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<Map<String, dynamic>?> getUser(String username, String password) async {

   final db = await LocalStorageService.database;

   final result = await db.query(
     'user',
     where: 'username = ? AND password = ?',
     whereArgs: [username, password],
     limit: 1
   );

   print('Usuário encontrado no Sqlite: ');
   print(result);

   return result.isNotEmpty ? result.first : null;
  }

  // Recupera um usuário salvo localmente
  Future<Map<String, dynamic>?> getSalvador() async {

    final db = await LocalStorageService.database;

    final result = await db.query(
      'user',
      limit: 1,
    );

    print("USUÁRIO SALVO NO SQLITE: ");
    print(result);

    return result.isNotEmpty ? result.first : null;
  }

  // Operações de filmes alugados
  Future<void> saveRentedMovie(Map<String, dynamic> rental) async {

    final db = await LocalStorageService.database;
    await db.insert('rentals_movies', rental, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, dynamic>>> getRentedMovies(int userId) async {
    final db = await LocalStorageService.database;

    return await db.query(
      'rentals_movies',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Salvar ou atualizar filme no catálogo
  Future<void> saveMovies(Map<String, dynamic> movie) async {

    final db = await LocalStorageService.database;

    await db.insert(

      'movies',
      movie,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Recuperar todos os filmes disponíveis
  Future<List<Map<String, dynamic>>> getMovies() async {

    final db = await LocalStorageService.database;
    return await db.query('movies');
  }

  Future<void> clearRentedMovies() async {

    final db = await LocalStorageService.database;
    await db.delete('rentals_movies');
  }

  Future <void> deleteRentedMovie(int userId, int movieId) async {

    final db = await LocalStorageService.database;

    await db.delete(

      'rentals_movies',
      where: 'user_id = ? AND movie_id = ?',
      whereArgs: [userId, movieId],
    );
  }
}