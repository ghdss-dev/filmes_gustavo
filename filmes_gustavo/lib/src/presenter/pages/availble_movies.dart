import 'dart:typed_data';

import 'package:filmes_gustavo/src/presenter/pages/login_movies.dart';
import 'package:filmes_gustavo/src/presenter/pages/movie_management_screen.dart';
import 'package:filmes_gustavo/src/presenter/pages/movies_rental.dart';

import 'package:filmes_gustavo/src/presenter/stores/user_store.dart';
import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AvailbleMoviesPage extends StatefulWidget {
  const AvailbleMoviesPage({super.key});

  @override
  State<AvailbleMoviesPage> createState() => _AvailbleMoviesPage();
}

class _AvailbleMoviesPage extends State<AvailbleMoviesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final LocalStorageService _storage = LocalStorageService();

  List<Movie> movies = [];

  List<Movie> rentalMovies = [];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadMoviesFromDatabase();
      await _loadRentedMovies();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadRentedMovies() async {
    final userStore = context.read<UserStore>();

    final user = userStore.user;

    if (user == null) {
      return;
    }

    final int? userId = int.tryParse(user.id.toString());

    if (userId == null) {
      debugPrint('ID do usuário inválido: ${user.id}');
      return;
    }

    final rentals = await _storage.getRentedMovies(userId);

    final rentedMovies = <Movie>[];

    for (final rental in rentals) {
      final movieId = rental['movie_id'];

      if (movieId == null) {
        continue;
      }

      try {
        final movie = movies.firstWhere(
              (movie) => movie.id == movieId,
        );

        rentedMovies.add(movie);
      } catch (_) {
        debugPrint('Filme com ID $movieId não encontrado no catálogo local.');
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      rentalMovies = rentedMovies;
    });
  }

  void _addRentedMovie(Movie movie) {
    setState(() {
      if (!rentalMovies.contains(movie)) {
        rentalMovies.add(movie);
      }

      _tabController.animateTo(1);
    });
  }

  Future<void> _loadMoviesFromDatabase() async {

    final moviesDb = await _storage.getMovies();

    for (final m in moviesDb) {
      debugPrint(
          "Filme: ${m['title']} - bytes da capa: ${(m['cover'] as Uint8List?)?.length ?? 0}"
      );
    }

    setState(() {

      movies.clear();

      movies.addAll(
        moviesDb.map((m) => Movie(
          id: m['id'],
          title: m['title'],
          year: m['year'].toString(),
          director: m['director'],
          price: (m['price'] as num).toDouble(),
          sinopse: m['sinopse'] ?? '',
          cover: List<int>.from(m['cover'] ?? [])
        )),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final userStore = context.watch<UserStore>();

    final user = userStore.user;

    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SignInScreen()),
            );
          },
        ),
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 18,
              child: Icon(Icons.person, color: Colors.deepPurple),
            ),
            const SizedBox(width: 10),
            Text(
              user?.username ?? "Usuário",
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.movie),
            tooltip: 'Gerenciar Filmes',
            onPressed: () async {
              final novoFilmeMap = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MovieManagementScreen()),
              );

              if (novoFilmeMap != null) {

                await _loadMoviesFromDatabase();

                _tabController.animateTo(0);
              }
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Available movies"),
            Tab(text: "Movies rental")
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMoviesGrid(),
          _buildRentedMoviesList(),
        ],
      ),
    );
  }

  Widget _buildMoviesGrid() {
    return GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.55,
        ),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          MoviesRental(movie: movie, onRental: _addRentedMovie)));
            },
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.deepPurple[800],
                  borderRadius: BorderRadius.circular(8)),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                      child: movie.cover.isNotEmpty
                          ? Image.memory(Uint8List.fromList(movie.cover), fit: BoxFit.cover)
                          : Container(
                        color: Colors.grey[700],
                        child: const Icon(Icons.movie, color: Colors.white, size: 60),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      movie.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    "R\$ ${movie.price.toStringAsFixed(2)}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        });
  }

  Widget _buildRentedMoviesList() {
    if (rentalMovies.isEmpty) {
      return const Center(
        child: Text(
          "Nenhum filme alugado ainda",
          style: TextStyle(color: Colors.white, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: rentalMovies.length,
      itemBuilder: (context, index) {
        final movie = rentalMovies[index];
        return Card(
            color: Colors.deepPurple[800],
            child: ListTile(
              leading: movie.cover.isNotEmpty
                  ? Image.memory(
                Uint8List.fromList(movie.cover),
                width: 50,
                fit: BoxFit.cover,
              )
                  : const Icon(Icons.movie),
              title: Text(
                movie.title,
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text("R\$ ${movie.price.toStringAsFixed(2)}",
                  style: const TextStyle(color: Colors.white70)),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () async {
                  final userStore = context.read<UserStore>();
                  final user = userStore.user;
                  if (user == null) return;

                  final int? userId = int.tryParse(user.id.toString());
                  if (userId == null) return;

                  await _storage.deleteRentedMovie(userId, movie.id);

                  setState(() {
                    rentalMovies.removeAt(index);
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Aluguel do filme removido!")),
                  );
                },
              ),
            ));
      },
    );
  }
}
