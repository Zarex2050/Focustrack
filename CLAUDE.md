# CLAUDE.md — FocusTrack

Contexto completo del proyecto para asistentes de IA. Lee esto antes de tocar cualquier archivo.

---

## Que es FocusTrack

App Android de productividad academica gamificada para estudiantes universitarios. El usuario registra su tiempo de estudio (manual o con temporizador), gana XP, sube de nivel, mantiene rachas y desbloquea logros. El avatar del usuario evoluciona visualmente conforme acumula XP.

**Equipo:** Alejandro Castro, Francisco Bracamontes, Ruben Aguilar, Hugo Duarte  
**Institucion:** ITSON — Innovacion Tecnologica 2026  
**Estado:** MVP funcional, corriendo en Samsung Galaxy A54 5G (Android 16, API 36)

---

## Stack

| Capa | Tecnologia |
|---|---|
| Framework | Flutter 3.32.0 (Dart SDK >=3.0.0) |
| Auth | Firebase Auth (email/password) |
| Base de datos | Cloud Firestore |
| Analitica | Firebase Analytics |
| Estado global | Provider ^6.1.1 |
| Graficas | fl_chart ^0.66.2 |
| Segundo plano | WorkManager ^0.5.2 + usage_stats ^1.3.0 |
| Persistencia local | shared_preferences ^2.2.2 |
| Fuentes | google_fonts ^6.1.0 |
| IDs unicos | uuid ^4.3.3 |
| Internacionalizacion | intl ^0.19.0 |

**Proyecto Firebase:** `focustrak-43a82`  
**Package Android:** `com.focustrack.app`  
**minSdk:** 21 — **targetSdk/compileSdk:** 36  
**NDK:** `27.0.12077973` (requerido por Firebase plugins)

---

## Estructura de carpetas

```
lib/
├── main.dart                    # Entry point, MultiProvider, Firebase init, WorkManager init
├── firebase_options.dart        # Generado por flutterfire configure, NO editar a mano
├── theme/
│   └── app_theme.dart           # Todos los colores y el ThemeData oscuro
├── models/
│   ├── user_model.dart          # UserModel con XP, nivel, racha, avatar
│   ├── activity_model.dart      # ActivityModel + enum TipoActividad
│   ├── mission_model.dart       # MissionModel para misiones del dia
│   └── timer_session_model.dart # TimerSession con estado, factor XP y calculo de distraccion
├── providers/
│   ├── app_provider.dart        # Estado global del usuario y actividades
│   └── timer_provider.dart      # Estado del temporizador activo + WidgetsBindingObserver
├── services/
│   ├── auth_service.dart        # Login, registro, logout con Firebase Auth
│   ├── firestore_service.dart   # CRUD de usuarios y actividades en Firestore
│   ├── gamification_service.dart# Calculo de XP, niveles, rachas, logros y recomendaciones
│   ├── background_service.dart  # WorkManager: inicializacion, tarea periodica y callbackDispatcher
│   └── usage_monitor_service.dart # Lectura de usage_stats de Android, categorias de apps
├── screens/
│   ├── login_screen.dart        # Login y registro
│   ├── main_scaffold.dart       # BottomNavigationBar con 6 pestanas
│   ├── home_screen.dart         # Inicio: resumen del dia, misiones, recomendaciones
│   ├── activities_screen.dart   # Registro manual de actividades
│   ├── timer_screen.dart        # Temporizador con cuenta regresiva y deteccion de distraccion
│   ├── statistics_screen.dart   # Graficas de barras semanales con fl_chart
│   ├── avatar_screen.dart       # Avatar que evoluciona + logros desbloqueados
│   ├── profile_screen.dart      # Perfil, estadisticas globales y logout
│   └── permission_screen.dart   # Guia para otorgar permiso PACKAGE_USAGE_STATS
└── widgets/
    ├── app_widgets.dart         # Widgets reutilizables: tarjetas, botones, barras de XP
    └── monitoring_status_card.dart # Tarjeta del estado del monitoreo automatico en Inicio
```

---

## Arquitectura y convenciones

### Patron de estado

Se usa **Provider** con dos ChangeNotifier:

- `AppProvider` — fuente de verdad del usuario autenticado y sus actividades. Se inicializa cuando Firebase Auth detecta un usuario activo. Expone `usuario`, `actividades`, `misiones` y `recomendaciones`.
- `TimerProvider` — maneja el ciclo de vida del temporizador activo. Implementa `WidgetsBindingObserver` para detectar cuando la app va a segundo plano sin necesitar permisos especiales.

