import 'package:flutter/material.dart';
import 'package:wearagain/services/auth_service.dart';
import 'package:wearagain/main.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  String email = '', password = '', name = '', city = '';
  bool isLogin = true, isLoading = false;

  @override Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("WearAgain", style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFFFF69B4))),
              const SizedBox(height: 50),
              if (!isLogin) ...[
                TextFormField(decoration: const InputDecoration(labelText: "Nom"), onChanged: (v) => name = v),
                TextFormField(decoration: const InputDecoration(labelText: "Ville"), onChanged: (v) => city = v),
              ],
              TextFormField(decoration: const InputDecoration(labelText: "Email"), onChanged: (v) => email = v),
              TextFormField(decoration: const InputDecoration(labelText: "Mot de passe"), obscureText: true, onChanged: (v) => password = v),
              const SizedBox(height: 20),
              isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF69B4)),
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          setState(() => isLoading = true);
                          try {
                            isLogin
                                ? await AuthService.signIn(email, password)
                                : await AuthService.signUp(email, password, name, city);
                            if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                          }
                          setState(() => isLoading = false);
                        }
                      },
                      child: Text(isLogin ? "Se connecter" : "S'inscrire", style: const TextStyle(color: Colors.white)),
                    ),
              TextButton(onPressed: () => setState(() => isLogin = !isLogin), child: Text(isLogin ? "Pas de compte ? S'inscrire" : "Déjà un compte ? Se connecter")),
            ],
          ),
        ),
      ),
    );
  }
}
