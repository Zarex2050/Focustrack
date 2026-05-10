import 'package:flutter/material.dart';
import '../services/usage_monitor_service.dart';
import '../services/background_service.dart';
import '../theme/app_theme.dart';
import '../screens/permission_screen.dart';
import '../models/activity_model.dart';

class MonitoringStatusCard extends StatefulWidget {
  const MonitoringStatusCard({super.key});

  @override
  State<MonitoringStatusCard> createState() => _MonitoringStatusCardState();
}

class _MonitoringStatusCardState extends State<MonitoringStatusCard>
    with WidgetsBindingObserver {
  bool _tienePermiso = false;
  bool _verificando = true;
  Map<String, int> _resumenHoy = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _verificarEstado();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _verificarEstado();
    }
  }

  Future<void> _verificarEstado() async {
    setState(() => _verificando = true);
    final permiso = await UsageMonitorService.tienePermiso();
    if (permiso) {
      final resumen = await UsageMonitorService.resumenDelDia();
      if (mounted) {
        setState(() {
          _tienePermiso = true;
          _verificando = false;
          _resumenHoy = {
            'productivo': (resumen[TipoActividad.productiva] ?? 0) +
                (resumen[TipoActividad.academica] ?? 0),
            'distraccion': resumen[TipoActividad.distraccion] ?? 0,
          };
        });
      }
    } else {
      if (mounted) setState(() { _tienePermiso = false; _verificando = false; });
    }
  }

  void _abrirPantallaPermiso() {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => PermissionScreen(onPermisoOtorgado: () {
        Navigator.pop(context);
        _verificarEstado();
      }),
    ));
  }

  String _fmt(int minutos) {
    if (minutos == 0) return '0min';
    final h = minutos ~/ 60;
    final m = minutos % 60;
    return h > 0 ? '${h}h ${m}min' : '${m}min';
  }

  @override
  Widget build(BuildContext context) {
    if (_verificando) {
      return Container(
        height: 60,
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: const Center(child: SizedBox(height: 18, width: 18,
            child: CircularProgressIndicator(color: AppTheme.accentPurple, strokeWidth: 2))),
      );
    }

    if (!_tienePermiso) {
      return GestureDetector(
        onTap: _abrirPantallaPermiso,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.accentPurple.withOpacity(0.4), width: 0.5),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(child: Text('📡', style: TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Activar monitoreo automatico',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                  Text('Detecta tu uso de apps sin abrir FocusTrack',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                ],
              )),
              const Icon(Icons.chevron_right, color: AppTheme.accentPurpleLight, size: 18),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.colorSuccess.withOpacity(0.3), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 8, height: 8,
                decoration: const BoxDecoration(color: AppTheme.colorSuccess, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            const Text('Monitoreo activo', style: TextStyle(fontSize: 12,
                fontWeight: FontWeight.w500, color: AppTheme.colorSuccess)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Productivo', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              Text(_fmt(_resumenHoy['productivo'] ?? 0),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.colorSuccess)),
            ]),
            const SizedBox(width: 20),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Distraccion', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              Text(_fmt(_resumenHoy['distraccion'] ?? 0),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.colorDanger)),
            ]),
            const Spacer(),
            GestureDetector(
              onTap: () async {
                await BackgroundService.ejecutarAhora();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sincronizacion iniciada')));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Sincronizar',
                    style: TextStyle(fontSize: 11, color: AppTheme.accentPurpleLight)),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}