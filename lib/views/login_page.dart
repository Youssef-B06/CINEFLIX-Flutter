import 'package:flutter/material.dart';
import '../models/user.dart';

class LoginPage extends StatefulWidget {
  final Function(User) onLogin;

  const LoginPage({
    super.key,
    required this.onLogin,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordHidden = true;

  String? validateEmail(String? value) {

    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre email';
    }

    if (!RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(value.trim())) {
      return 'Adresse email invalide';
    }

    return null;
  }

  String? validatePassword(String? value) {

    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir votre mot de passe';
    }

    if (value.trim().length < 6) {
      return 'Minimum 6 caractères';
    }

    return null;
  }

  void login() {

    if (!formKey.currentState!.validate()) return;

    final email = emailController.text.trim();

    final user = User(
      id: DateTime.now()
          .microsecondsSinceEpoch.toString(),
      name: email.split('@').first,
      email: email,
      createdAt: DateTime.now(),
    );

    widget.onLogin(user);

    Navigator.pop(context);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'CINEFLIX',
          style: TextStyle(
            color: Color(0xFFE50914),
            fontSize: 25,
            fontWeight: FontWeight.w900,
            letterSpacing: 3,
          ),
        ),
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: SizedBox(
            width: 400,

            child: Form(
              key: formKey,

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  // LOGO
                  Container(
                    width: 130,
                    height: 130,

                    decoration: BoxDecoration(
                      color: const Color(0xFF172033),
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: const Color(0xFFE50914),
                        width: 2,
                      ),

                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33E50914),
                          blurRadius: 25,
                        ),
                      ],
                    ),

                    child: const Icon(
                      Icons.person,
                      color: Color(0xFFE50914),
                      size: 85,
                    ),
                  ),

                  const SizedBox(height: 35),

                  const Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Connectez-vous à votre compte',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white54,
                    ),
                  ),

                  const SizedBox(height: 35),

                  // EMAIL
                  TextFormField(
                    controller: emailController,
                    validator: validateEmail,
                    keyboardType: TextInputType.emailAddress,

                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'exemple@gmail.com',

                      prefixIcon: const Icon(
                        Icons.email_outlined,
                      ),

                      suffixIcon: IconButton(
                        icon: const Icon(Icons.close),

                        onPressed: () {
                          emailController.clear();
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // PASSWORD
                  TextFormField(
                    controller: passwordController,
                    validator: validatePassword,
                    obscureText: isPasswordHidden,

                    onFieldSubmitted: (_) => login(),

                    decoration: InputDecoration(
                      labelText: 'Password',
                      hintText: 'Votre mot de passe',

                      prefixIcon: const Icon(
                        Icons.lock_outline,
                      ),

                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          IconButton(
                            icon: Icon(
                              isPasswordHidden
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),

                            onPressed: () {
                              setState(() {
                                isPasswordHidden =
                                !isPasswordHidden;
                              });
                            },
                          ),

                          IconButton(
                            icon: const Icon(Icons.close),

                            onPressed: () {
                              passwordController.clear();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 35),

                  SizedBox(
                    width: double.infinity,
                    height: 55,

                    child: ElevatedButton(
                      onPressed: login,

                      child: const Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'CINEFLIX — Votre univers cinéma',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}