# FocusTrack
Aplicacion movil de productividad academica gamificada para estudiantes universitarios.

Desarrollada con Flutter y Firebase como parte del proyecto de Innovacion Tecnologica.
**Equipo 2 — ITSON 2026**

---

## Descripcion del proyecto

FocusTrack transforma la productividad personal en una experiencia interactiva y motivadora.
A diferencia de las apps restrictivas, usa gamificacion, un avatar evolutivo y analisis
inteligente del comportamiento para ayudar a los estudiantes a desarrollar habitos positivos
sin frustracion.

---

## Tecnologias utilizadas

| Tecnologia | Uso |
|---|---|
| Flutter + Dart | Framework multiplataforma para Android |
| Firebase Auth | Autenticacion de usuarios |
| Cloud Firestore | Base de datos en tiempo real |
| Firebase Analytics | Analisis de comportamiento |
| Provider | Manejo de estado global |
| fl_chart | Graficas de barras y dona |
| Google Fonts | Tipografia DM Sans |

---

## Estructura del proyecto

```
lib/
├── main.dart                    # Punto de entrada, inicializa Firebase
├── firebase_options.dart        # Configuracion de Firebase (se genera con CLI)
├── theme/
│   └── app_theme.dart           # Paleta de colores y tema oscuro
├── models/
│   ├── user_model.dart          # Modelo del usuario con XP y nivel
│   ├── activity_model.dart      # Modelo de actividad registrada
│   └── mission_model.dart       # Modelo de mision diaria/semanal
├── services/
│   ├── auth_service.dart        # Registro e inicio de sesion con Firebase
│   ├── firestore_service.dart   # Lectura y escritura en Firestore
│   └── gamification_service.dart # Logica de XP, niveles, rachas y logros
├── providers/
│   └── app_provider.dart        # Estado global con ChangeNotifier
├── widgets/
│   └── app_widgets.dart         # Widgets reutilizables (XpBar, StatCard, etc.)
└── screens/
    ├── login_screen.dart        # Pantalla de login y registro
    ├── main_scaffold.dart       # Navegacion inferior entre pantallas
    ├── home_screen.dart         # Inicio: XP, racha, misiones, recomendaciones
    ├── activities_screen.dart   # Registro y historial de actividades
    ├── statistics_screen.dart   # Graficas y analisis semanal
    ├── avatar_screen.dart       # Avatar evolutivo y logros
    └── profile_screen.dart      # Perfil del usuario y configuracion
```

---

## Como ejecutar el proyecto

### Requisitos previos
- Flutter SDK 3.0 o superior
- Dart SDK 3.0 o superior
- Android Studio o VS Code con extension Flutter
- Cuenta en Firebase (gratuita)

### Paso 1: Clonar e instalar dependencias

```bash
git clone <url-del-repositorio>
cd focustrack
flutter pub get
```

### Paso 2: Crear el proyecto en Firebase

1. Ve a https://console.firebase.google.com
2. Crea un nuevo proyecto llamado `focustrack`
3. Activa **Authentication** con proveedor de correo y contrasena
4. Activa **Cloud Firestore** en modo prueba
5. Activa **Firebase Analytics**

### Paso 3: Conectar Flutter con Firebase

```bash
# Instala la CLI de FlutterFire
dart pub global activate flutterfire_cli

# Conecta el proyecto (reemplaza con tu ID de proyecto)
flutterfire configure --project=focustrack-tu-id
```

Esto genera automaticamente el archivo `lib/firebase_options.dart` con
las credenciales reales de tu proyecto.

### Paso 4: Configurar Firestore

En la consola de Firebase, ve a Firestore > Reglas y pega el contenido
del archivo `firestore.rules` del proyecto.

### Paso 5: Ejecutar la app

```bash
# Verifica que haya un dispositivo conectado o emulador activo
flutter devices

# Ejecuta la aplicacion
flutter run
```

---

## Modulo de gamificacion

### Sistema de XP
- Actividad productiva: 0.5 XP por minuto
- Actividad academica: 0.4 XP por minuto
- Distraccion: 0 XP

### Niveles
- El XP necesario para subir de nivel aumenta 30% cada nivel
- Formula: `xpParaNivel = round(500 * (1 + (nivel - 1) * 0.3))`

### Rachas
- Se incrementa cada dia consecutivo que el usuario abre la app
- Si pasan mas de 2 dias sin actividad, la racha se reinicia a 1

### Etapas del avatar
| Etapa | XP minimo | Emoji |
|---|---|---|
| Semilla | 0 | 🥚 |
| Planta | 500 | 🌱 |
| Brote | 2,000 | 🌿 |
| Arbol | 5,000 | 🌳 |
| Bosque | 10,000 | 🌲 |

### Logros disponibles
| Logro | Condicion | XP |
|---|---|---|
| Racha de 7 dias | Racha >= 7 | 150 |
| Maestro de la constancia | Racha >= 30 | 500 |
| Explorador | Nivel >= 5 | 100 |
| Estudiante Avanzado | Nivel >= 10 | 300 |
| Dia Productivo | Productividad >= 70% | 80 |

---

## Pantallas de la aplicacion

| Pantalla | Descripcion |
|---|---|
| Login | Registro e inicio de sesion con Firebase Auth |
| Inicio | Perfil, XP, racha, misiones del dia y recomendaciones |
| Actividades | Formulario de registro y historial del dia |
| Estadisticas | Graficas semanal y de dona, recomendaciones inteligentes |
| Avatar | Evolucion del personaje y logros desbloqueados |
| Perfil | Datos del usuario, configuracion y cierre de sesion |

---

## Modelo de negocio (Freemium)

**Version gratuita (MVP):**
- Registro de actividades
- Sistema de XP, niveles y rachas
- Avatar basico
- Estadisticas simples
- Misiones diarias

**Version Premium (version futura):**
- Analisis avanzado con IA
- Reportes exportables
- Personalizacion avanzada del avatar
- Integracion con Google Calendar
- Experiencia sin publicidad

**Precio sugerido:** entre 2 y 5 USD por mes

---

## Alumnos

| Nombre | Matricula |
|---|---|
| Alejandro Castro Valenzuela | 00000228536 |
| Francisco Javier Bracamontes Avendano | 00000239736 |
| Ruben Aguilar Verdugo | 00000283037 |
| Hugo Enrique Duarte Sotomea | 00000165097 |

Materia: Innovacion Tecnologica
Fecha: Mayo 2026