Ambos se registran en `MultiProvider` en `main.dart`.

### Flujo de datos

```
Firebase Auth → AppProvider.inicializarUsuario()
    → FirestoreService.obtenerUsuario()
    → GamificationService.actualizarRacha()
    → FirestoreService.guardarUsuario()
    → notifyListeners()
```

### Convenciones de codigo

- **Dart:** camelCase para variables y metodos, PascalCase para clases, snake_case para archivos
- **Comentarios:** en espanol, sin acentos (para evitar problemas de encoding en algunos editores)
- **Colores:** siempre usar constantes de `AppTheme`, nunca `Color(0xff...)` directos
- **Navegacion:** `Navigator.push` con `MaterialPageRoute`, sin router nombrado
- **Firestore:** colecciones en ingles (`users`, `activities`), campos en camelCase
- **No usar `initialValue`** en `DropdownButtonFormField` — no existe en Flutter 3.32, usar `value`
- **Border con borderRadius:** si los bordes tienen colores distintos, usar `Stack` con `Container` de acento en lugar de `Border()` con lados de diferentes colores (Flutter lo rechaza)

### Colores del tema (AppTheme)

```dart
bgPrimary        // Fondo principal oscuro
bgSurface        // Fondo de superficie (AppBar, BottomNav)
bgCard           // Fondo de tarjetas
textPrimary      // Texto principal blanco
textMuted        // Texto secundario gris
accentPurple     // Morado primario de accion
accentPurpleLight// Morado claro para textos y links
borderColor      // Color de bordes con opacidad
colorSuccess     // Verde para productivo
colorWarning     // Amarillo para advertencias
colorDanger      // Rojo para distraccion
```

---

## Modelos de datos

### UserModel (Firestore: `users/{uid}`)

```dart
uid, nombre, email
xp, xpParaSiguienteNivel, nivel
racha, ultimaSesion
minutosProductivosHoy, minutosDistraccionHoy
logrosDesbloqueados: List<String>
```

Getters calculados: `porcentajeXP`, `rango`, `porcentajeProductividad`, `etapaAvatar`

### ActivityModel (Firestore: `activities/{id}`)

```dart
id, nombre, tipo (TipoActividad), minutos, xpGanado, fecha, uidUsuario
```

`TipoActividad` enum: `productiva`, `academica`, `distraccion`

### TimerSession (solo en memoria, no en Firestore directamente)

```dart
id, nombre, tipo, duracionPlanificadaMinutos, inicio
minutosProductivos, minutosDistraccion
estado (activa, completada, cancelada)
```

Getters: `porcentajeDistraccion`, `factorXP`, `segundosRestantes`, `haTerminado`

Al finalizar se convierte en una o dos `ActivityModel` y se guarda en Firestore.

---

## Sistema de gamificacion

### XP por minuto

| Tipo | XP/minuto |
|---|---|
| Productiva | 0.5 |
| Academica | 0.4 |
| Distraccion | 0 |

### Formula de niveles

```
xpParaNivel(n) = round(500 * (1 + (n - 1) * 0.3))
```

Nivel 1 = 500 XP, Nivel 2 = 650 XP, Nivel 3 = 800 XP, etc.

### Rangos

| Niveles | Rango |
|---|---|
| 1–2 | Principiante |
| 3–5 | Explorador |
| 6–10 | Estudiante |
| 11–15 | Enfocado |
| 16–20 | Experto |
| 21+ | Maestro |

### Etapas del avatar (por XP total acumulado)

| XP | Etapa |
|---|---|
| 0 | Semilla 🥚 |
| 500 | Planta 🌱 |
| 2000 | Brote 🌿 |
| 5000 | Arbol 🌳 |
| 10000 | Bosque 🌲 |

### Logros

| ID | Condicion | XP |
|---|---|---|
| racha_7 | 7 dias consecutivos | 150 |
| racha_30 | 30 dias consecutivos | 500 |
| nivel_5 | Nivel >= 5 | 100 |
| nivel_10 | Nivel >= 10 | 300 |
| prod_70 | Productividad >= 70% en un dia | 80 |

### Factor XP del temporizador (por distraccion)

| Distraccion | Factor |
|---|---|
| <= 20% | 1.0 (completo) |
| 21–40% | 0.7 |
| 41–60% | 0.4 |
| > 60% | 0.2 |

---

## Sistema de temporizador

El temporizador simula monitoreo automatico sin permisos especiales de Android.

