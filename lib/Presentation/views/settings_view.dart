import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsView extends StatefulWidget {
  final VoidCallback onUnlink;
  const SettingsView({super.key, required this.onUnlink});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  String _name = 'Cargando...';
  String _username = '';
  String _role = '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('linked_name') ?? 'Carlos';
      _username = prefs.getString('linked_username') ?? 'carlos@hometask.com';
      _role = prefs.getString('linked_role') ?? 'hijo';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 8),
            const Icon(
              Icons.account_circle, 
              color: Color(0xFF9C27B0), 
              size: 26
            ),
            const SizedBox(height: 2),
            Text(
              _name,
              style: const TextStyle(
                color: Colors.white, 
                fontSize: 12, 
                fontWeight: FontWeight.bold
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              _username,
              style: const TextStyle(
                color: Colors.grey, 
                fontSize: 9
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Rol: ${_role.toUpperCase()}',
              style: const TextStyle(
                color: Colors.grey, 
                fontSize: 8, 
                fontStyle: FontStyle.italic
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 26,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F), // Rojo para denotar acción destructiva
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13)
                  ),
                  elevation: 0,
                ),
                onPressed: widget.onUnlink,
                child: const Text(
                  'Cerrar Sesión', 
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
