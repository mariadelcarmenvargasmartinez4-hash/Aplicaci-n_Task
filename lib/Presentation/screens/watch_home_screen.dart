import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../../infrastructure/datasource/mysql_helper.dart';
import '../providers/smartwatch_providers.dart';
import '../views/alerts_view.dart';
import '../views/rewards_view.dart';
import '../views/iot_home_view.dart';
import '../views/settings_view.dart';

class WatchHomeScreen extends ConsumerStatefulWidget {
  const WatchHomeScreen({super.key});

  @override
  ConsumerState<WatchHomeScreen> createState() => _WatchHomeScreenState();
}

class _WatchHomeScreenState extends ConsumerState<WatchHomeScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  bool _isLinked = false;
  bool _isLoading = true;
  String _pairingPin = '';
  String _deviceId = '';
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentPage);
    _checkSessionAndDevice();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _checkSessionAndDevice() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Obtener o generar device_id único para este reloj
    String? devId = prefs.getString('device_id');
    if (devId == null) {
      devId = 'watch_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString('device_id', devId);
    }
    _deviceId = devId;

    // Verificar si ya tiene sesión vinculada
    final String? savedUser = prefs.getString('linked_username');
    if (savedUser != null) {
      setState(() {
        _isLinked = true;
        _isLoading = false;
      });
      _refreshProviders();
    } else {
      setState(() {
        _isLinked = false;
        _isLoading = false;
      });
      _generatePin();
    }
  }

  Future<void> _generatePin() async {
    try {
      final response = await MySqlHelper.post('generate_pairing_code', {
        'device_id': _deviceId,
      });
      if (response != null && response['success'] == true) {
        setState(() {
          _pairingPin = response['pin'] as String;
          _pinGeneratedAt = DateTime.now();
        });
        _startPolling();
      }
    } catch (e) {
      debugPrint('Error al generar PIN: $e');
      // Reintentar en 5 segundos si falla la conexión
      Future.delayed(const Duration(seconds: 5), _generatePin);
    }
  }

  // Timestamp en que se generó el PIN actual, para saber cuándo renovarlo
  DateTime? _pinGeneratedAt;

  void _startPolling() {
    _pollTimer?.cancel();
    // Polling cada 5 segundos para detectar vinculación casi al instante
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      // Auto-renovar el PIN si lleva más de 4 minutos (expira a los 5 min)
      if (_pinGeneratedAt != null &&
          DateTime.now().difference(_pinGeneratedAt!).inSeconds >= 240) {
        debugPrint('PIN cerca de expirar, renovando...');
        _pollTimer?.cancel();
        await _generatePin();
        return;
      }

      try {
        final response = await MySqlHelper.post('check_pairing_status', {
          'device_id': _deviceId,
        });
        if (response != null && response['success'] == true && response['linked'] == true) {
          _pollTimer?.cancel();
          final userData = response['user'];
          
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('linked_name', userData['name'] as String? ?? '');
          await prefs.setString('linked_username', userData['username'] as String? ?? '');
          await prefs.setString('linked_role', userData['role'] as String? ?? '');

          setState(() {
            _isLinked = true;
          });

          _refreshProviders();
        }
      } catch (e) {
        debugPrint('Error consultando estado de vinculación: $e');
      }
    });
  }

  Future<void> _unlinkDevice() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('linked_username');
    await prefs.remove('linked_name');
    await prefs.remove('linked_role');
    _pollTimer?.cancel();
    setState(() {
      _isLinked = false;
      _pairingPin = '';
    });
    _generatePin();
  }

  void _refreshProviders() {
    // Forzar la recarga de datos en Riverpod
    ref.invalidate(alertsProvider);
    ref.invalidate(iotDevicesProvider);
    ref.invalidate(progressProvider);
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  void _navigateToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_isLoading) {
      content = const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF9C27B0),
        ),
      );
    } else if (!_isLinked) {
      content = _buildPairingScreen();
    } else {
      content = Column(
        children: [
          const SizedBox(height: 18), // Empujar abajo de la zona curva estrecha
          // Encabezado con píldoras de navegación
          _buildNavigationBar(),
          
          // Contenido de Pantallas (Swipeable PageView)
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: [
                const AlertsView(),
                const RewardsView(),
                const IoTHomeView(),
                SettingsView(onUnlink: _unlinkDevice),
              ],
            ),
          ),

          // Hora digital en el pie de página
          const Padding(
            padding: EdgeInsets.only(bottom: 12.0),
            child: DynamicClock(),
          ),
        ],
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Container(
          color: Colors.black,
          child: content,
        ),
      ),
    );
  }

  Widget _buildPairingScreen() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const Icon(
            Icons.watch_rounded,
            color: Color(0xFF9C27B0),
            size: 32,
          ),
          const SizedBox(height: 4),
          const Text(
            'Vincular Reloj',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Ingresa este PIN en tu app móvil:',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2738),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF9C27B0).withAlpha(100), width: 1.2),
            ),
            child: Text(
              _pairingPin.isEmpty ? '...' : _pairingPin,
              style: const TextStyle(
                color: Color(0xFFFFB300),
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Esperando vinculación...',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 8,
              fontStyle: FontStyle.italic,
            ),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 6.0),
            child: DynamicClock(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10.0),
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
      decoration: BoxDecoration(
        color: const Color(0xFF131622),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTabItem(0, '🔔', 'Alertas'),
            const SizedBox(width: 3),
            _buildTabItem(1, '🏆', 'Premios'),
            const SizedBox(width: 3),
            _buildTabItem(2, '💡', 'Hogar'),
            const SizedBox(width: 3),
            _buildTabItem(3, '⚙️', 'Ajustes'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabItem(int index, String emoji, String label) {
    final bool isActive = _currentPage == index;

    return GestureDetector(
      onTap: () => _navigateToPage(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 4.0),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF9C27B0) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 10),
            ),
            const SizedBox(width: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey.shade400,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DynamicClock extends StatefulWidget {
  const DynamicClock({super.key});

  @override
  State<DynamicClock> createState() => _DynamicClockState();
}

class _DynamicClockState extends State<DynamicClock> {
  late Timer _timer;
  String _timeString = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateTime() {
    final DateTime now = DateTime.now();
    final String formattedTime = DateFormat('h:mm a').format(now);
    if (mounted && formattedTime != _timeString) {
      setState(() {
        _timeString = formattedTime;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _timeString,
      style: const TextStyle(
        color: Colors.grey,
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }
}
