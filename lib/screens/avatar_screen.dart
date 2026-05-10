// Pantalla del avatar
// Muestra la evolucion del personaje y los logros desbloqueados

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/gamification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class AvatarScreen extends StatelessWidget {
  const AvatarScreen({super.key});

  // Etapas de evolucion del avatar en orden
  static const _etapas = [
    {'id': 'semilla', 'emoji': '🥚', 'label': 'Semilla', 'xpMin': 0},
    {'id': 'planta', 'emoji': '🌱', 'label': 'Planta', 'xpMin': 500},
    {'id': 'brote', 'emoji': '🌿', 'label': 'Brote', 'xpMin': 2000},
    {'id': 'arbol', 'emoji': '🌳', 'label': 'Arbol', 'xpMin': 5000},
    {'id': 'bosque', 'emoji': '🌲', 'label': 'Bosque', 'xpMin': 10000},
  ];

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AppProvider>().usuario;

    if (usuario == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.accentPurple),
      );
    }

    final infoAvatar =
        GamificationService.infoAvatar(usuario.etapaAvatar);
    final xpTotal = (usuario.nivel - 1) * usuario.xpParaSiguienteNivel +
        usuario.xp;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Mi Avatar'),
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
          // Tarjeta principal del avatar con animacion de flotacion
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(20),
              border:
                  Border.all(color: AppTheme.borderColor, width: 0.5),
            ),
            child: Column(
              children: [
                // Emoji animado del avatar
                _AvatarAnimado(emoji: infoAvatar['emoji']!),
                const SizedBox(height: 12),
                Text(
                  infoAvatar['nombre']!,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Nivel ${usuario.nivel} — ${usuario.rango}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.accentPurpleLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  infoAvatar['descripcion']!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Barra de XP hacia la siguiente etapa del avatar
                XpBarWidget(
                  xpActual: usuario.xp,
                  xpMaximo: usuario.xpParaSiguienteNivel,
                  nivel: usuario.nivel,
                ),
                const SizedBox(height: 20),
                // Estadisticas del avatar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statAvatar(
                      valor: '$xpTotal',
                      etiqueta: 'XP total',
                      color: AppTheme.accentPurpleLight,
                    ),
                    _dividerVertical(),
                    _statAvatar(
                      valor: '${usuario.racha}',
                      etiqueta: 'Racha',
                      color: AppTheme.colorWarning,
                    ),
                    _dividerVertical(),
                    _statAvatar(
                      valor: '${usuario.logrosDesbloqueados.length}',
                      etiqueta: 'Logros',
                      color: AppTheme.colorSuccess,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Camino de evolucion del avatar
          const Text(
            'CAMINO DE EVOLUCION',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: _etapas.map((etapa) {
              final esActual = etapa['id'] == usuario.etapaAvatar;
              final esBloqueada = xpTotal < (etapa['xpMin'] as int);
              return Expanded(
                child: _EtapaAvatar(
                  emoji: etapa['emoji'] as String,
                  label: etapa['label'] as String,
                  xpMin: etapa['xpMin'] as int,
                  esActual: esActual,
                  esBloqueada: esBloqueada,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Logros desbloqueados
          const Text(
            'LOGROS DESBLOQUEADOS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          if (usuario.logrosDesbloqueados.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.borderColor, width: 0.5),
              ),
              child: const Center(
                child: Text(
                  'Completa misiones y mantén tu racha\npara desbloquear logros.',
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
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: usuario.logrosDesbloqueados.length,
              itemBuilder: (context, i) {
                final idLogro = usuario.logrosDesbloqueados[i];
                final info = GamificationService.catalogoLogros[idLogro];
                if (info == null) return const SizedBox();
                return _TarjetaLogro(
                  emoji: info['icono']!,
                  titulo: info['titulo']!,
                  xp: info['xp']!,
                );
              },
            ),

          const SizedBox(height: 20),

          // Logros pendientes de desbloquear
          const Text(
            'PROXIMOS LOGROS',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          ...GamificationService.catalogoLogros.entries
              .where((e) =>
                  !usuario.logrosDesbloqueados.contains(e.key))
              .map((e) => _LogroPendiente(
                    emoji: e.value['icono']!,
                    titulo: e.value['titulo']!,
                    descripcion: e.value['descripcion']!,
                    xp: e.value['xp']!,
                  ))
              .toList(),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _statAvatar({
    required String valor,
    required String etiqueta,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          valor,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          etiqueta,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _dividerVertical() {
    return Container(
      height: 40,
      width: 0.5,
      color: AppTheme.borderColor,
    );
  }
}

// --- AVATAR CON ANIMACION DE FLOTACION ---
class _AvatarAnimado extends StatefulWidget {
  final String emoji;
  const _AvatarAnimado({required this.emoji});

  @override
  State<_AvatarAnimado> createState() => _AvatarAnimadoState();
}

class _AvatarAnimadoState extends State<_AvatarAnimado>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animacion;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // Animacion de flotacion suave hacia arriba y abajo
    _animacion = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animacion,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _animacion.value),
        child: Text(
          widget.emoji,
          style: const TextStyle(fontSize: 80),
        ),
      ),
    );
  }
}

// --- TARJETA DE ETAPA DEL AVATAR ---
class _EtapaAvatar extends StatelessWidget {
  final String emoji;
  final String label;
  final int xpMin;
  final bool esActual;
  final bool esBloqueada;

  const _EtapaAvatar({
    required this.emoji,
    required this.label,
    required this.xpMin,
    required this.esActual,
    required this.esBloqueada,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: esBloqueada ? 0.35 : 1.0,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: esActual
              ? AppTheme.accentPurple.withOpacity(0.1)
              : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: esActual
                ? AppTheme.accentPurple
                : AppTheme.borderColor,
            width: esActual ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: esActual
                    ? AppTheme.accentPurpleLight
                    : AppTheme.textMuted,
                fontWeight: esActual ? FontWeight.w600 : FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            if (xpMin > 0)
              Text(
                xpMin >= 1000 ? '${xpMin ~/ 1000}k XP' : '$xpMin XP',
                style: const TextStyle(
                  fontSize: 9,
                  color: AppTheme.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// --- TARJETA DE LOGRO DESBLOQUEADO ---
class _TarjetaLogro extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String xp;

  const _TarjetaLogro({
    required this.emoji,
    required this.titulo,
    required this.xp,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 6),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            '+$xp XP',
            style: const TextStyle(
              fontSize: 10,
              color: AppTheme.accentPurpleLight,
            ),
          ),
        ],
      ),
    );
  }
}

// --- LOGRO PENDIENTE ---
class _LogroPendiente extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String descripcion;
  final String xp;

  const _LogroPendiente({
    required this.emoji,
    required this.titulo,
    required this.descripcion,
    required this.xp,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.45,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text('🔒', style: const TextStyle(fontSize: 18)),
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
                  const SizedBox(height: 2),
                  Text(
                    descripcion,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '+$xp XP',
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
