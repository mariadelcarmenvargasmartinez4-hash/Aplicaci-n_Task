import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../views/alerts_view.dart';
import '../views/rewards_view.dart';
import '../views/iot_home_view.dart';

class WatchHomeScreen extends StatefulWidget {
  const WatchHomeScreen({super.key});

  @override
  State<WatchHomeScreen> createState() => _WatchHomeScreenState();
}

class _WatchHomeScreenState extends State<WatchHomeScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Iniciar en la pantalla central (Premios/Progreso) o Alertas (página 0)
    // El orden de las capturas es: 0: Alertas, 1: Premios, 2: Hogar.
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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
    // Usar LayoutBuilder para determinar si estamos en una pantalla cuadrada o redonda,
    // y ajustar el padding adecuadamente.
    return Scaffold(
      body: SafeArea(
        child: Container(
          color: Colors.black, // Fondo oscuro profundo para smartwatches
          child: Column(
            children: [
              const SizedBox(height: 18), // Aumentado para empujar hacia abajo de la zona curva estrecha
              // Encabezado con píldoras de navegación
              _buildNavigationBar(),
              
              // Contenido de Pantallas (Swipeable PageView)
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  children: const [
                    AlertsView(),
                    RewardsView(),
                    IoTHomeView(),
                  ],
                ),
              ),

              // Hora digital en el pie de página
              const Padding(
                padding: EdgeInsets.only(bottom: 12.0), // Aumentado para evitar el borde inferior extremo
                child: DynamicClock(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10.0), // Reducido para dar más ancho disponible
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
      decoration: BoxDecoration(
        color: const Color(0xFF131622), // Fondo de la barra de pestañas (oscuro)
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
        padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 4.0), // Más compacto
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF9C27B0) : Colors.transparent, // Píldora activa morada
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 10), // Más compacto
            ),
            const SizedBox(width: 2),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey.shade400,
                fontSize: 8, // Más compacto
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget de reloj dinámico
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
