# Pinaco — Guía de Configuración

## Requisitos previos

1. **Flutter SDK** — Instalar desde https://docs.flutter.dev/get-started/install/windows/mobile
2. **Android Studio** — con Android SDK y un emulador API 33+, o un dispositivo físico Android
3. **JDK 17+**

## Pasos para ejecutar el proyecto

### 1. Inicializar el proyecto Flutter

Desde la carpeta `Pinaco`, ejecutar:

```bash
flutter create . --org com.pinaco --project-name pinaco --platforms android
```

> Este comando añade los archivos de configuración Android que Flutter necesita (build.gradle, MainActivity.kt, etc.)
> sin sobreescribir los archivos de código que ya están creados.

### 2. Instalar dependencias

```bash
flutter pub get
```

### 3. Generar código (Drift + Freezed + Riverpod)

```bash
dart run build_runner build --delete-conflicting-outputs
```

Esto genera los archivos `.g.dart` y `.freezed.dart` en:
- `lib/core/models/` (MediaItem, Album)
- `lib/core/database/` (AppDatabase, DAOs)

### 4. Ejecutar en emulador/dispositivo

```bash
flutter run
```

---

## Estructura del proyecto

```
lib/
├── main.dart              # Punto de entrada
├── app.dart               # MaterialApp.router con tema y router
├── core/                  # Infraestructura compartida
│   ├── database/          # Drift (SQLite): tablas y DAOs
│   ├── models/            # MediaItem, Album, AppSettings (Freezed)
│   ├── providers/         # Riverpod providers globales
│   ├── repositories/      # Lógica de acceso a datos
│   ├── services/          # FileService, ThumbnailService, PermissionService
│   ├── router/            # GoRouter + rutas
│   ├── theme/             # Tema claro/oscuro
│   └── utils/             # Fechas, tamaños, duraciones
└── features/
    ├── gallery/           # Pantalla principal con grid de fotos/videos
    ├── import/            # Importar fotos desde el dispositivo
    ├── albums/            # Crear y gestionar álbumes
    ├── viewer/            # Visor pantalla completa
    ├── editor/            # Editor de imagen y recorte de video
    ├── camera/            # Cámara integrada
    ├── search/            # Búsqueda y filtros
    └── settings/          # Configuración de la app
```

## Funcionalidades

- **Importación selectiva**: Solo entran a la galería las fotos/videos que tú eliges
- **Grid reactivo**: La galería se actualiza automáticamente al importar/eliminar
- **Álbumes**: Crea álbumes personalizados y organiza tus medios
- **Visor**: Zoom en fotos, reproducción de videos, info del archivo
- **Editor de imágenes**: Recortar, rotar, filtros, ajustes de color
- **Recorte de video**: Timeline scrubber para cortar segmentos
- **Cámara**: Tomar fotos y videos directamente desde la app
- **Búsqueda**: Por nombre, tipo de archivo y rango de fechas
- **Tema**: Claro, oscuro o según el sistema

## Notas técnicas

- Las fotos importadas se **copian** al almacenamiento privado de la app (no referencias)
- Los thumbnails (300×300 JPEG) se generan automáticamente en `{appDir}/thumbnails/`
- La edición es **no destructiva**: el original siempre se preserva
- Base de datos: SQLite via Drift con streams reactivos
- Estado: Riverpod 2.x con StateNotifier y StreamProvider
