// Pantalla de estadisticas
// Muestra graficas de productividad semanal usando fl_chart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final usuario = provider.usuario;
    final resumen = provider.resumenSemanal;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Estadisticas'),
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
          // Grafica de barras semanal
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
                  'HORAS PRODUCTIVAS — ULTIMOS 7 DIAS',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.08,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                if (resumen.isEmpty)
                  const Center(
                    child: Text(
                      'Registra actividades para ver tus estadisticas',
                      style: TextStyle(
                          color: AppTheme.textMuted, fontSize: 13),
                    ),
                  )
                else
                  SizedBox(
                    height: 180,
                    child: _GraficaBarras(resumen: resumen),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Grafica de dona con distribucion de tiempo
          if (usuario != null) ...[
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
                    'DISTRIBUCION DEL TIEMPO HOY',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 0.08,
                      color: AppTheme.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SizedBox(
                        height: 120,
                        width: 120,
                        child: _GraficaDona(
                          minProductivos: usuario.minutosProductivosHoy,
                          minDistraccion: usuario.minutosDistraccionHoy,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _itemLeyenda(
                            color: AppTheme.colorSuccess,
                            etiqueta: 'Productivo',
                            valor:
                                '${(usuario.porcentajeProductividad * 100).round()}%',
                          ),
                          const SizedBox(height: 10),
                          _itemLeyenda(
                            color: AppTheme.colorDanger,
                            etiqueta: 'Distraccion',
                            valor: usuario.minutosProductivosHoy +
                                        usuario.minutosDistraccionHoy >
                                    0
                                ? '${(100 - usuario.porcentajeProductividad * 100).round()}%'
                                : '0%',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Estadisticas del resumen semanal
            Row(
              children: [
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Patron detectado',
                    valor: _detectarPatron(resumen),
                    colorValor: AppTheme.accentPurpleLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatCardWidget(
                    etiqueta: 'Mejor dia',
                    valor: _mejorDia(resumen),
                    nota: 'de productividad',
                    colorValor: AppTheme.colorSuccess,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],

          // Recomendaciones basadas en estadisticas
          const Text(
            'RECOMENDACIONES INTELIGENTES',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.08,
              color: AppTheme.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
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
    );
  }

  // Elemento de leyenda para la grafica de dona
  Widget _itemLeyenda({
    required Color color,
    required String etiqueta,
    required String valor,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              etiqueta,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
              ),
            ),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Detecta si la tendencia de productividad es ascendente o descendente
  String _detectarPatron(List<Map<String, dynamic>> resumen) {
    if (resumen.length < 2) return 'Sin datos';
    final primera = resumen.first['minutosProductivos'] as int;
    final ultima = resumen.last['minutosProductivos'] as int;
    if (ultima > primera) return 'En mejora';
    if (ultima < primera) return 'En baja';
    return 'Estable';
  }

  // Encuentra el dia con mas minutos productivos
  String _mejorDia(List<Map<String, dynamic>> resumen) {
    if (resumen.isEmpty) return '--';
    final mejor = resumen.reduce((a, b) =>
    (a['minutosProductivos'] as int) >
        (b['minutosProductivos'] as int)
        ? a
        : b);
    final fecha = mejor['fecha'] as DateTime;
    const dias = ['Dom', 'Lun', 'Mar', 'Mie', 'Jue', 'Vie', 'Sab'];
    return dias[fecha.weekday % 7];
  }
}

// --- GRAFICA DE BARRAS SEMANAL ---
class _GraficaBarras extends StatelessWidget {
  final List<Map<String, dynamic>> resumen;

  const _GraficaBarras({required this.resumen});

  @override
  Widget build(BuildContext context) {
    final dias = ['L', 'M', 'M', 'J', 'V', 'S', 'H'];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 8,
        barGroups: List.generate(resumen.length, (i) {
          final minProd = resumen[i]['minutosProductivos'] as int;
          final minDist = resumen[i]['minutosDistraccion'] as int;
          return BarChartGroupData(
            x: i,
            barRods: [
              // Barra de tiempo productivo
              BarChartRodData(
                toY: minProd / 60,
                color: AppTheme.colorSuccess,
                width: 12,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 2,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}h',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= dias.length) return const SizedBox();
                return Text(
                  dias[i],
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
          topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: FlGridData(
          show: true,
          horizontalInterval: 2,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppTheme.borderColor,
            strokeWidth: 0.5,
          ),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

// --- GRAFICA DE DONA ---
class _GraficaDona extends StatelessWidget {
  final int minProductivos;
  final int minDistraccion;

  const _GraficaDona({
    required this.minProductivos,
    required this.minDistraccion,
  });

  @override
  Widget build(BuildContext context) {
    final total = minProductivos + minDistraccion;

    if (total == 0) {
      return const Center(
        child: Text(
          'Sin datos\nhoy',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
        ),
      );
    }

    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: minProductivos.toDouble(),
            color: AppTheme.colorSuccess,
            radius: 28,
            title: '',
          ),
          PieChartSectionData(
            value: minDistraccion.toDouble(),
            color: AppTheme.colorDanger,
            radius: 28,
            title: '',
          ),
        ],
        centerSpaceRadius: 32,
        sectionsSpace: 2,
      ),
    );
  }
}
