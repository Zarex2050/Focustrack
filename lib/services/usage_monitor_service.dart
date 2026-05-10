// Servicio de monitoreo de uso de aplicaciones
// Lee estadisticas de uso de Android para detectar actividad automaticamente
// Requiere el permiso especial PACKAGE_USAGE_STATS

import 'package:usage_stats/usage_stats.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_model.dart';

// Categorias de apps predefinidas para clasificar automaticamente
class AppCategory {
  final String nombre;
  final TipoActividad tipo;
  final List<String> paquetes;

  const AppCategory({
    required this.nombre,
    required this.tipo,
    required this.paquetes,
  });
}

class UsageMonitorService {
  // Clave para guardar la ultima vez que se proceso el uso
  static const String _keyUltimoChequeo = 'ultimo_chequeo_uso';

  // Categorias de aplicaciones conocidas
  // El equipo puede agregar mas paquetes segun necesidades
  static const List<AppCategory> _categoriasApps = [
    AppCategory(
      nombre: 'Redes sociales',
      tipo: TipoActividad.distraccion,
      paquetes: [
        'com.instagram.android',
        'com.facebook.katana',
        'com.twitter.android',
        'com.zhiliaoapp.musically', // TikTok
        'com.snapchat.android',
        'com.whatsapp',
        'org.telegram.messenger',
      ],
    ),
    AppCategory(
      nombre: 'Entretenimiento',
      tipo: TipoActividad.distraccion,
      paquetes: [
        'com.netflix.mediaclient',
        'com.google.android.youtube',
        'com.spotify.music',
        'com.amazon.avod.thirdpartyclient',
        'com.disney.disneyplus',
        'tv.twitch.android.app',
      ],
    ),
    AppCategory(
      nombre: 'Juegos',
      tipo: TipoActividad.distraccion,
      paquetes: [
        'com.king.candycrushsaga',
        'com.supercell.clashofclans',
        'com.mojang.minecraftpe',
      ],
    ),
    AppCategory(
      nombre: 'Productividad',
      tipo: TipoActividad.productiva,
      paquetes: [
        'com.google.android.apps.docs',
        'com.google.android.apps.sheets',
        'com.google.android.apps.slides',
        'com.microsoft.office.word',
        'com.microsoft.office.excel',
        'com.microsoft.office.powerpoint',
        'com.notion.id',
        'com.todoist.android',
        'md.obsidian',
      ],
    ),
    AppCategory(
      nombre: 'Educacion',
      tipo: TipoActividad.academica,
      paquetes: [
        'com.duolingo',
        'org.khanacademy.android',
        'com.coursera.android',
        'com.udemy.android',
        'com.google.android.apps.classroom',
        'com.blackboard.android',
      ],
    ),
  ];

  // Verifica si el permiso de uso de apps esta concedido
  static Future<bool> tienePermiso() async {
    try {
      final granted = await UsageStats.checkUsagePermission();
      return granted ?? false;
    } catch (e) {
      return false;
    }
  }

  // Abre la pantalla de configuracion del sistema para conceder el permiso
  static Future<void> solicitarPermiso() async {
    await UsageStats.grantUsagePermission();
  }

  // Obtiene el uso de apps desde la ultima vez que se chequeo
  // Devuelve una lista de actividades detectadas automaticamente
  static Future<List<Map<String, dynamic>>> obtenerUsoDesdeUltimoChequeo() async {
    final prefs = await SharedPreferences.getInstance();
    final ahora = DateTime.now();

    // Obtiene la ultima marca de tiempo guardada
    final ultimoChequeoMs = prefs.getInt(_keyUltimoChequeo);
    final inicio = ultimoChequeoMs != null
        ? DateTime.fromMillisecondsSinceEpoch(ultimoChequeoMs)
        : ahora.subtract(const Duration(hours: 1));

    // Guarda la marca de tiempo actual para el proximo chequeo
    await prefs.setInt(_keyUltimoChequeo, ahora.millisecondsSinceEpoch);

    try {
      // Consulta estadisticas de uso de Android
      final stats = await UsageStats.queryUsageStats(inicio, ahora);
      if (stats == null || stats.isEmpty) return [];

      final actividadesDetectadas = <Map<String, dynamic>>[];

      for (final stat in stats) {
        if (stat.packageName == null || stat.totalTimeInForeground == null) {
          continue;
        }

        final minutos =
            (int.tryParse(stat.totalTimeInForeground ?? '0') ?? 0) ~/
                60000; // Convierte ms a minutos

        // Ignora apps con menos de 1 minuto de uso
        if (minutos < 1) continue;

        // Busca en que categoria cae esta app
        final categoria = _buscarCategoria(stat.packageName!);
        if (categoria == null) continue;

        actividadesDetectadas.add({
          'nombre': categoria.nombre,
          'tipo': categoria.tipo,
          'minutos': minutos,
          'paquete': stat.packageName,
        });
      }

      return actividadesDetectadas;
    } catch (e) {
      return [];
    }
  }

  // Busca la categoria de una app por su nombre de paquete
  static AppCategory? _buscarCategoria(String paquete) {
    for (final categoria in _categoriasApps) {
      if (categoria.paquetes.contains(paquete)) {
        return categoria;
      }
    }
    return null;
  }

  // Agrega un paquete personalizado a la lista de monitoreo
  // Util para que el usuario defina sus propias apps productivas
  static Future<void> agregarAppPersonalizada({
    required String paquete,
    required TipoActividad tipo,
    required String nombre,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'app_custom_$paquete';
    await prefs.setString(key, '${tipo.name}|$nombre');
  }

  // Devuelve un resumen del tiempo total por tipo de actividad en el dia
  static Future<Map<TipoActividad, int>> resumenDelDia() async {
    final ahora = DateTime.now();
    final inicioDia = DateTime(ahora.year, ahora.month, ahora.day);

    try {
      final stats = await UsageStats.queryUsageStats(inicioDia, ahora);
      if (stats == null) return {};

      final resumen = <TipoActividad, int>{};

      for (final stat in stats) {
        if (stat.packageName == null) continue;
        final categoria = _buscarCategoria(stat.packageName!);
        if (categoria == null) continue;

        final minutos =
            (int.tryParse(stat.totalTimeInForeground ?? '0') ?? 0) ~/ 60000;

        resumen[categoria.tipo] = (resumen[categoria.tipo] ?? 0) + minutos;
      }

      return resumen;
    } catch (e) {
      return {};
    }
  }
}