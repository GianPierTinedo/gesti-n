import 'package:flutter/material.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/screens/company_profile_screen.dart';
import 'package:gestion/services/auth_service.dart';

class ManagerProfileScreen extends StatelessWidget {
  final User user;
  const ManagerProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Text(user.nombre.substring(0, 2).toUpperCase(), style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.nombre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(user.correo, style: const TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle(title: 'General'),
          _OptionCard(
            icon: Icons.business_outlined,
            title: 'Perfil de la Empresa',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const CompanyProfileScreen()),
              );
            },
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              color: Colors.red[50],
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                onTap: () {
                  AuthService().signOut();
                },
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Center(child: Text('Versión 1.0.0', style: TextStyle(color: Colors.grey))),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(onPressed: (){}, child: const Text('Términos de Servicio')),
              const Text('·'),
              TextButton(onPressed: (){}, child: const Text('Política de Privacidad')),
            ],
          )
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }
}

class _OptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _OptionCard({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        child: ListTile(
          leading: Icon(icon, color: Theme.of(context).primaryColor),
          title: Text(title),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: onTap,
        ),
      ),
    );
  }
}
