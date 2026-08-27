import 'dart:typed_data';

import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';
import 'package:filmes_gustavo/src/presenter/stores/user_store.dart';
import 'package:provider/provider.dart';
import 'package:filmes_gustavo/src/proto/lib/src/proto/packages.pb.dart';
import 'package:flutter/material.dart';

class MoviesRental extends StatefulWidget {
  final Movie movie;
  final void Function(Movie movie) onRental;

  const MoviesRental({
    super.key,
    required this.movie,
    required this.onRental,
  });

  @override
  State<MoviesRental> createState() => _MoviesRentalState();
}

class _MoviesRentalState extends State<MoviesRental> {
  bool _rentalInProgress = false;

  Future<void> _rentalMovie() async {
    if (_rentalInProgress) return;

    setState(() {
      _rentalInProgress = true;
    });

    try {
      final userStore = context.read<UserStore>();
      final user = userStore.user;

      if (user == null) {
        throw Exception('Usuário não está autenticado.');
      }

      final rental = Rental(
        userId: user.id,
        movieId: widget.movie.id,
      );

      final rentalBytes = rental.writeToBuffer();

      debugPrint('Rental criado com protobuf.');
      debugPrint('userId: ${rental.userId}');
      debugPrint('movieId: ${rental.movieId}');
      debugPrint('bytes: ${rentalBytes.length}');

      final storage = LocalStorageService();

      await storage.saveRentedMovie({
        'user_id': rental.userId,
        'movie_id': rental.movieId,
        'rented_at': DateTime.now().toIso8601String(),
        'watched': 0,
      });

      widget.onRental(widget.movie);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filme alugado com sucesso!')),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erro ao realizar aluguel: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao alugar filme: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _rentalInProgress = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;

    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        title: Text(
          "workshop_Flutter",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.deepPurple[800],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          padding: EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Lado esquerdo (imagem + preço)
              Expanded(
                flex: 4,
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: movie.cover.isNotEmpty
                          ? Image.memory(
                        Uint8List.fromList(movie.cover),
                        height: MediaQuery.of(context).size.height * 0.3, // 30% da tela
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                          : Container(
                        height: MediaQuery.of(context).size.height * 0.3,
                        width: double.infinity,
                        color: Colors.grey[700],
                        child: const Center(
                          child: Icon(
                            Icons.movie,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "R\$ ${movie.price.toStringAsFixed(2)}",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(width: 16),

              // Lado direito (conteúdo + botões)
              Expanded(
                flex: 6,
                child: Column(
                  children: [
                    // Conteúdo rolável
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              movie.title,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 8),

                            // Sinopse como SelectableText
                            SelectableText(
                              movie.sinopse.isNotEmpty
                                  ? movie.sinopse
                                  : "Sem descrição disponível.",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                height: 1.4, // espaçamento entre linhas
                              ),
                              textAlign: TextAlign.justify, // texto justificado
                            ),

                            SizedBox(height: 20),
                            Row(
                              children: [
                                Text("Year: ",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(width: 4),
                                Text(
                                  movie.year.isNotEmpty
                                      ? movie.year
                                      : "Desconhecido",
                                  style: TextStyle(color: Colors.white),
                                ),
                                SizedBox(width: 40),
                                Text("Director",
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.bold)),
                                SizedBox(width: 4),
                                Text(
                                  movie.director.isNotEmpty
                                      ? movie.director
                                      : "Desconhecido",
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Botões fixos no rodapé
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _rentalInProgress
                              ? null
                              : () {
                            Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white70,
                            side: BorderSide(color: Colors.white70),
                          ),
                          child: Text("Cancel"),
                        ),
                        SizedBox(width: 12),
                        ElevatedButton(
                          onPressed:
                          _rentalInProgress ? null : _rentalMovie,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white),
                          child: _rentalInProgress
                              ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2),
                          )
                              : Text("Rental",
                              style: TextStyle(color: Colors.black)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
