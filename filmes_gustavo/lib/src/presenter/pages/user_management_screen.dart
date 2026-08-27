import 'package:flutter/material.dart';
import 'package:filmes_gustavo/src/external/local/local_storage_service.dart';

class UserManagementScreen extends StatefulWidget {

  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {

  final LocalStorageService _storage = LocalStorageService();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  List<Map<String, dynamic>> _users = [];
  int? _editingUserId;

  @override
  void initState() {

    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {

    final db = await LocalStorageService.database;
    final users = await db.query('user', orderBy: 'username');

    setState(() {
      _users = users;
    });

  }

  Future<void> _saveUser() async {

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(content: Text("Preencha todos os campos")),

      );

      return;
    }

    final db = await LocalStorageService.database;

    try {

      if (_editingUserId == null) {

        // Inserir novo usuário
        await db.insert('user', {

          'username': username,
          'password': password,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Usuário cadastrado com sucesso")),
        );

      } else {

        // Atualizar usuário existente
        await db.update(
          'user',
          {
            'username': username,
            'password': password,
          },
          where: 'id = ?',
          whereArgs: [_editingUserId],
        );

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(content: Text("Usuário atualizado com sucesso")),
        );
      }

      _clearForm();
      await _loadUsers();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro: $e"))
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _deleteUser(int id) async {

    final db = await LocalStorageService.database;

    await db.delete(
      'user',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (_editingUserId == id) {

      _clearForm();
    }

    ScaffoldMessenger.of(context).showSnackBar(

      const SnackBar(content: Text("Usuário excluído")),
    );

    await _loadUsers();
  }

  void _clearForm() {

    _usernameController.clear();
    _passwordController.clear();

    setState(() => _editingUserId = null);
  }

  void _populateForm(Map<String, dynamic> user) {

    _usernameController.text = user['username'];
    _passwordController.text = user['password'];
    setState(() => _editingUserId = user['id']);

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Gerenciamento de Usuários"),
        backgroundColor: Colors.deepPurple,
      ),

      backgroundColor: Colors.deepPurple[900],
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // Formulário
            TextField(
              controller: _usernameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Usuário',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.white70
                  )
                ),

                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)
                )
              ),
            ),

            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Senha',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white70),
                ),

                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white)
                )
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [

                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveUser,
                    style: ElevatedButton.styleFrom(

                      backgroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(45),
                    ),

                    child: Text(
                      _editingUserId == null ? 'Cadastrar' : 'Atualizar',

                      style: const TextStyle(color: Colors.deepPurple),
                    ),
                  ),
                ),

                if (_editingUserId != null) ...[

                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_editingUserId != null) {

                          _deleteUser(_editingUserId!);
                        }
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        minimumSize: const Size.fromHeight(45),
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
            const SizedBox(height: 8),

            // Lista de usuários
            Expanded(
              child: _users.isEmpty ? const Center(

                child: Text(
                  'Nenhum usuário cadastrado',
                  style: TextStyle(color: Colors.white70),
                ),
              ): ListView.builder(
                itemCount: _users.length,
                itemBuilder: (context, index) {

                  final user = _users[index];
                  return ListTile(
                    tileColor: Colors.deepPurple[800],
                    title: Text(
                      user['username'],
                      style: const TextStyle(
                        color: Colors.white70
                      ),
                    ),

                    subtitle: Text(
                      'ID: ${user['id']}',
                      style: const TextStyle(color: Colors.white70),
                    ),

                    onTap: () {

                      _populateForm(user);
                    },
                  );
                },
              )
            )
          ],
        ),
      ),
    );
  }
}