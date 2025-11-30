# 🚀 PROMPT COMPLETO PARA GENERAR EL PROYECTO PAQUEXPRESS

## Instrucciones de Uso
Copia todo el contenido de la sección "PROMPT" y pégalo en ChatGPT, Claude, o cualquier IA para generar el proyecto completo.

---

## PROMPT

```
Desarrolla una aplicación móvil completa para gestión de entregas de paquetes llamada "Paquexpress" con las siguientes especificaciones:

## TECNOLOGÍAS REQUERIDAS:
- Frontend: Flutter 3.5+ con Dart
- Backend: FastAPI (Python 3.10+)
- Base de datos: MySQL 8.0
- Autenticación: JWT con bcrypt para encriptación
- Mapas: flutter_map con OpenStreetMap (gratuito, sin API key)
- Rutas reales: OSRM (Open Source Routing Machine) para trazar rutas por calles reales
- GPS: geolocator para ubicación del dispositivo
- Cámara: image_picker para captura de fotos
- Navegación externa: url_launcher para abrir Google Maps/Waze

## ESTRUCTURA DEL PROYECTO:

### 1. BASE DE DATOS MYSQL - Crear estas tablas:

**Tabla `agentes`:**
- id (INT, PK, AUTO_INCREMENT)
- username (VARCHAR 50, UNIQUE, NOT NULL)
- password_hash (VARCHAR 255, NOT NULL) -- bcrypt hash
- email (VARCHAR 100, UNIQUE)
- nombre_completo (VARCHAR 100, NOT NULL)
- telefono (VARCHAR 20)
- activo (BOOLEAN, DEFAULT TRUE)
- fecha_registro (DATETIME, DEFAULT NOW)
- ultimo_acceso (DATETIME)

**Tabla `sesiones`:**
- id (INT, PK, AUTO_INCREMENT)
- agente_id (INT, FK -> agentes.id)
- token (TEXT, NOT NULL)
- dispositivo (VARCHAR 255)
- ip_address (VARCHAR 45)
- fecha_creacion (DATETIME, DEFAULT NOW)
- fecha_expiracion (DATETIME, NOT NULL)
- activa (BOOLEAN, DEFAULT TRUE)

**Tabla `paquetes`:**
- id (INT, PK, AUTO_INCREMENT)
- codigo_paquete (VARCHAR 20, UNIQUE, NOT NULL) -- ej: PKG-2024-001
- agente_id (INT, FK -> agentes.id)
- destinatario_nombre (VARCHAR 100, NOT NULL)
- destinatario_telefono (VARCHAR 20)
- direccion_calle (VARCHAR 200, NOT NULL)
- direccion_numero (VARCHAR 20)
- direccion_colonia (VARCHAR 100)
- direccion_ciudad (VARCHAR 100)
- direccion_cp (VARCHAR 10)
- direccion_referencias (TEXT)
- destino_latitud (DECIMAL 10,8) -- coordenadas GPS del destino
- destino_longitud (DECIMAL 11,8)
- estado (ENUM: 'pendiente', 'en_ruta', 'entregado', 'no_entregado', DEFAULT 'pendiente')
- fecha_asignacion (DATETIME)
- fecha_entrega (DATETIME)
- notas (TEXT)
- created_at (DATETIME, DEFAULT NOW)
- updated_at (DATETIME, ON UPDATE NOW)

**Tabla `entregas`:**
- id (INT, PK, AUTO_INCREMENT)
- paquete_id (INT, FK -> paquetes.id, UNIQUE)
- agente_id (INT, FK -> agentes.id)
- latitud_entrega (DECIMAL 10,8, NOT NULL) -- GPS donde se entregó
- longitud_entrega (DECIMAL 11,8, NOT NULL)
- precision_gps (DECIMAL 10,2) -- precisión en metros
- foto_evidencia (LONGTEXT) -- Base64 de la foto
- recibio_nombre (VARCHAR 100) -- quién recibió
- estado_entrega (ENUM: 'exitosa', 'fallida', 'parcial')
- motivo_fallo (TEXT) -- si no se entregó, por qué
- notas (TEXT)
- fecha_registro (DATETIME, DEFAULT NOW)

-- Insertar agente de prueba con contraseña "123456" hasheada con bcrypt:
INSERT INTO agentes (username, password_hash, email, nombre_completo) VALUES 
('agente1', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.VTtYr1rHvCgK6G', 'agente1@paquexpress.com', 'Juan Pérez García');

-- Insertar paquetes de prueba con coordenadas reales de México:
INSERT INTO paquetes (codigo_paquete, agente_id, destinatario_nombre, destinatario_telefono, direccion_calle, direccion_numero, direccion_colonia, direccion_ciudad, direccion_cp, destino_latitud, destino_longitud, estado) VALUES
('PKG-2024-001', 1, 'María González', '5551234567', 'Av. Reforma', '222', 'Juárez', 'CDMX', '06600', 19.4326, -99.1332, 'pendiente'),
('PKG-2024-002', 1, 'Carlos López', '5559876543', 'Calle Madero', '50', 'Centro', 'CDMX', '06000', 19.4328, -99.1410, 'pendiente'),
('PKG-2024-003', 1, 'Ana Martínez', '5555555555', 'Insurgentes Sur', '1602', 'Crédito Constructor', 'CDMX', '03940', 19.3712, -99.1707, 'en_ruta');


### 2. BACKEND FASTAPI - Estructura de carpetas:

backend/
├── app/
│   ├── __init__.py
│   ├── main.py              # App FastAPI con CORS
│   ├── database.py          # Conexión MySQL con SQLAlchemy
│   ├── models.py            # Modelos ORM (Agente, Sesion, Paquete, Entrega)
│   ├── schemas.py           # Schemas Pydantic para validación
│   ├── security.py          # JWT + bcrypt + validación de sesiones
│   └── routers/
│       ├── __init__.py
│       ├── auth.py          # /login, /logout, /me, /validate-token
│       └── paquetes.py      # CRUD paquetes, /iniciar-ruta, /registrar-entrega
├── requirements.txt
├── .env                     # Variables de entorno
└── .env.example

**Endpoints requeridos:**
- POST /api/auth/login - Retorna JWT token
- POST /api/auth/logout - Invalida sesión
- GET /api/auth/me - Info del usuario actual
- POST /api/auth/validate-token - Verifica si token es válido
- GET /api/paquetes/mis-paquetes - Lista paquetes del agente (filtrable por estado)
- GET /api/paquetes/{id} - Detalle de un paquete
- POST /api/paquetes/{id}/iniciar-ruta - Cambia estado a "en_ruta"
- POST /api/paquetes/{id}/registrar-entrega - Guarda foto, GPS, marca como entregado
- GET /api/paquetes/historial - Paquetes ya entregados

**Seguridad:**
- Todas las rutas excepto /login requieren token Bearer
- Al hacer login, invalidar sesiones anteriores del agente
- Guardar sesión en BD con IP, dispositivo, fecha expiración
- Validar en cada request que el token existe y está activo en BD
- Tokens expiran en 8 horas (480 minutos)


### 3. FLUTTER APP - Estructura de carpetas:

lib/
├── main.dart
├── config/
│   ├── api_config.dart      # URL del backend, timeouts
│   └── theme.dart           # Colores y estilos de la app
├── models/
│   ├── usuario.dart
│   ├── paquete.dart
│   └── entrega.dart
├── providers/
│   ├── auth_provider.dart   # Manejo de sesión con ChangeNotifier
│   └── paquetes_provider.dart
├── services/
│   ├── api_service.dart     # Llamadas HTTP al backend
│   ├── location_service.dart # GPS con geolocator
│   ├── camera_service.dart  # Cámara con image_picker
│   └── route_service.dart   # Rutas reales con OSRM
└── screens/
    ├── splash_screen.dart   # Pantalla inicial, verifica sesión
    ├── login_screen.dart    # Formulario de login
    ├── home_screen.dart     # Lista de paquetes con 2 tabs: "EN ENTREGA" y "PENDIENTES"
    ├── paquete_detail_screen.dart  # Detalle + botones de acción
    ├── map_screen.dart      # Mapa con ruta real por calles
    ├── camera_screen.dart   # Captura de foto
    ├── entrega_screen.dart  # Formulario de confirmación de entrega
    └── historial_screen.dart # Entregas completadas

**Dependencias pubspec.yaml:**
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.1
  http: ^1.1.2
  shared_preferences: ^2.2.2
  geolocator: ^10.1.0
  image_picker: ^1.0.7
  flutter_map: ^6.1.0
  latlong2: ^0.9.0
  url_launcher: ^6.2.4
  intl: ^0.18.1


### 4. SERVICIO DE RUTAS REALES (OSRM):

Crear route_service.dart que:
- Llame a la API gratuita: https://router.project-osrm.org/route/v1/driving/{lon1},{lat1};{lon2},{lat2}?overview=full&geometries=geojson
- Parsee la respuesta para extraer:
  - Lista de coordenadas (geometry.coordinates) para dibujar polyline
  - Distancia total (routes[0].distance)
  - Duración estimada (routes[0].duration)
  - Instrucciones de navegación (routes[0].legs[0].steps)
- NO requiere API key, es completamente gratis


### 5. PANTALLAS CLAVE:

**HomeScreen:**
- AppBar con nombre de app y botón logout
- TabBar con 2 tabs: "EN ENTREGA" (paquetes en_ruta) y "PENDIENTES"
- Cada tab muestra lista de tarjetas con:
  - Código del paquete
  - Nombre destinatario
  - Dirección
  - Botón "INICIAR RUTA" (si pendiente) o "VER RUTA" (si en_ruta)
- Pull-to-refresh para actualizar lista

**MapScreen:**
- Recibe coordenadas del destino
- Obtiene ubicación GPS actual del agente
- Llama a OSRM para obtener ruta real por calles
- Dibuja polyline azul siguiendo las calles (no línea recta)
- Muestra marcadores: "Tú" (ubicación actual) y "Destino"
- Panel superior con: nombre destinatario, dirección, distancia y tiempo estimado
- Botón "INICIAR NAVEGACIÓN GPS" que abre Google Maps o Waze
- Selector de estilo de mapa: Calles, Satélite, Oscuro

**EntregaScreen:**
- Formulario con:
  - Nombre de quien recibe (opcional)
  - Notas adicionales (opcional)
  - Vista previa de la foto capturada
  - Ubicación GPS actual (automática)
- Botón "PAQUETE ENTREGADO" que:
  - Envía foto en Base64
  - Envía coordenadas GPS
  - Marca paquete como entregado en BD

**CameraScreen:**
- Vista previa de cámara
- Botón para capturar foto
- Opción de reintentar o confirmar


### 6. FLUJO PRINCIPAL:

1. Splash → Verifica si hay sesión guardada → Si válida, va a Home; si no, a Login
2. Login → Envía credenciales → Recibe JWT → Guarda en SharedPreferences → Va a Home
3. Home → Muestra lista de paquetes asignados al agente
4. Tap en paquete → PaqueteDetail → Muestra info completa
5. Tap "INICIAR RUTA" → Cambia estado a en_ruta → Abre MapScreen
6. MapScreen → Muestra ruta real por calles → Botón navegar abre GPS externo
7. Tap "REGISTRAR ENTREGA" → Abre CameraScreen → Captura foto
8. Continúa a EntregaScreen → Confirma datos → Tap "PAQUETE ENTREGADO"
9. Backend guarda todo → Paquete pasa a "entregado" → Vuelve a Home


### 7. ARCHIVOS ADICIONALES:

**README.md completo con:**
- Descripción del proyecto
- Tecnologías utilizadas
- Requisitos previos
- Instrucciones de instalación del backend
- Instrucciones de instalación del frontend
- Credenciales de prueba
- Capturas de pantalla
- Estructura del proyecto
- Endpoints de la API

**database/init.sql:**
- Script completo de creación de BD
- Todas las tablas con sus relaciones
- Datos de prueba (agentes, paquetes)

**.gitignore apropiado para Flutter + Python**

**.env.example con todas las variables necesarias**


### 8. CONSIDERACIONES DE SEGURIDAD:

- Contraseñas hasheadas con bcrypt (12 rounds)
- JWT con expiración de 8 horas
- Validación de sesión activa en BD en cada request
- Una sola sesión activa por agente
- CORS configurado correctamente
- Variables sensibles en .env (no en código)
- Manejo de errores sin exponer información sensible


### 9. REQUERIMIENTOS CUMPLIDOS (según rúbrica):

✅ Selección de paquete desde lista con ID único y dirección
✅ Captura de fotografía como evidencia
✅ Obtención de GPS al momento de entrega
✅ Botón "Paquete entregado" que guarda en BD
✅ Login seguro con validación de credenciales
✅ Encriptación de contraseñas (bcrypt)
✅ Manejo seguro de sesiones (JWT + BD)
✅ Mapa interactivo con ruta real por calles
✅ Integración completa con API
✅ Base de datos MySQL funcional


Genera todo el código completo, funcional y bien documentado. Incluye comentarios explicativos en español.
```

