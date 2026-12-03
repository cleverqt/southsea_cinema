import 'package:flutter/material.dart';
import 'package:southsea_cinema/repositories/theme_preferences.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class SettingsView extends StatefulWidget {
  final ValueChanged<ThemeMode>? onThemeChanged;

  const SettingsView({
    super.key,
    this.onThemeChanged,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final formKey = GlobalKey<FormState>();
  final ThemePreferences themePreferences = ThemePreferences();

  String address = '';
  String email = '';
  String patronNumber = '';
  bool emailUpdates = false;

  bool darkMode = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final ThemeMode savedTheme = await themePreferences.loadTheme();

      if (!mounted) {
        return;
      }

      setState(() {
        darkMode = savedTheme != ThemeMode.light;
      });
    } catch (error) {
      debugPrint('Could not load theme: $error');
    }
  }

  Future<void> _changeTheme(bool value) async {
    final ThemeMode selectedTheme = value ? ThemeMode.dark : ThemeMode.light;

    try {
      await themePreferences.saveTheme(selectedTheme);

      if (!mounted) {
        return;
      }

      setState(() {
        darkMode = value;
      });

      widget.onThemeChanged?.call(selectedTheme);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save theme: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Southsea Cinema')),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Settings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: darkMode,
                onChanged: _changeTheme,
              ),
              const SizedBox(height: 20),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Address',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                onSaved: (value) => address = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || !value.contains('@')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
                onSaved: (value) => email = value ?? '',
              ),
              const SizedBox(height: 16),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Patron Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onSaved: (value) => patronNumber = value ?? '',
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Email Updates'),
                value: emailUpdates,
                onChanged: (value) {
                  setState(() {
                    emailUpdates = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'SAVE SETTINGS',
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    formKey.currentState!.save();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings saved'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
