import 'package:flutter/material.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/services/auth_service.dart';

class TechnicianProfileScreen extends StatelessWidget {
  final User user;
  const TechnicianProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  child: Icon(Icons.person, size: 50),
                ),
                const SizedBox(height: 16),
                Text(user.nombre, style: Theme.of(context).textTheme.headlineSmall),
                Text(user.correo, style: Theme.of(context).textTheme.bodyLarge),
                Text(user.tipoUsuario == UserRole.gerente ? 'Gerente' : 'Técnico', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Colors.grey)),
              ],
            ),
          ),
          const Divider(height: 40),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Configuración de la cuenta'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Ayuda y Soporte'),
            onTap: () {},
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red)),
            onTap: () {
              AuthService().signOut();
            },
          ),
        ],
      ),
    );
  }
}
