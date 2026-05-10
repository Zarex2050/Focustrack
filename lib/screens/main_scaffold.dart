// Pantalla principal con barra de navegacion inferior
// Coordina el acceso a las cuatro pantallas de la aplicacion

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/timer_provider.dart';
import 'home_screen.dart';
import 'activities_screen.dart';
import 'statistics_screen.dart';
import 'avatar_screen.dart';
import 'profile_screen.dart';
import 'timer_screen.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _indiceActual = 0;

  final List<Widget> _pantallas = const [
    HomeScreen(),
    ActivitiesScreen(),
    TimerScreen(),
    StatisticsScreen(),
    AvatarScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final timerActivo = context.watch<TimerProvider>().hayTemporizadorActivo;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: IndexedStack(
        index: _indiceActual,
        children: _pantallas,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppTheme.borderColor, width: 0.5),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _indiceActual,
          onTap: (indice) => setState(() => _indiceActual = indice),
          backgroundColor: AppTheme.bgSurface,
          selectedItemColor: AppTheme.accentPurpleLight,
          unselectedItemColor: AppTheme.textMuted,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          selectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.checklist_outlined),
              activeIcon: Icon(Icons.checklist),
              label: 'Actividades',
            ),
            // Pestaña del temporizador con indicador cuando hay sesion activa
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.timer_outlined),
                  if (timerActivo)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.colorSuccess,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              activeIcon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.timer),
                  if (timerActivo)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppTheme.colorSuccess,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Sesion',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_outlined),
              activeIcon: Icon(Icons.bar_chart),
              label: 'Estadisticas',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.emoji_nature_outlined),
              activeIcon: Icon(Icons.emoji_nature),
              label: 'Avatar',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}