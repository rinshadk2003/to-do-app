import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todoapp/auth/register_screen.dart';

import '../view/home_screen.dart';
import '../viewmodels/authprovider.dart';
import '../viewmodels/todo_provider.dart';
import '../widgets/costumButton.dart';
import '../widgets/costumTextfeild.dart';

class LoginScreen extends StatelessWidget {
  LoginScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    CoTextField(
                      hintText: 'Email',
                      controller: authProvider.emailController,
                    ),
                    const SizedBox(height: 20),
                    CoTextField(
                      hintText: 'Password',
                      controller: authProvider.passwordController,
                      obscureText: true,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: const [Text("Forgot password?")],
                    ),
                    const SizedBox(height: 20),
                    MyButton(
                      onTap: authProvider.isLoading
                          ? null
                          : () async {
                              if (!_formKey.currentState!.validate()) return;
                              try {
                                final userCredential = await context
                                    .read<AuthProvider>()
                                    .signInWithEmail();
                                if (userCredential != null) {
                                  if (context.mounted) {
                                    await context
                                        .read<TodoProvider>()
                                        .fetchTodos();
                                    if (context.mounted) {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const Homescreen(),
                                        ),
                                      );
                                    }
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Login successful')),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(
                                  context,
                                ).showSnackBar(
                                    SnackBar(content: Text(e.toString())));
                              }
                            },
                      child: authProvider.isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Login",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Don’t have an account?',
                          style: TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(width: 5),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => RegisterScreen()),
                            );
                          },
                          child: const Text(
                            'Register',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