---

# 📋 NOTAS IMPORTANTES PARA INSTALACIÓN

## Credenciales de Prueba
- **Usuario:** agente1
- **Contraseña:** 123456

## Ejecutar Backend (FastAPI)
```bash
cd backend
python -m venv venv
venv\Scripts\activate  # Windows
# source venv/bin/activate  # Mac/Linux
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## Ejecutar Frontend (Flutter)
```bash
flutter pub get
flutter run
```

## Configurar IP del Backend
Editar `lib/config/api_config.dart` y cambiar la IP según tu red local:
```dart
static const String baseUrl = 'http://TU_IP_LOCAL:8000/api';
```

## OSRM (Rutas por Calles)
- Es **GRATIS** y no requiere API key
- Funciona automáticamente
- Traza rutas reales siguiendo calles, no líneas rectas

---

# 📊 REQUERIMIENTOS DE LA RÚBRICA CUMPLIDOS

| Criterio | Puntos | Estado |
|----------|--------|--------|
| Selección de paquete, foto, GPS y almacenamiento | 2 | ✅ |
| Validación de sesión, autenticación, BD funcional | 2 | ✅ |
| Seguridad: encriptación, control acceso, errores | 2 | ✅ |
| Mapa con dirección, integración API, despliegue | 1 | ✅ |
| **TOTAL** | **7** | ✅ |

---

# 🛠️ TECNOLOGÍAS UTILIZADAS

## Frontend (Flutter)
| Librería | Versión | Uso |
|----------|---------|-----|
| provider | 6.1.1 | Estado global |
| http | 1.1.2 | Llamadas API |
| shared_preferences | 2.2.2 | Almacenamiento local |
| geolocator | 10.1.0 | GPS |
| image_picker | 1.0.7 | Cámara |
| flutter_map | 6.1.0 | Mapas |
| latlong2 | 0.9.0 | Coordenadas |
| url_launcher | 6.2.4 | Abrir apps externas |

## Backend (Python)
| Librería | Uso |
|----------|-----|
| FastAPI | Framework web |
| SQLAlchemy | ORM para MySQL |
| PyMySQL | Driver MySQL |
| python-jose | JWT tokens |
| bcrypt | Hash de contraseñas |
| python-dotenv | Variables de entorno |
| uvicorn | Servidor ASGI |

## Base de Datos
- MySQL 8.0
- 4 tablas: agentes, sesiones, paquetes, entregas

## APIs Externas
- OSRM (Open Source Routing Machine) - Rutas gratuitas

---

**Autor:** Generado con GitHub Copilot
**Fecha:** Noviembre 2025
**Versión:** 1.0
