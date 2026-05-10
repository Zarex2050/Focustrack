// Widgets reutilizables de FocusTrack
// Cada widget encapsula un componente visual especifico

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/activity_model.dart';
import '../models/mission_model.dart';

// --- BARRA DE XP ---
// Muestra el progreso del usuario hacia el siguiente nivel

class XpBarWidget extends StatelessWidget {
  final int xpActual;
  final int xpMaximo;
  final int nivel;

  const XpBarWidget({
    super.key,
    required this.xpActual,
    required this.xpMaximo,
    required this.nivel,
  });

  @override
  Widget build(BuildContext context) {
    final porcentaje = (xpActual / xpMaximo).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Nivel $nivel',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 12,
                ),
              ),
              Text(
                '$xpActual / $xpMaximo XP',
                style: const TextStyle(
                  color: AppTheme.accentPurpleLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Barra de progreso animada
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: porcentaje,
              backgroundColor: Colors.white.withOpacity(0.07),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppTheme.accentPurple,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

// --- TARJETA DE ESTADISTICA ---
// Muestra un numero grande con etiqueta y nota descriptiva

class StatCardWidget extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final String nota;
  final Color colorValor;

  const StatCardWidget({
    super.key,
    required this.etiqueta,
    required this.valor,
    this.nota = '',
    this.colorValor = AppTheme.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: colorValor,
            ),
          ),
          if (nota.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              nota,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// --- TARJETA DE MISION ---
// Muestra una mision con su estado de completado e icono

class MissionCardWidget extends StatelessWidget {
  final MissionModel mision;
  final VoidCallback? onTap;

  const MissionCardWidget({
    super.key,
    required this.mision,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: mision.completada ? null : onTap,
      child: AnimatedOpacity(
        opacity: mision.completada ? 0.5 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: mision.completada
                  ? AppTheme.borderColor
                  : AppTheme.borderColor,
              width: 0.5,
            ),
          ),
          child: Row(
            children: [
              // Icono de la mision
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(mision.icono, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              // Informacion de la mision
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mision.titulo,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mision.descripcion,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Recompensa de XP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${mision.xpRecompensa} XP',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.accentPurpleLight,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Circulo de completado
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: mision.completada
                        ? AppTheme.colorSuccess
                        : Colors.white.withOpacity(0.2),
                    width: 1.5,
                  ),
                  color: mision.completada
                      ? AppTheme.colorSuccess.withOpacity(0.15)
                      : Colors.transparent,
                ),
                child: mision.completada
                    ? const Icon(
                        Icons.check,
                        size: 12,
                        color: AppTheme.colorSuccess,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- TARJETA DE ACTIVIDAD ---
// Muestra una actividad del registro diario

class ActivityCardWidget extends StatelessWidget {
  final ActivityModel actividad;

  const ActivityCardWidget({super.key, required this.actividad});

  Color get _colorTipo {
    switch (actividad.tipo) {
      case TipoActividad.productiva:
        return AppTheme.colorSuccess;
      case TipoActividad.academica:
        return AppTheme.colorWarning;
      case TipoActividad.distraccion:
        return AppTheme.colorDanger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.borderColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Punto de color que indica el tipo
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _colorTipo,
            ),
          ),
          // Nombre y tipo de la actividad
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  actividad.nombre,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  actividad.tipoTexto,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
          // Duracion y XP ganado
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                actividad.duracionTexto,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                actividad.xpGanado > 0
                    ? '+${actividad.xpGanado} XP'
                    : 'sin XP',
                style: TextStyle(
                  fontSize: 11,
                  color: actividad.xpGanado > 0
                      ? AppTheme.accentPurpleLight
                      : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- TARJETA DE RECOMENDACION ---
// Muestra un consejo o alerta generada por el sistema

class RecommendationCardWidget extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final String icono;
  final String tipo; // 'alerta', 'motivacion', 'sugerencia', 'logro'

  const RecommendationCardWidget({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.icono,
    this.tipo = 'sugerencia',
  });

  Color get _colorBorde {
    switch (tipo) {
      case 'alerta':
        return AppTheme.colorDanger;
      case 'motivacion':
        return AppTheme.colorWarning;
      case 'logro':
        return AppTheme.colorSuccess;
      default:
        return AppTheme.accentPurple;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      // ClipRRect recorta la barra de acento dentro del radio del card
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            // Barra de color a la izquierda, fija al alto del card
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: _colorBorde),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 14, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(icono, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titulo, style: const TextStyle(fontSize: 13,
                            fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text(descripcion, style: const TextStyle(fontSize: 12,
                            color: AppTheme.textMuted, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
