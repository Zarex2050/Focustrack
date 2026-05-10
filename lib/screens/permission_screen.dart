// Pantalla de configuracion del permiso de monitoreo
// Guia al usuario para conceder acceso al historial de uso de apps
// Este permiso no se puede otorgar programaticamente, el usuario debe
// activarlo manualmente en Configuracion del sistema de Android

import 'package:flutter/material.dart';
import '../services/usage_monitor_service.dart';
import '../services/background_service.dart';
import '../theme/app_theme.dart';

class PermissionScreen extends StatefulWidget {
  final VoidCallback onPermisoOtorgado;

  const PermissionScreen({super.key, required this.onPermisoOtorgado});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen>
    with WidgetsBindingObserver {
  bool _verificando = false;

  @override
  void initState() {
    super.initState();
    // Escucha cuando la app regresa al primer plano despues de que el
    // usuario fue a Configuracion a otorgar el permiso
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Se ejecuta cada vez que la app vuelve al primer plano
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _verificarPermiso();
    }
  }

  Future<void> _verificarPermiso() async {
    setState(() => _verificando = true);
    final tienePermiso = await UsageMonitorService.tienePermiso();
    if (tienePermiso && mounted) {
      // Si ya tiene el permiso, activa el monitoreo en segundo plano
      await BackgroundService.registrarTareaPeriodica();
      widget.onPermisoOtorgado();
    }
    if (mounted) setState(() => _verificando = false);
  }

  Future<void> _abrirConfiguracion() async {
    // Abre la pantalla de acceso a datos de uso en Configuracion de Android
    await UsageMonitorService.solicitarPermiso();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Monitoreo automatico'),
        backgroundColor: AppTheme.bgSurface,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            // Icono principal
            const Center(
              child: Text('📱', style: TextStyle(fontSize: 64)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Monitoreo automatico de apps',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'FocusTrack puede detectar automaticamente que apps usas '
                  'y registrar tu tiempo productivo sin que tengas que '
                  'hacerlo manualmente.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textMuted,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Que apps se monitorean
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUE SE DETECTA AUTOMATICAMENTE',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.08,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _itemDeteccion(
                    '📖', 'Apps productivas',
                    'Google Docs, Notion, Todoist',
                    AppTheme.colorSuccess,
                  ),
                  const SizedBox(height: 10),
                  _itemDeteccion(
                    '🎓', 'Apps academicas',
                    'Duolingo, Khan Academy, Coursera',
                    AppTheme.colorWarning,
                  ),
                  const SizedBox(height: 10),
                  _itemDeteccion(
                    '📱', 'Distracciones',
                    'Instagram, TikTok, YouTube, juegos',
                    AppTheme.colorDanger,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Nota de privacidad
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.accentPurple.withOpacity(0.3),
                  width: 0.5,
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('🔒', style: TextStyle(fontSize: 18)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tus datos de uso permanecen en tu dispositivo y '
                          'en tu cuenta de Firebase. Nunca se comparten con terceros.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.accentPurpleLight,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            // Instrucciones paso a paso
            const Text(
              'COMO ACTIVARLO',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 0.08,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            _paso('1', 'Toca el boton de abajo para abrir Configuracion'),
            _paso('2', 'Busca FocusTrack en la lista de apps'),
            _paso('3', 'Activa el interruptor de acceso'),
            _paso('4', 'Regresa a FocusTrack'),
            const SizedBox(height: 20),
            // Boton principal
            ElevatedButton(
              onPressed: _abrirConfiguracion,
              child: const Text('Abrir Configuracion de Android'),
            ),
            const SizedBox(height: 12),
            // Boton de verificacion manual
            TextButton(
              onPressed: _verificando ? null : _verificarPermiso,
              child: _verificando
                  ? const SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  color: AppTheme.accentPurpleLight,
                  strokeWidth: 2,
                ),
              )
                  : const Text(
                'Ya lo active, verificar',
                style: TextStyle(color: AppTheme.accentPurpleLight),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _itemDeteccion(
      String emoji,
      String titulo,
      String ejemplos,
      Color color,
      ) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 18)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                ejemplos,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _paso(String numero, String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                numero,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.accentPurpleLight,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}