// Pantalla de actividades
// Permite registrar nuevas actividades y ver el historial del dia

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity_model.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({super.key});

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final _nombreController = TextEditingController();
  final _minutosController = TextEditingController();
  TipoActividad _tipoSeleccionado = TipoActividad.productiva;
  bool _guardando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _minutosController.dispose();
    super.dispose();
  }

  Future<void> _registrarActividad() async {
    final nombre = _nombreController.text.trim();
    final minutos = int.tryParse(_minutosController.text.trim());

    if (nombre.isEmpty || minutos == null || minutos <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Completa todos los campos correctamente'),
        ),
      );
      return;
    }

    setState(() => _guardando = true);

    await context.read<AppProvider>().registrarActividad(
          nombre: nombre,
          tipo: _tipoSeleccionado,
          minutos: minutos,
        );

    if (!mounted) return;

    _nombreController.clear();
    _minutosController.clear();

    if (mounted) {
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tipoSeleccionado == TipoActividad.distraccion
                ? 'Actividad registrada. Sigue consciente de tu tiempo.'
                : 'Actividad registrada. XP ganado.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final actividades = provider.actividadesHoy;
    final usuario = provider.usuario;

    // Calcula totales del dia
    final minProd = actividades
        .where((a) => a.tipo != TipoActividad.distraccion)
        .fold(0, (sum, a) => sum + a.minutos);
    final minDist = actividades
        .where((a) => a.tipo == TipoActividad.distraccion)
        .fold(0, (sum, a) => sum + a.minutos);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Registrar actividad'),
        backgroundColor: AppTheme.bgSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(
            height: 0.5,
            color: AppTheme.borderColor,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Formulario para registrar nueva actividad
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
                  'Nueva actividad',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                // Campo del nombre de la actividad
                TextField(
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    hintText: 'Nombre de la actividad...',
                  ),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Selector del tipo de actividad
                    Expanded(
                      child: DropdownButtonFormField<TipoActividad>(
                        initialValue: _tipoSeleccionado,
                        dropdownColor: AppTheme.bgCard,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppTheme.bgSurface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.borderColor, width: 0.5),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.borderColor, width: 0.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                        ),
                        items: TipoActividad.values.map((tipo) {
                          final labels = {
                            TipoActividad.productiva: 'Productiva',
                            TipoActividad.academica: 'Academica',
                            TipoActividad.distraccion: 'Distraccion',
                          };
                          return DropdownMenuItem(
                            value: tipo,
                            child: Text(labels[tipo]!),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _tipoSeleccionado = val);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Campo de minutos
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _minutosController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          hintText: 'Min',
                        ),
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Boton de registro
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _guardando ? null : _registrarActividad,
                    child: _guardando
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Registrar actividad'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Resumen del dia
          if (usuario != null) ...[
            Row(
              children: [
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Tiempo productivo',
                    valor: _formatearTiempo(minProd),
                    colorValor: AppTheme.colorSuccess,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Tiempo distraccion',
                    valor: _formatearTiempo(minDist),
                    colorValor: AppTheme.colorDanger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Historial de actividades del dia
          const Text(
            'REGISTRO DE HOY',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          if (actividades.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: const Center(
                child: Text(
                  'Aun no registraste actividades hoy.\nEmpieza registrando lo que estas haciendo.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                children: actividades
                    .map((a) => ActivityCardWidget(actividad: a))
                    .toList(),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Convierte minutos a formato legible
  String _formatearTiempo(int minutos) {
    if (minutos == 0) return '0min';
    final h = minutos ~/ 60;
    final m = minutos % 60;
    if (h > 0) return '${h}h ${m}min';
    return '${m}min';
  }
}
