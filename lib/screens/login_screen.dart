import 'package:flutter/material.dart';
import 'package:gestion/services/auth_service.dart';
import 'dart:async';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _isVisible = true);
    });
  }

  Future<void> _login() async {
    if (mounted) setState(() => _isLoading = true);

    final user = await _authService.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (user == null && mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Correo o contraseña incorrectos.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // FONDO
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 80),
                  // LOGO
                  AnimatedOpacity(
                    opacity: _isVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 800),
                    child: Image.asset('assets/images/logo1.png', height: 40),
                  ),
                  const SizedBox(height: 40),
                  // TÍTULO
                  _buildAnimatedText('Accede a tu inventario', 32, FontWeight.bold, const Color(0xFF3A3A3A), 0),
                  const SizedBox(height: 12),
                  // SUBTÍTULO
                  _buildAnimatedText('Gestiona tus activos de forma inteligente', 18, FontWeight.normal, Colors.black54, 1),
                  const SizedBox(height: 40),
                  // CAMPO DE USUARIO
                  _buildAnimatedTextField(_emailController, 'Usuario', Icons.person_outline, false, 2),
                  const SizedBox(height: 20),
                  // CAMPO DE CONTRASEÑA
                  _buildAnimatedTextField(_passwordController, 'Contraseña', Icons.lock_outline, true, 3),
                  const SizedBox(height: 40),
                  // BOTÓN DE INICIAR SESIÓN
                  AnimatedOpacity(
                    opacity: _isVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 800),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 800),
                      transform: Matrix4.translationValues(0, _isVisible ? 0 : 20, 0),
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: const Color(0xFF8A82A1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation(Colors.white))
                            : const Text('Iniciar sesión', style: TextStyle(fontSize: 18, color: Colors.white)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildAnimatedText(String text, double size, FontWeight weight, Color color, int delayIndex) {
    return AnimatedOpacity(
      opacity: _isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        transform: Matrix4.translationValues(0, _isVisible ? 0 : 20, 0),
        child: Text(text, textAlign: TextAlign.center, style: TextStyle(fontSize: size, fontWeight: weight, color: color)),
      ),
    );
  }


  Widget _buildAnimatedTextField(TextEditingController controller, String label, IconData icon, bool isPassword, int delayIndex) {
    return AnimatedOpacity(
      opacity: _isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 600),
        transform: Matrix4.translationValues(0, _isVisible ? 0 : 20, 0),
        child: TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: Colors.grey.shade600),
            filled: true,
            fillColor: Colors.white.withOpacity(0.8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 25),
          ),
        ),
      ),
    );
  }
}
