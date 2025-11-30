# 📊 Diagramas UML - Proyecto Paquexpress

Este directorio contiene todos los diagramas UML del proyecto en formato PlantUML.

## 📁 Archivos Incluidos

| Archivo | Descripción |
|---------|-------------|
| `diagrama_clases_flutter.puml` | Clases de la aplicación Flutter (Models, Providers, Services, Screens) |
| `diagrama_clases_backend.puml` | Clases del backend FastAPI (Models ORM, Schemas, Routers, Security) |
| `diagrama_base_datos.puml` | Modelo Entidad-Relación de la base de datos MySQL |
| `diagrama_arquitectura.puml` | Arquitectura general del sistema (capas y componentes) |
| `diagrama_secuencia_login.puml` | Secuencia del proceso de inicio de sesión |
| `diagrama_secuencia_entrega.puml` | Secuencia del proceso completo de entrega |
| `diagrama_casos_uso.puml` | Casos de uso del sistema |

## 🛠️ Cómo Generar las Imágenes

### Opción 1: PlantUML Online (Recomendado)
1. Ve a [PlantUML Web Server](https://www.plantuml.com/plantuml/uml/)
2. Copia el contenido del archivo `.puml`
3. Pégalo en el editor
4. Descarga la imagen generada (PNG, SVG, PDF)

### Opción 2: VS Code con Extensión
1. Instala la extensión "PlantUML" en VS Code
2. Abre el archivo `.puml`
3. Presiona `Alt + D` para ver preview
4. Click derecho → Export Current Diagram

### Opción 3: Línea de Comandos
```bash
# Instalar PlantUML (requiere Java)
# Windows con Chocolatey:
choco install plantuml

# Generar imagen:
plantuml diagrama_clases_flutter.puml
```

### Opción 4: PlantText.com
1. Ve a [PlantText](https://www.planttext.com/)
2. Pega el código
3. Genera y descarga

## 📋 Descripción de Cada Diagrama

### 1. Diagrama de Clases - Flutter
Muestra la estructura de la aplicación móvil:
- **Models**: Usuario, Paquete, Entrega
- **Providers**: AuthProvider, PaquetesProvider
- **Services**: ApiService, LocationService, CameraService, RouteService
- **Screens**: Todas las pantallas de la app

### 2. Diagrama de Clases - Backend
Muestra la estructura del servidor FastAPI:
- **Models ORM**: Agente, Sesion, Paquete, Entrega (SQLAlchemy)
- **Schemas**: Request/Response Pydantic
- **Routers**: AuthRouter, PaquetesRouter
- **Security**: JWT, bcrypt

### 3. Diagrama de Base de Datos (ER)
Modelo Entidad-Relación con:
- 4 tablas: agentes, sesiones, paquetes, entregas
- Relaciones y cardinalidades
- Tipos de datos y restricciones
- Notas explicativas

### 4. Diagrama de Arquitectura
Vista general del sistema:
- Capa de Presentación (Flutter)
- Capa de API (FastAPI)
- Capa de Datos (MySQL)
- Servicios Externos (OSRM, OpenStreetMap)
- Hardware del dispositivo

### 5. Diagrama de Secuencia - Login
Flujo detallado del inicio de sesión:
- Validación de credenciales
- Generación de JWT
- Almacenamiento de sesión
- Manejo de errores

### 6. Diagrama de Secuencia - Entrega
Flujo completo del proceso de entrega:
- Iniciar ruta
- Ver mapa con ruta
- Capturar foto
- Obtener GPS
- Registrar en BD

### 7. Diagrama de Casos de Uso
Todos los casos de uso del sistema:
- Autenticación
- Gestión de paquetes
- Navegación y mapas
- Registro de entregas

---

## 🎨 Ejemplo de Visualización

Para ver rápidamente un diagrama, copia este enlace y pega el contenido del archivo:

```
https://www.plantuml.com/plantuml/uml/
```

---

**Generado:** Noviembre 2025  
**Proyecto:** Paquexpress - Evaluación Unidad 3
