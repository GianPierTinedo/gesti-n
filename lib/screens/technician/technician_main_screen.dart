import 'package:flutter/material.dart';
import 'package:gestion/models/user.dart';
import 'package:gestion/screens/technician/technician_dashboard_screen.dart';
import 'package:gestion/screens/technician/technician_history_screen.dart';
import 'package:gestion/screens/technician/technician_inventory_screen.dart';
import 'package:gestion/screens/technician/technician_profile_screen.dart';

class TechnicianMainScreen extends StatefulWidget {
  final User user;
  const TechnicianMainScreen({super.key, required this.user});

  @override
  State<TechnicianMainScreen> createState() => _TechnicianMainScreenState();
}

class _TechnicianMainScreenState extends State<TechnicianMainScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _widgetOptions;

  @override
  void initState() {
    super.initState();
    _widgetOptions = <Widget>[
      TechnicianDashboardScreen(user: widget.user),
      TechnicianInventoryScreen(userId: widget.user.id),
      const TechnicianHistoryScreen(),
      TechnicianProfileScreen(user: widget.user),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.apps),
            label: 'Panel',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Inventario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        onTap: _onItemTapped,
      ),
    );
  }
}