**Flujo:**
1. Usuario configura nombre, tipo y duracion (5–240 min)
2. `TimerProvider.iniciarSesion()` crea `TimerSession` y un `Timer.periodic` de 1 segundo
3. `WidgetsBindingObserver.didChangeAppLifecycleState()` detecta `paused/inactive/hidden`
4. Al salir guarda `DateTime` de salida; al volver calcula minutos afuera como distraccion
5. Al completar o cancelar llama a `confirmarResultados()` que guarda en Firestore
6. La pantalla muestra cuenta regresiva circular, minutos productivos/distraccion y factor XP

**Reglas:**
- Solo un temporizador activo a la vez
- Si se cancela, se registra el tiempo productivo acumulado hasta ese momento
- Con pantalla apagada el tiempo cuenta como distraccion
- Maximo 240 minutos (4 horas)
- El punto verde en la pestaña Sesion indica timer activo

---

## Monitoreo automatico (WorkManager + usage_stats)

Implementado pero requiere permiso especial `PACKAGE_USAGE_STATS` que el usuario activa manualmente en Configuracion de Android. `PermissionScreen` guia el proceso.

**Tarea periodica:** cada 15 minutos (minimo de WorkManager)  
**Callback:** `callbackDispatcher()` en `background_service.dart` — debe estar anotado con `@pragma('vm:entry-point')` y corre en un isolate separado, por eso inicializa Firebase de nuevo  
**Apps monitoreadas:** categorizadas en `usage_monitor_service.dart` por paquete Android

---

## Comandos

```bash
# Instalar dependencias
flutter pub get

# Correr en dispositivo conectado
flutter run

# Correr en dispositivo especifico (wireless Samsung)
flutter run -d adb-RZCWA19EX1Y-NabOc5._adb-tls-connect._tcp

# Build APK debug para distribuir sin Play Store
flutter build apk --debug
# Salida: build/app/outputs/flutter-apk/app-debug.apk

# Build APK release (requiere keystore configurado)
flutter build apk --release

# Ver dispositivos conectados
flutter devices

# Aceptar licencias de Android SDK
flutter doctor --android-licenses

# Limpiar build cache (util si hay errores raros de Gradle)
flutter clean && flutter pub get
```

---

## Configuracion Android requerida

### android/app/build.gradle.kts

```kotlin
android {
    namespace = "com.focustrack.app"
    compileSdk = 36
    ndkVersion = "27.0.12077973"  // OBLIGATORIO para Firebase plugins

    defaultConfig {
        applicationId = "com.focustrack.app"
        minSdk = 21
        targetSdk = 36
    }
}
```

### android/app/src/main/AndroidManifest.xml — permisos necesarios

```xml
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS"
    tools:ignore="ProtectedPermissions" />
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.INTERNET" />
```

Los receivers de WorkManager van dentro de `<application>` pero FUERA de `<activity>`. Ponerlos dentro de `<activity>` causa error de build de Gradle.

### Archivo privado (NO subir a GitHub)

`android/app/google-services.json` — descargar desde Firebase Console del proyecto `focustrak-43a82` y copiarlo manualmente en cada maquina de desarrollo.

---

## Errores comunes y soluciones

| Error | Causa | Solucion |
|---|---|---|
| `initialValue` en DropdownButtonFormField | No existe en Flutter 3.32 | Eliminar esa linea, usar solo `value` |
| `borderRadius` con border de colores distintos | Flutter no lo permite | Usar `Stack` con `Container` de color a la izquierda |
| `LocaleDataException` en DateFormat | intl no inicializado | Usar dias manuales `['Dom','Lun',...]` en lugar de `DateFormat('EEEE', 'es')` |
| `const _uuid = Uuid()` | Uuid() no es const | Cambiar a `final _uuid = const Uuid()` |
| Receivers dentro de `<activity>` en Manifest | Error de estructura XML | Moverlos despues del cierre `</activity>` |
| NDK version mismatch | Plugins requieren NDK 27 | Agregar `ndkVersion = "27.0.12077973"` en build.gradle.kts |
| `workmanager 0.5.2` no compila | Incompatible con Flutter 3.32 | Usar `^0.5.1+1` |
| `CardTheme` deprecated | Renombrado en Flutter reciente | Usar `CardThemeData` |
| `usuario == null` pantalla circular | Doc no existe en Firestore | En `inicializarUsuario`: si no existe, crear con datos de Auth |

---

## Firestore — estructura de colecciones

