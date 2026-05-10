// Pantalla de inicio
// Muestra el resumen del dia, XP, racha y misiones activas

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/monitoring_status_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final usuario = provider.usuario;

    if (usuario == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.accentPurple),
      );
    }

    final producPorcentaje =
        (usuario.porcentajeProductividad * 100).round();

    // Muestra la notificacion de logro desbloqueado si hay alguno nuevo
    if (provider.logrosNuevos != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Logro desbloqueado: ${provider.logrosNuevos}',
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            backgroundColor: AppTheme.bgCard,
          ),
        );
        provider.limpiarNotificacionLogro();
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Encabezado con avatar y racha
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.borderColor, width: 0.5),
              ),
              child: Row(
                children: [
                  // Avatar del usuario
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF2A2440),
                      border: Border.all(
                          color: AppTheme.accentPurple, width: 2),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            _emojiAvatar(usuario.etapaAvatar),
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        // Indicador del nivel
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.accentPurple,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppTheme.bgPrimary, width: 1),
                            ),
                            child: Text(
                              '${usuario.nivel}',
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          usuario.nombre,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Nivel ${usuario.nivel} — ${usuario.rango}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Indicador de racha
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.colorWarning.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppTheme.colorWarning.withOpacity(0.3),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🔥',
                            style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 4),
                        Text(
                          '${usuario.racha} dias',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.colorWarning,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Barra de XP
            XpBarWidget(
              xpActual: usuario.xp,
              xpMaximo: usuario.xpParaSiguienteNivel,
              nivel: usuario.nivel,
            ),
            const SizedBox(height: 12),

            // Estadisticas rapidas del dia
            Row(
              children: [
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'XP Total',
                    valor: _formatearNumero(
                        (usuario.nivel - 1) *
                                usuario.xpParaSiguienteNivel +
                            usuario.xp),
                    nota: '+${usuario.xp} hoy',
                    colorValor: AppTheme.accentPurpleLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Racha',
                    valor: '${usuario.racha}',
                    nota: 'dias consecutivos',
                    colorValor: AppTheme.colorWarning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Productividad',
                    valor: '$producPorcentaje%',
                    nota: '${(usuario.minutosProductivosHoy / 60).toStringAsFixed(1)}h productivas',
                    colorValor: AppTheme.colorSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Seccion de misiones del dia
            _seccionTitulo('Misiones de hoy'),
            const SizedBox(height: 8),
            ...provider.misiones.map(
              (mision) => MissionCardWidget(
                mision: mision,
                onTap: () => provider.completarMision(mision.id),
              ),
            ),
            const SizedBox(height: 20),

            // Recomendaciones inteligentes
            _seccionTitulo('Recomendaciones'),
            const SizedBox(height: 8),
            ...provider.recomendaciones.map(
              (rec) => RecommendationCardWidget(
                titulo: rec['titulo']!,
                descripcion: rec['descripcion']!,
                icono: rec['icono']!,
                tipo: rec['tipo']!,
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Titulo de seccion en mayusculas con espaciado
  Widget _seccionTitulo(String texto) {
    return Text(
      texto.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.08,
        color: AppTheme.textMuted,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // Emoji del avatar segun la etapa
  String _emojiAvatar(String etapa) {
    switch (etapa) {
      case 'semilla': return '🥚';
      case 'planta': return '🌱';
      case 'brote': return '🌿';
      case 'arbol': return '🌳';
      case 'bosque': return '🌲';
      default: return '🥚';
    }
  }

  // Formatea numeros grandes con comas
  String _formatearNumero(int numero) {
    if (numero >= 1000) {
      return '${(numero / 1000).toStringAsFixed(1)}k';
    }
    return '$numero';
  }
}
