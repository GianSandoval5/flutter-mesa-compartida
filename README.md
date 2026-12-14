<!-- mobile-factory:hero -->
<div align="center">
  <h1>Mesa Compartida</h1>
  <p>Coordina platos, porciones y llegadas para reuniones compartidas con Flutter y MobileLab SQLite.</p>
  <p>
    <a href="https://github.com/GianSandoval5/flutter-mesa-compartida/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/GianSandoval5/flutter-mesa-compartida/actions/workflows/ci.yml/badge.svg?branch=main"></a>
    <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-245e57?style=flat-square"></a>
    <img alt="Framework" src="https://img.shields.io/badge/framework-Flutter-245e57?style=flat-square">
  </p>
  <p><a href="CONTRIBUTING.md">Contribuir</a> · <a href="CODE_OF_CONDUCT.md">Código de conducta</a> · <a href="SECURITY.md">Seguridad</a> · <a href="LICENSE">Licencia</a></p>
</div>

<div align="center">

# Mesa Compartida

### Cada aporte cuenta. Nada se repite.

[![CI](https://github.com/GianSandoval5/flutter-mesa-compartida/actions/workflows/ci.yml/badge.svg)](https://github.com/GianSandoval5/flutter-mesa-compartida/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter)](https://flutter.dev/)
[![MobileLab](https://img.shields.io/badge/MobileLab-1.1.0-2E6F62)](https://github.com/GianSandoval5/MobileLab)
[![License: MIT](https://img.shields.io/badge/License-MIT-C76B4F.svg)](LICENSE)

**[Problema](#problema) · [Funciones](#funcionalidades) · [Instalación](#instalación) · [MobileLab](#mobilelab-y-sqlite) · [Pruebas](#calidad-y-pruebas) · [Arquitectura](#arquitectura)**

</div>

Mesa Compartida coordina reuniones donde cada persona lleva algo: evita platos duplicados, muestra cuántas porciones están cubiertas y acompaña la recepción hasta confirmar que todo llegó. Las semillas son sintéticas; no hay cuentas ni backend cloud conectado.

## Problema

En un almuerzo compartido, los compromisos suelen dispersarse entre chats. Eso produce duplicados, categorías vacías y aportes que nadie confirma. La app concentra reunión, responsable, porciones, categoría y estado sin convertirse en red social ni gestor de pagos.

Se revisaron proyectos públicos de potlucks y organización de eventos solo para entender patrones del problema. El código, la identidad visual y los flujos son originales.

## Funcionalidades

- Inicio con avance de porciones, carga, error, vacío, reintento y actualización.
- Alta validada de reunión, lugar, participantes y nota.
- Registro de plato, responsable, categoría, porciones y nota alimentaria.
- Detección de nombres duplicados sin depender de mayúsculas.
- Flujo de aporte: comprometido → listo → llegó.
- Flujo de reunión: planificando → recibiendo → cerrada.
- Tablero de recepción y resumen por categorías.
- Diseño adaptable, contraste alto, objetivos táctiles amplios y semántica accesible.

## Pantallas

Incluye seis vistas: inicio, nueva reunión, detalle, nuevo aporte, recepción y resumen. La pieza promocional real del proyecto está en [`docs/media/mesa-compartida-linkedin-1920x1080.jpg`](docs/media/mesa-compartida-linkedin-1920x1080.jpg).

## Stack y versiones

- Flutter estable y Dart 3.
- `material_ui` 1.12.0 y Material 3.
- `http` 1.x para CRUD ordinario.
- MobileLab 1.1.0 con SQLite local.
- `flutter_test` para dominio, DTO, HTTP, estado y widgets.

El publicador registra versiones exactas y resultados en `FACTORY_PROVENANCE.json`.

## Instalación

```bash
git clone https://github.com/GianSandoval5/flutter-mesa-compartida.git
cd flutter-mesa-compartida
flutter pub get
```

Descarga MobileLab 1.1.0 desde sus [releases oficiales](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0), verifica el archivo contra `SHA256SUMS`, renómbralo como `mobilelab` y colócalo en `PATH`.

```bash
mobilelab start --headless
flutter run
```

## MobileLab y SQLite

[MobileLab](https://github.com/GianSandoval5/MobileLab) es un sandbox local de desarrollo/CI. Necesita su proceso local activo; no es un servicio alojado y sus SDK de eventos opcionales no son clientes de base de datos.

[`mobilelab/data.yaml`](mobilelab/data.yaml) declara:

| Recurso | Ruta usada |
|---|---|
| Reuniones | `/api/gatherings` |
| Aportes | `/api/dish-commitments` |

El adaptador usa GET, PUT con ID estable y DELETE. La Data API también ofrece POST y PATCH según su [contrato oficial](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md).

| Plataforma | URL base |
|---|---|
| Android Emulator | `http://10.0.2.2:4566` |
| iOS Simulator | `http://127.0.0.1:4566` |
| Web/escritorio | `http://127.0.0.1:4566` |
| Dispositivo físico | `http://IP_DE_TU_EQUIPO:4566` |

Sobrescribe la URL con `flutter run --dart-define=MOBILELAB_URL=http://127.0.0.1:4566`. En un equipo físico, usa una IP LAN confiable o `adb reverse`; no expongas el sandbox a Internet.

El primer inicio crea `mobilelab/data.db`; los siguientes conservan datos y aplican semillas solo a recursos vacíos. `*.db`, `*.db-*`, `.state.json`, claves y datos reales están excluidos.

```bash
python3 scripts/verify_mobilelab.py
```

La prueba crea un puerto y directorio temporales, escribe una reunión y un aporte con el adaptador Dart, reinicia MobileLab, vuelve a leerlos y los elimina.

## Calidad y pruebas

```bash
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
python3 scripts/verify_mobilelab.py
flutter build apk --debug
```

Las pruebas unitarias no dependen del backend real: simulan HTTP, errores, JSON inválido y timeout. Las pruebas de widget cubren alta validada y error recuperable. GitHub Actions repite los controles y publica el APK debug como artefacto, no como instalador firmado de tienda.

## Arquitectura

```text
lib/features/gatherings/
├── domain/        # entidades, reglas puras y contrato
├── data/          # DTO y repositorio HTTP MobileLab inyectable
└── presentation/  # store y seis vistas
```

`GatheringStore` recibe `GatheringRepository`; el cliente HTTP se inyecta. Las pruebas usan `MemoryRepository`, sin sobreingeniería.

## De sandbox a producción

Implementa `GatheringRepository` contra HTTPS con autenticación, autorización por reunión, tokens breves, control de concurrencia, paginación, retención y observabilidad. Inyecta ese adaptador en `main.dart` y conserva MobileLab para CI. No guardes secretos en `--dart-define`.

## Limitaciones y hoja de ruta

- No sincroniza dispositivos ni envía invitaciones o notificaciones.
- Las notas alimentarias son informativas; no garantizan ausencia de alérgenos.
- No gestiona pagos, recetas ni compras.
- Hoja de ruta: edición, compartir resumen, recordatorios locales y modo colaborativo con backend productivo.

## Autor, comunidad y licencia

Creado por **Gian Sandoval — Arquitecto Mobile**.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

Si te resulta útil, te invito amablemente a dejar una ⭐. Revisa [CONTRIBUTING.md](CONTRIBUTING.md), [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md), [SECURITY.md](SECURITY.md) y [CHANGELOG.md](CHANGELOG.md).

El código original se distribuye bajo [MIT](LICENSE). Flutter, Dart, `http`, `material_ui` y MobileLab mantienen sus licencias y marcas; el publicador genera `THIRD_PARTY_NOTICES.md`.


## Conecta con Gian Sandoval

Si este proyecto te sirve, deja una ⭐ en el repositorio para apoyar la serie de proyectos abiertos.

- GitHub: https://github.com/GianSandoval5
- LinkedIn: https://www.linkedin.com/in/giansandoval/
- Web: https://giansandoval.com

**Gian Sandoval — Arquitecto Mobile**
