// Pantalla del temporizador de sesion
// Muestra la cuenta regresiva, el tiempo de distraccion acumulado
// y los resultados al terminar o cancelar

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity_model.dart';
import '../models/timer_session_model.dart';
import '../providers/timer_provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final _nombreController = TextEditingController();
  TipoActividad _tipoSeleccionado = TipoActividad.productiva;
  int _duracionMinutos = 25; // Duracion Pomodoro por defecto
  bool _mostrando = false; // Si se esta mostrando resultados

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  void _iniciarTemporizador() {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe el nombre de la tarea')),
      );
      return;
    }

    final usuario = context.read<AppProvider>().usuario;
    if (usuario == null) return;

    context.read<TimerProvider>().iniciarSesion(
      uidUsuario: usuario.uid,
      nombre: nombre,
      tipo: _tipoSeleccionado,
      duracionMinutos: _duracionMinutos,
    );
  }

  Future<void> _cancelarTemporizador() async {
    final usuario = context.read<AppProvider>().usuario;
    if (usuario == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text('Cancelar sesion',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'Se registrara el tiempo productivo acumulado hasta ahora.',
          style: TextStyle(color: AppTheme.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Continuar',
                style: TextStyle(color: AppTheme.accentPurpleLight)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancelar sesion',
                style: TextStyle(color: AppTheme.colorDanger)),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      await context.read<TimerProvider>().cancelarSesion(usuario);
      await context.read<AppProvider>().inicializarUsuario(usuario.uid);
    }
  }

  // Formatea segundos como MM:SS
  String _formatearTiempo(int segundos) {
    final m = segundos ~/ 60;
    final s = segundos % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _nombreTipo(TipoActividad tipo) {
    switch (tipo) {
      case TipoActividad.productiva:
        return 'Productiva';
      case TipoActividad.academica:
        return 'Academica';
      case TipoActividad.distraccion:
        return 'Distraccion';
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();
    final sesion = timerProvider.sesionActiva;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Temporizador'),
        backgroundColor: AppTheme.bgSurface,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(0.5),
          child: Container(height: 0.5, color: AppTheme.borderColor),
        ),
      ),
      body: sesion == null
          ? _pantallaConfigurar()
          : sesion.haTerminado
          ? _pantallaResultados(sesion)
          : _pantallaTemporizador(sesion),
    );
  }

  // --- PANTALLA DE CONFIGURACION ---
  Widget _pantallaConfigurar() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 16),
        // Icono central
        const Center(
          child: Text('⏱', style: TextStyle(fontSize: 72)),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Nueva sesion de estudio',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Configura tu tarea y empieza. Si sales de la app\nel tiempo fuera se contara como distraccion.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.5),
          ),
        ),
        const SizedBox(height: 32),

        // Formulario
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderColor, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nombre de la tarea
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  hintText: 'Nombre de la tarea...',
                ),
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 13),
              ),
              const SizedBox(height: 12),

              // Tipo de actividad
              DropdownButtonFormField<TipoActividad>(
                initialValue: _tipoSeleccionado,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 13),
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
                items: [
                  TipoActividad.productiva,
                  TipoActividad.academica,
                ].map((tipo) {
                  return DropdownMenuItem(
                    value: tipo,
                    child: Text(_nombreTipo(tipo)),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _tipoSeleccionado = val);
                },
              ),
              const SizedBox(height: 16),

              // Selector de duracion
              const Text(
                'DURACION',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 0.08,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              // Botones de duracion rapida
              Wrap(
                spacing: 8,
                children: [15, 25, 30, 45, 60, 90, 120].map((mins) {
                  final seleccionado = _duracionMinutos == mins;
                  return GestureDetector(
                    onTap: () => setState(() => _duracionMinutos = mins),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: seleccionado
                            ? AppTheme.accentPurple
                            : AppTheme.bgSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: seleccionado
                              ? AppTheme.accentPurple
                              : AppTheme.borderColor,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        mins >= 60
                            ? '${mins ~/ 60}h${mins % 60 > 0 ? ' ${mins % 60}m' : ''}'
                            : '${mins}m',
                        style: TextStyle(
                          fontSize: 13,
                          color: seleccionado
                              ? Colors.white
                              : AppTheme.textMuted,
                          fontWeight: seleccionado
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              // Slider para duracion personalizada
              Row(
                children: [
                  const Text('5m',
                      style: TextStyle(
                          fontSize: 11, color: AppTheme.textMuted)),
                  Expanded(
                    child: Slider(
                      value: _duracionMinutos.toDouble(),
                      min: 5,
                      max: 240,
                      divisions: 47,
                      activeColor: AppTheme.accentPurple,
                      inactiveColor: AppTheme.borderColor,
                      onChanged: (val) =>
                          setState(() => _duracionMinutos = val.round()),
                    ),
                  ),
                  const Text('4h',
                      style: TextStyle(
                          fontSize: 11, color: AppTheme.textMuted)),
                ],
              ),
              Center(
                child: Text(
                  'Duracion seleccionada: $_duracionMinutos minutos',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.accentPurpleLight),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        ElevatedButton(
          onPressed: _iniciarTemporizador,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: const Text('Iniciar sesion',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }

  // --- PANTALLA DE TEMPORIZADOR ACTIVO ---
  Widget _pantallaTemporizador(TimerSession sesion) {
    final segundos = sesion.segundosRestantes;
    final totalSegundos = sesion.duracionPlanificadaMinutos * 60;
    final progreso = 1.0 - (segundos / totalSegundos);
    final tieneDistraccion = sesion.minutosDistraccion > 0;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Nombre de la tarea
          Text(
            sesion.nombre,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentPurple.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _nombreTipo(sesion.tipo),
              style: const TextStyle(
                  fontSize: 12, color: AppTheme.accentPurpleLight),
            ),
          ),
          const SizedBox(height: 48),

          // Reloj circular
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: progreso,
                  strokeWidth: 10,
                  backgroundColor: AppTheme.borderColor,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    tieneDistraccion
                        ? AppTheme.colorWarning
                        : AppTheme.accentPurple,
                  ),
                ),
              ),
              Column(
                children: [
                  Text(
                    _formatearTiempo(segundos),
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const Text(
                    'restantes',
                    style: TextStyle(
                        fontSize: 13, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Indicadores de tiempo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _indicadorTiempo(
                emoji: '📖',
                label: 'Productivo',
                valor:
                '${sesion.minutosProductivosActuales}min',
                color: AppTheme.colorSuccess,
              ),
              _indicadorTiempo(
                emoji: '📱',
                label: 'Distraccion',
                valor: '${sesion.minutosDistraccion}min',
                color: sesion.minutosDistraccion > 0
                    ? AppTheme.colorDanger
                    : AppTheme.textMuted,
              ),
              _indicadorTiempo(
                emoji: '⭐',
                label: 'Factor XP',
                valor:
                '${(sesion.factorXP * 100).round()}%',
                color: sesion.factorXP >= 0.7
                    ? AppTheme.colorSuccess
                    : AppTheme.colorWarning,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Aviso si hay distraccion
          if (tieneDistraccion)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.colorWarning.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppTheme.colorWarning.withOpacity(0.3),
                    width: 0.5),
              ),
              child: const Row(
                children: [
                  Text('⚠️', style: TextStyle(fontSize: 16)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Saliste de la app. Ese tiempo se conto como distraccion.',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.colorWarning,
                          height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          const Spacer(),

          // Boton de cancelar
          OutlinedButton(
            onPressed: _cancelarTemporizador,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.colorDanger,
              side: const BorderSide(
                  color: AppTheme.colorDanger, width: 0.5),
              padding: const EdgeInsets.symmetric(
                  vertical: 14, horizontal: 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancelar sesion'),
          ),
        ],
      ),
    );
  }

  // --- PANTALLA DE RESULTADOS ---
  Widget _pantallaResultados(TimerSession sesion) {
    final usuario = context.read<AppProvider>().usuario;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            sesion.estado == EstadoSesion.completada ? '🎉' : '✅',
            style: const TextStyle(fontSize: 72),
          ),
          const SizedBox(height: 16),
          Text(
            sesion.estado == EstadoSesion.completada
                ? 'Sesion completada'
                : 'Sesion registrada',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sesion.nombre,
            style: const TextStyle(fontSize: 15, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 32),

          // Resumen de resultados
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.borderColor, width: 0.5),
            ),
            child: Column(
              children: [
                _filaResultado(
                    '📖', 'Tiempo productivo',
                    '${sesion.minutosProductivos} min',
                    AppTheme.colorSuccess),
                const Divider(color: AppTheme.borderColor, height: 20),
                _filaResultado(
                    '📱', 'Tiempo de distraccion',
                    '${sesion.minutosDistraccion} min',
                    sesion.minutosDistraccion > 0
                        ? AppTheme.colorDanger
                        : AppTheme.textMuted),
                const Divider(color: AppTheme.borderColor, height: 20),
                _filaResultado(
                    '⭐', 'Factor XP aplicado',
                    '${(sesion.factorXP * 100).round()}%',
                    sesion.factorXP >= 0.7
                        ? AppTheme.colorSuccess
                        : AppTheme.colorWarning),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Boton para guardar y continuar
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (usuario != null) {
                  await context
                      .read<TimerProvider>()
                      .confirmarResultados(usuario);
                  if (mounted) {
                    await context
                        .read<AppProvider>()
                        .inicializarUsuario(usuario.uid);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sesion guardada. XP actualizado.'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Guardar y continuar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _indicadorTiempo({
    required String emoji,
    required String label,
    required String valor,
    required Color color,
  }) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(valor,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: color)),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
      ],
    );
  }

  Widget _filaResultado(
      String emoji, String label, String valor, Color color) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppTheme.textMuted)),
        ),
        Text(valor,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color)),
      ],
    );
  }
}