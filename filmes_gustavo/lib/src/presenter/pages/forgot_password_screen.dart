
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';

class ForgotPasswordScreen extends StatefulWidget {

  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {

  final _usernameController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _userFound = false;
  bool _isLoading = false;
  Map<String, dynamic> ? _userData;

  final LocalStorageService _storage = LocalStorageService();

  Future<void> _findUser() async {

    final username = _usernameController.text.trim();

    if (username.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text("Por favor, insira o nome de usuário"))
      );

      return;
    }

    setState(() {
      _isLoading = true;
      _userFound = false;
      _userData = null;
    });

    try {

      final db = await LocalStorageService.database;

      final result = await db.query(

        'user',
        where: 'username = ?',
        whereArgs: [username],
        limit: 1,
      );

      if (result.isNotEmpty) {

        setState(() {
          _userFound = true;
          _userData = result.first;
        });

      } else {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(content: Text('Usuário não encontrado')),
        );
      }

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao buscar usuário: $e")),
      );

    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resetPassword() async {

    final newPassword = _newPasswordController.text.trim();

    if (newPassword.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text('Por favor, insira a nova senha')),
      );

      return;
    }

    try {

      final db = await LocalStorageService.database;

      await db.update(

        'user',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [_userData!['id']],
      );

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text('Senha atualizada com sucesso !')),
      );

      Navigator.pop(context);

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(content: Text('Erro ao atualizar senha: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.deepPurple[900],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: const Text('Esqueci minha senha'),
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator(color: Colors.white)) : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
                'Informe seu nome de usuário para recuperar sua senha.',
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _usernameController,
              style: const TextStyle(
                color: Colors.white
              ),

              decoration:  const InputDecoration(
                labelText: 'Nome de usuário',
                labelStyle: TextStyle(color: Colors.white70),

                  enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white)
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  )
              ),
            ),

            const SizedBox(height: 12),
            ElevatedButton(

              onPressed: _findUser,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(44),
              ),

              child: const Text(
                'Buscar usuário',
                style: TextStyle(color: Colors.deepPurple),
              ),
            ),

            if (_userFound) ...[

              const SizedBox(height: 24),
              const Text(
                'Usuário encontrado ! Insira sua nova senha abaixo: ',

                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 12),

              TextField(
                controller: _newPasswordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),

                decoration: const InputDecoration(
                  labelText: 'Nova Senha',
                  labelStyle: TextStyle(color: Colors.white70),

                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white70)
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _resetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: Size.fromHeight(44),
                ),

                child: const Text(
                  'Atualizar senha',
                  style: TextStyle(
                    color: Colors.deepPurple
                  ),
                ),
              )
            ]
          ],
        ),
      )
    );
  }
}