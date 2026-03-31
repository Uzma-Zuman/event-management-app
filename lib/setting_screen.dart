import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart'; // Make sure this imports your HomeScreen file

class SettingsScreen extends StatefulWidget {
  final Function(bool) onThemeChanged;
  final Function() onResetEvents;

  const SettingsScreen({
    super.key,
    required this.onThemeChanged,
    required this.onResetEvents,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isDarkTheme = false;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkTheme = prefs.getBool('isDarkTheme') ?? false;
    });
  }

  Future<void> _toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkTheme = value;
    });
    prefs.setBool('isDarkTheme', value);
    widget.onThemeChanged(value);
  }

  void _confirmResetEvents() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Reset All Events"),
        content: const Text("Are you sure you want to delete all events?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              widget.onResetEvents();
              Navigator.pop(context);
            },
            child: const Text("Confirm", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        centerTitle: true,
        backgroundColor: isDarkTheme ? Colors.black : const Color(0xFF6A11CB),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkTheme
              ? null
              : const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          color: isDarkTheme ? Colors.black : null,
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Dark Mode Card
            Card(
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 5,
              child: SwitchListTile(
                title: const Text("Dark Mode", style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Toggle dark/light theme"),
                value: isDarkTheme,
                onChanged: _toggleTheme,
                secondary: Icon(
                  isDarkTheme ? Icons.dark_mode : Icons.light_mode,
                  color: Theme.of(context).primaryColor,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Reset All Events Card
            Card(
              color: isDarkTheme ? Colors.grey[900] : Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 5,
              child: ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text(
                  "Reset All Events",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: const Text("Delete all events permanently"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: _confirmResetEvents,
              ),
            ),
            const SizedBox(height: 20),

            // Edit Events Card
            Card(
              color: isDarkTheme ? Colors.grey[900] : Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              elevation: 5,
              child: ListTile(
                leading: const Icon(Icons.edit, color: Colors.orange),
                title: const Text(
                  "Edit Events",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: const Text("Edit your events from home screen"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 18),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Edit events from Home Screen")),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
