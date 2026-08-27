import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';

class MovieManagementScreen extends StatefulWidget {
  const MovieManagementScreen({super.key});

  @override
  State<MovieManagementScreen> createState() => _MovieManagementScreen();
}

class _MovieManagementScreen extends State<MovieManagementScreen> {
  final LocalStorageService _storage = LocalStorageService();

  final _titleController = TextEditingController();
  final _yearController = TextEditingController();
  final _directorController = TextEditingController();
  final _priceController = TextEditingController();
  final _sinopseController = TextEditingController();

  Uint8List? _coverImageBytes; // bytes da imagem selecionada
  int? _editingMovieId;

  List<Map<String, dynamic>> _movies = [];

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _directorController.dispose();
    _priceController.dispose();
    _sinopseController.dispose();
    super.dispose();
  }

  Future<void> _pickCoverImage() async {
    final XTypeGroup typeGroup = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png', 'bmp', 'gif'],
    );

    final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);

    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _coverImageBytes = bytes;
      });
    }
  }

  void _populateForm(Map<String, dynamic> movie) {
    setState(() {
      _titleController.text = movie['title']?.toString() ?? '';
      _yearController.text = movie['year']?.toString() ?? '';
      _directorController.text = movie['director']?.toString() ?? '';
      _priceController.text = movie['price']?.toString() ?? '';
      _sinopseController.text = movie['sinopse']?.toString() ?? '';
      _coverImageBytes = movie['cover'] is Uint8List ? movie['cover'] : null;
      _editingMovieId = movie['id'] as int?;
    });
  }

  @override
  void initState() {
    super.initState();
    _loadMovies();
  }

  Future<void> _loadMovies() async {
    final db = await LocalStorageService.database;
    final movies = await db.query('movies', orderBy: 'title');

    setState(() {
      _movies = movies;
    });
  }

  Future<void> _saveMovie() async {
    final title = _titleController.text.trim();
    final year = _yearController.text.trim();
    final director = _directorController.text.trim();
    final priceText = _priceController.text.trim();
    final sinopse = _sinopseController.text.trim();

    if (title.isEmpty || year.isEmpty || director.isEmpty || priceText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos obrigatórios')),
      );
      return;
    }

    final price = double.tryParse(priceText);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preço inválido')),
      );
      return;
    }

    final Map<String, dynamic> movieData = {
      'title': title,
      'year': year,
      'director': director,
      'price': price,
      'sinopse': sinopse,
      'cover': _coverImageBytes,
    };

    try {
      final db = await LocalStorageService.database;
      int id;
      if (_editingMovieId == null) {
        id = await db.insert('movies', movieData);
      } else {
        await db.update(
          'movies',
          movieData,
          where: 'id = ?',
          whereArgs: [_editingMovieId],
        );
        id = _editingMovieId!;
      }

      movieData['id'] = id;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_editingMovieId == null
              ? 'Filme cadastrado!'
              : 'Filme atualizado!'),
        ),
      );

      Navigator.pop(context, movieData);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar filme: $e')),
      );
    }
  }

  void _clearForm() {
    _titleController.clear();
    _yearController.clear();
    _directorController.clear();
    _priceController.clear();
    _sinopseController.clear();
    setState(() {
      _coverImageBytes = null;
      _editingMovieId = null;
    });
  }

  Future<void> _deleteMovie(int id) async {
    final db = await LocalStorageService.database;
    await db.delete(
      'movies',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (_editingMovieId == id) {
      _clearForm();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Filme excluído')),
    );

    await _loadMovies();
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Text(_editingMovieId == null ? 'Cadastrar Filme' : 'Editar Filme'),
        backgroundColor: Colors.deepPurple,
      ),
      backgroundColor: Colors.deepPurple[900],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickCoverImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white70),
                ),
                child: _coverImageBytes != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(_coverImageBytes!, fit: BoxFit.cover),
                )
                    : const Center(
                  child: Text(
                    'Toque para selecionar imagem',
                    style: TextStyle(color: Colors.deepPurple),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título *',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: 'Ano *',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _directorController,
              decoration: const InputDecoration(
                labelText: 'Diretor *',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Preço *',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _sinopseController,
              decoration: const InputDecoration(
                labelText: 'Sinopse',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: Colors.white70)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveMovie,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(
                      _editingMovieId == null ? 'Cadastrar' : 'Atualizar',
                      style: const TextStyle(color: Colors.deepPurple),
                    ),
                  ),
                ),
                if (_editingMovieId != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_editingMovieId != null) {
                          _deleteMovie(_editingMovieId!);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: const Text(
                        'Excluir',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            const Divider(color: Colors.white70),
            SizedBox(
              height: 400, // Altura fixa para lista
              child: _movies.isEmpty
                  ? const Center(
                  child: Text(
                    'Nenhum filme cadastrado',
                    style: TextStyle(color: Colors.white70),
                  ))
                  : ListView.builder(
                itemCount: _movies.length,
                itemBuilder: (context, index) {
                  final movie = _movies[index];
                  return ListTile(
                    tileColor: Colors.deepPurple[800],
                    title: Text(
                      movie['title'],
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Text(
                      'Ano: ${movie['year']} - Diretor: ${movie['director']}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                    onTap: () {
                      _populateForm(movie);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
