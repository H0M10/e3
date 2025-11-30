# Paquexpress - Sistema de Entregas

![Flutter](https://img.shields.io/badge/Flutter-3.9+-blue.svg)
![FastAPI](https://img.shields.io/badge/FastAPI-0.104+-green.svg)
![MySQL](https://img.shields.io/badge/MySQL-8.0+-orange.svg)

Aplicación móvil para agentes de entrega de **Paquexpress S.A. de C.V.**, desarrollada con Flutter y FastAPI.

## 📋 Descripción

Sistema integral para la gestión de entregas de paquetes que permite:
- ✅ Seleccionar paquetes desde una lista de entregas asignadas
- 📷 Capturar fotografía como evidencia de entrega
- 📍 Obtener ubicación GPS del dispositivo al momento de la entrega
- 🗺️ Visualizar dirección en mapa interactivo
- 🔐 Inicio de sesión seguro con encriptación de contraseñas
- 📱 Interfaz móvil intuitiva y responsive

## 🏗️ Arquitectura del Proyecto

```
e3/
├── backend/                    # API REST con FastAPI
│   ├── app/
│   │   ├── routers/           # Endpoints de la API
│   │   ├── models.py          # Modelos SQLAlchemy
│   │   ├── schemas.py         # Esquemas Pydantic
│   │   ├── security.py        # Autenticación JWT
│   │   └── database.py        # Configuración BD
│   ├── main.py                # Entrada de la API
│   ├── requirements.txt       # Dependencias Python
│   └── .env                   # Variables de entorno
│
├── database/
│   └── paquexpress_db.sql     # Script de creación de BD
│
├── lib/                       # Aplicación Flutter
│   ├── config/               # Configuración
│   ├── models/               # Modelos de datos
│   ├── providers/            # Estado con Provider
│   ├── screens/              # Pantallas de la app
│   ├── services/             # Servicios (API, GPS)
│   └── main.dart             # Entrada de la app
│
└── .github/workflows/         # CI/CD con GitHub Actions
```

## 🚀 Instalación

### Requisitos Previos

- Python 3.8+
- Flutter 3.9+
- MySQL 8.0+
- Git

### 1. Clonar el Repositorio

```bash
git clone https://github.com/tu-usuario/paquexpress-e3.git
cd paquexpress-e3
```

### 2. Configurar Base de Datos

```bash
# Conectar a MySQL
mysql -u root -p

# Ejecutar el script SQL
source database/paquexpress_db.sql
```

### 3. Configurar Backend (FastAPI)

```bash
cd backend

# Crear entorno virtual
python -m venv venv

# Activar entorno (Windows)
venv\Scripts\activate

# Activar entorno (Linux/Mac)
source venv/bin/activate

# Instalar dependencias
pip install -r requirements.txt

# Configurar variables de entorno
# Editar .env con tu configuración de BD

# Ejecutar servidor
python main.py
# O con uvicorn
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

La API estará disponible en: http://localhost:8000
Documentación Swagger: http://localhost:8000/docs

### 4. Configurar Flutter

```bash
# Desde la raíz del proyecto
flutter pub get

# Ejecutar la aplicación
flutter run

# Para web
flutter run -d chrome

# Para Android
flutter run -d android
```

## 🔐 Credenciales de Prueba

| Usuario | Contraseña |
|---------|------------|
| agente1 | 123456 |
| agente2 | 123456 |
| agente3 | 123456 |

## 📱 Funcionalidades

### Autenticación
- Login seguro con JWT
- Encriptación de contraseñas con bcrypt
- Manejo de sesiones persistentes
- Logout con invalidación de token

### Gestión de Paquetes
- Lista de paquetes asignados
- Filtro por estado (pendiente, en ruta)
- Detalle completo del paquete
- Iniciar ruta de entrega

### Registro de Entrega
- Captura de foto como evidencia
- Obtención automática de GPS
- Registro de quien recibe
- Notas adicionales
- Estados: exitosa/fallida

### Mapas
- Visualización de ubicación destino
- Múltiples estilos de mapa
- Marcador de punto de entrega

## 🛡️ Seguridad Implementada

1. **Encriptación de Contraseñas**: bcrypt con salt
2. **Tokens JWT**: Expiración configurable
3. **Validación de Sesiones**: Verificación en cada petición
4. **CORS Configurado**: Control de orígenes permitidos
5. **Validación de Datos**: Pydantic schemas

## 📡 Endpoints de la API

### Autenticación
- `POST /api/auth/login` - Iniciar sesión
- `POST /api/auth/logout` - Cerrar sesión
- `GET /api/auth/me` - Información del usuario
- `POST /api/auth/validate-token` - Validar token

### Paquetes
- `GET /api/paquetes/mis-paquetes` - Listar paquetes asignados
- `GET /api/paquetes/{id}` - Detalle de paquete
- `POST /api/paquetes/{id}/iniciar-ruta` - Iniciar ruta

### Entregas
- `POST /api/entregas/registrar` - Registrar entrega
- `GET /api/entregas/mis-entregas` - Historial de entregas

## 📊 Modelo de Datos

### Tablas Principales
- **agentes**: Información de agentes de entrega
- **paquetes**: Datos de paquetes a entregar
- **entregas**: Registro de entregas con evidencia
- **sesiones**: Control de sesiones activas
- **historial_paquetes**: Log de cambios de estado

## 🌐 Despliegue en GitHub Pages (Flutter Web)

El proyecto incluye un workflow de GitHub Actions que automáticamente:
1. Compila la aplicación Flutter para web
2. Despliega en GitHub Pages

Para activarlo:
1. En tu repositorio de GitHub, ve a Settings > Pages
2. Selecciona "GitHub Actions" como source
3. Haz push a la rama main

Acceso: `https://tu-usuario.github.io/e3/`

> ⚠️ **Nota**: La versión web tiene limitaciones con cámara/GPS. Para funcionalidad completa usa Android/iOS.

## 🧪 Testing

```bash
# Tests de Flutter
flutter test

# Tests de API (con pytest)
cd backend
pytest
```

## 📝 Licencia

Proyecto académico - Evaluación Unidad 3

---

Desarrollado para **Paquexpress S.A. de C.V.**
