import 'package:flutter/material.dart';
import 'package:gestion/models/company.dart';
import 'package:gestion/services/database_service.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dbService = DatabaseService();
  final _thresholdController = TextEditingController();
  bool _isLoading = false;

  void _updateCompanySettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final newThreshold = int.tryParse(_thresholdController.text) ?? 10;
      await _dbService.updateCompany({'defaultLowStockThreshold': newThreshold});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración guardada con éxito'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil de la Empresa'),
      ),
      body: StreamBuilder<Company>(
        stream: _dbService.getCompanyStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final companySettings = snapshot.data!;
          _thresholdController.text = companySettings.defaultLowStockThreshold.toString();

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                Center(
                  child: Image.asset('assets/images/logo1.png', width: 250),
                ),
                const SizedBox(height: 24),
                _buildInfoCard(),
                const SizedBox(height: 16),
                const Text('Configuraciones Generales', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _thresholdController,
                  decoration: const InputDecoration(
                    labelText: 'Umbral de Stock Bajo por Defecto',
                    hintText: 'Ej: 10',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Campo requerido';
                    if (int.tryParse(value) == null || int.parse(value) <= 0) return 'Debe ser un número mayor a 0';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: _isLoading ? const SizedBox(width:20, height:20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save),
                  label: const Text('Guardar Configuración'),
                  onPressed: _isLoading ? null : _updateCompanySettings,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCard() {
    return const Card(
      child: Column(
        children: [
          _InfoTile(icon: Icons.business, title: 'Nombre de la Empresa', subtitle: 'GPEM SAC'),
          _InfoTile(icon: Icons.location_on_outlined, title: 'Dirección', subtitle: 'Av. Los Incas S/N - Comas | Lima, Perú'),
          _InfoTile(icon: Icons.contact_mail_outlined, title: 'Información de Contacto', subtitle: 'hola@gpemsac.com'),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _InfoTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
    );
  }
}
