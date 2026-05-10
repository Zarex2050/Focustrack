// Modelo de sesion de temporizador
// Representa una sesion de estudio activa o completada

import 'activity_model.dart';

enum EstadoSesion { activa, completada, cancelada }

class TimerSession {
  final String id;
  final String nombre;
  final TipoActividad tipo;
  final int duracionPlanificadaMinutos;
  final DateTime inicio;
  int minutosProductivos;
  int minutosDistraccion;
  EstadoSesion estado;

  TimerSession({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.duracionPlanificadaMinutos,
    required this.inicio,
    this.minutosProductivos = 0,
    this.minutosDistraccion = 0,
    this.estado = EstadoSesion.activa,
  });

  // Porcentaje de distraccion respecto al tiempo total transcurrido
  double get porcentajeDistraccion {
    final total = minutosProductivos + minutosDistraccion;
    if (total == 0) return 0;
    return minutosDistraccion / total;
  }

  // El XP se reduce si el usuario se distrae mas del 20% del tiempo
  double get factorXP {
    if (porcentajeDistraccion <= 0.20) return 1.0;
    if (porcentajeDistraccion <= 0.40) return 0.7;
    if (porcentajeDistraccion <= 0.60) return 0.4;
    return 0.2;
  }

  // Segundos restantes de la sesion planificada
  int get segundosRestantes {
    final transcurridos = DateTime.now().difference(inicio).inSeconds;
    final total = duracionPlanificadaMinutos * 60;
    return (total - transcurridos).clamp(0, total);
  }

  bool get haTerminado => segundosRestantes == 0;

  // Minutos productivos en vivo: tiempo transcurrido menos distraccion.
  // Si la sesion ya termino o se cancelo, devuelve el valor final guardado.
  int get minutosProductivosActuales {
    if (estado != EstadoSesion.activa) return minutosProductivos;
    final transcurridos = DateTime.now().difference(inicio).inMinutes;
    return (transcurridos - minutosDistraccion)
        .clamp(0, duracionPlanificadaMinutos);
  }
}