// Pantalla de perfil
// Muestra los datos del usuario, configuracion y opcion de cerrar sesion

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final usuario = provider.usuario;

    if (usuario == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.accentPurple),
      );
    }

    final infoAvatar = GamificationService.infoAvatar(usuario.etapaAvatar);
    final xpTotal =
        (usuario.nivel - 1) * usuario.xpParaSiguienteNivel + usuario.xp;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: AppTheme.bgSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: AppTheme.borderColor),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Tarjeta de perfil del usuario
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: AppTheme.borderColor, width: 0.5),
            ),
            child: Column(
              children: [
                Text(
                  infoAvatar['emoji']!,
                  style: const TextStyle(fontSize: 60),
                ),
                const SizedBox(height: 10),
                Text(
                  usuario.nombre,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  usuario.email,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                // Insignia de rango
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.accentPurple.withOpacity(0.3),
                      width: 0.5,
                    ),
                  ),
                  child: Text(
                    'Nivel ${usuario.nivel} — ${usuario.rango}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.accentPurpleLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Estadisticas generales del usuario
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: AppTheme.borderColor, width: 0.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RESUMEN GENERAL',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.08,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 14),
                _filaStat(
                  icono: '⭐',
                  etiqueta: 'XP total acumulado',
                  valor: '$xpTotal XP',
                ),
                _separador(),
                _filaStat(
                  icono: '🔥',
                  etiqueta: 'Racha actual',
                  valor: '${usuario.racha} dias',
                ),
                _separador(),
                _filaStat(
                  icono: '🏆',
                  etiqueta: 'Logros desbloqueados',
                  valor: '${usuario.logrosDesbloqueados.length}',
                ),
                _separador(),
                _filaStat(
                  icono: '🎯',
                  etiqueta: 'Productividad hoy',
                  valor:
                      '${(usuario.porcentajeProductividad * 100).round()}%',
                ),
                _separador(),
                _filaStat(
                  icono: '⏱',
                  etiqueta: 'Tiempo productivo hoy',
                  valor: _formatearTiempo(usuario.minutosProductivosHoy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Seccion de opciones de la cuenta
          Container(
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: AppTheme.borderColor, width: 0.5),
            ),
            child: Column(
              children: [
                _opcionMenu(
                  icono: Icons.notifications_outlined,
                  texto: 'Notificaciones',
                  onTap: () => _mostrarProximamente(context),
                ),
                _separadorMenu(),
                _opcionMenu(
                  icono: Icons.lock_outline,
                  texto: 'Privacidad y datos',
                  onTap: () => _mostrarProximamente(context),
                ),
                _separadorMenu(),
                _opcionMenu(
                  icono: Icons.star_outline,
                  texto: 'Actualizar a Premium',
                  onTap: () => _mostrarProximamente(context),
                  colorIcono: AppTheme.colorWarning,
                ),
                _separadorMenu(),
                _opcionMenu(
                  icono: Icons.info_outline,
                  texto: 'Acerca de FocusTrack',
                  onTap: () => _mostrarInfoApp(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Boton de cerrar sesion
          OutlinedButton.icon(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Cerrar sesion'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.colorDanger,
              side: const BorderSide(
                  color: AppTheme.colorDanger, width: 0.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Fila de estadistica con icono y valor
  Widget _filaStat({
    required String icono,
    required String etiqueta,
    required String valor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(icono, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _separador() => Container(
        height: 0.5,
        color: AppTheme.borderColor,
      );

  // Fila de opcion del menu de configuracion
  Widget _opcionMenu({
    required IconData icono,
    required String texto,
    required VoidCallback onTap,
    Color? colorIcono,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icono,
              size: 20,
              color: colorIcono ?? AppTheme.textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppTheme.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _separadorMenu() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(height: 0.5, color: AppTheme.borderColor),
      );

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text(
          'Cerrar sesion',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Tu progreso esta guardado en la nube. Puedes volver a entrar cuando quieras.',
          style: TextStyle(color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: AppTheme.textMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Cerrar sesion',
              style: TextStyle(color: AppTheme.colorDanger),
            ),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      await AuthService().cerrarSesion();
      context.read<AppProvider>().limpiarEstado();
    }
  }

  void _mostrarProximamente(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Disponible en la version Premium de FocusTrack'),
      ),
    );
  }

  void _mostrarInfoApp(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Row(
          children: [
            Text('🌱 ', style: TextStyle(fontSize: 22)),
            Text(
              'FocusTrack',
              style: TextStyle(color: AppTheme.textPrimary),
            ),
          ],
        ),
        content: const Text(
          'Version 1.0.0\n\n'
          'Aplicacion de productividad academica gamificada para estudiantes universitarios.\n\n'
          'Desarrollado con Flutter y Firebase.\n\n'
          'Equipo 2 — ITSON\nInnovacion Tecnologica 2026',
          style: TextStyle(
            color: AppTheme.textMuted,
            height: 1.6,
            fontSize: 13,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cerrar',
              style: TextStyle(color: AppTheme.accentPurpleLight),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearTiempo(int minutos) {
    if (minutos == 0) return '0 min';
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h > 0) return '${h}h ${m}min';
    return '${m}min';
  }
}
