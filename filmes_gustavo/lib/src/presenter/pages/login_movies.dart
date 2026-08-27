import 'package:filmes_gustavo/src/presenter/pages/forgot_password_screen.dart';
import 'package:filmes_gustavo/src/presenter/pages/user_management_screen.dart';
import 'package:flutter/material.dart';
import 'package:filmes_gustavo/src/presenter/stores/user_store.dart';
import 'availble_movies.dart';
import '../config/common_widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  Future<void> _login() async {
  final store = Provider.of<UserStore>(context, listen: false);

  final success = await store.login(
    _usernameController.text,
    _passwordController.text,
  );

  if (success) {
    // aqui você já tem store.user preenchido com o user do backend
    print("Login ok: ${store.user.username}");

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AvailbleMoviesPage()),
    );
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Credenciais inválidas")),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/image.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.8),
              borderRadius: BorderRadius.circular(16),
            ),
            width: 320,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Entrar',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Customtextfield(
                  controller: _usernameController,
                  icon: Icons.person,
                  label: 'Username',
                ),
                const SizedBox(height: 12),
                Customtextfield(
                  controller: _passwordController,
                  icon: Icons.lock,
                  label: 'Password',
                  isSecret: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                      );
                    },
                    child: const Text(
                      'Esqueceu a senha?',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _login,
                    child: const Text(
                      'Entrar',
                      style: TextStyle(color: Colors.purple),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserManagementScreen(),
                        )
                      );
                    },

                    child: const Text(
                      'Gerenciar Usuários',
                      style: TextStyle(color: Colors.purple),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