```
users/
  {uid}/
    uid, nombre, email, xp, xpParaSiguienteNivel, nivel
    racha, ultimaSesion, minutosProductivosHoy
    minutosDistraccionHoy, logrosDesbloqueados[]

activities/
  {id}/
    id, nombre, tipo, minutos, xpGanado, fecha, uidUsuario
```

**Reglas actuales:** modo prueba (permiten lectura/escritura sin autenticacion). Cambiar antes de produccion.

---

## Que falta por hacer

### Bugs conocidos

- [ ] `minutosProductivosHoy` y `minutosDistraccionHoy` en `UserModel` no se resetean automaticamente al cambiar el dia — hay que comparar `ultimaSesion.day` con `DateTime.now().day` en `inicializarUsuario`
- [ ] La pantalla de Estadisticas puede lanzar `LocaleDataException` si se usa `DateFormat` con locale — reemplazar con array manual de dias
- [ ] El error `borderRadius` en `RecommendationCardWidget` de `app_widgets.dart` — pendiente refactor con Stack

### Funcionalidades pendientes

- [ ] **Notificacion local al terminar el temporizador** — usar `flutter_local_notifications` para avisar aunque la app este en segundo plano
- [ ] **Reset diario de minutos** — al abrir la app comparar dia actual con `ultimaSesion` y resetear `minutosProductivosHoy/minutosDistraccionHoy` si es dia nuevo
- [ ] **Pantalla de detalle de actividad** — tocar una actividad en el historial para ver mas info
- [ ] **Editar o eliminar actividades** — deslizar para borrar en la lista
- [ ] **Misiones dinamicas** — actualmente hardcodeadas, deben generarse en base al historial real del usuario
- [ ] **Reglas de Firestore para produccion** — actualmente en modo prueba, agregar reglas que validen `request.auth.uid == resource.data.uidUsuario`
- [ ] **Agregar apps personalizadas al monitoreo** — interfaz para que el usuario clasifique sus propias apps
- [ ] **Compartir estadisticas** — exportar resumen semanal como imagen
- [ ] **Soporte iOS** — actualmente solo Android por `usage_stats` que es exclusivo de Android
- [ ] **Tests unitarios** — cero cobertura actualmente, prioridad: `GamificationService` y `TimerProvider`
- [ ] **Remover linea de assets en pubspec.yaml** si no existen imagenes locales — causa warning en build

### Mejoras de UX

- [ ] Animacion de subida de nivel con confeti
- [ ] Sonido o vibracion al completar el temporizador
- [ ] Modo claro (el tema actual es solo oscuro)
- [ ] Onboarding para usuarios nuevos explicando el sistema de XP

---

## Setup en maquina nueva

```bash
# 1. Instalar Flutter (Linux Mint — sin snap)
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.32.0-stable.tar.xz
tar xf flutter_linux_3.32.0-stable.tar.xz
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# 2. Instalar Android Studio y aceptar licencias
flutter doctor --android-licenses

# 3. Instalar NDK 27 desde Android Studio
# Tools > SDK Manager > SDK Tools > NDK (Side by side) version 27.0.12077973

# 4. Clonar o copiar el proyecto
cd ~/focustrack
flutter pub get

# 5. Copiar google-services.json (compartir de forma privada con el equipo)
cp /ruta/al/google-services.json android/app/google-services.json

# 6. Correr
flutter run
```

---

## Decisiones de diseno clave

**¿Por que Provider y no Riverpod o Bloc?**  
El equipo tenia experiencia basica con Flutter. Provider es el mas simple para un MVP con dos estados globales.

**¿Por que simular monitoreo con temporizador en lugar de usage_stats?**  
El permiso `PACKAGE_USAGE_STATS` no se puede solicitar via dialogo — el usuario debe activarlo manualmente en Configuracion del sistema, lo que genera friccion innecesaria en una app universitaria. El temporizador con `WidgetsBindingObserver` logra el mismo efecto sin permisos y es mas confiable entre versiones de Android.

**¿Por que Firestore y no SQLite local?**  
Permite que el mismo usuario use la app en multiples dispositivos y facilita que el equipo vea datos reales durante el desarrollo sin instrumentacion adicional.

**¿Por que WorkManager para el monitoreo automatico?**  
Es el estandar de Android para tareas periodicas que sobreviven al cierre de la app. La alternativa (`android_alarm_manager_plus`) tiene peor soporte en Android moderno.

**¿Por que fl_chart y no charts_flutter?**  
`charts_flutter` fue deprecado por Google. `fl_chart` es el sucesor comunitario mas activo con mejor documentacion.
