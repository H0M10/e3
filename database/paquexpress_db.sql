-- =====================================================
-- BASE DE DATOS: PAQUEXPRESS S.A. de C.V.
-- Sistema de Gestión de Entregas de Paquetes
-- =====================================================
-- Autor: Sistema de desarrollo
-- Fecha: 2024
-- Descripción: Script de creación de base de datos para
-- la aplicación móvil de entregas Paquexpress
-- =====================================================

-- Crear la base de datos
DROP DATABASE IF EXISTS paquexpress_db;
CREATE DATABASE paquexpress_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE paquexpress_db;

-- =====================================================
-- TABLA: agentes
-- Descripción: Almacena información de los agentes de entrega
-- =====================================================
CREATE TABLE agentes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE COMMENT 'Nombre de usuario único para login',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT 'Correo electrónico del agente',
    password_hash VARCHAR(255) NOT NULL COMMENT 'Contraseña encriptada con bcrypt',
    nombre_completo VARCHAR(150) NOT NULL COMMENT 'Nombre completo del agente',
    telefono VARCHAR(20) NULL COMMENT 'Teléfono de contacto',
    activo BOOLEAN DEFAULT TRUE COMMENT 'Indica si el agente está activo',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro del agente',
    ultimo_acceso TIMESTAMP NULL COMMENT 'Último acceso al sistema',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_activo (activo)
) ENGINE=InnoDB COMMENT='Tabla de agentes de entrega';

-- =====================================================
-- TABLA: sesiones
-- Descripción: Manejo seguro de sesiones de usuario
-- =====================================================
CREATE TABLE sesiones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    agente_id INT NOT NULL COMMENT 'ID del agente asociado',
    token VARCHAR(500) NOT NULL UNIQUE COMMENT 'Token JWT de sesión',
    dispositivo VARCHAR(255) NULL COMMENT 'Información del dispositivo',
    ip_address VARCHAR(45) NULL COMMENT 'Dirección IP de la sesión',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de creación de la sesión',
    fecha_expiracion TIMESTAMP NOT NULL COMMENT 'Fecha de expiración del token',
    activa BOOLEAN DEFAULT TRUE COMMENT 'Indica si la sesión está activa',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (agente_id) REFERENCES agentes(id) ON DELETE CASCADE,
    INDEX idx_token (token(255)),
    INDEX idx_agente (agente_id),
    INDEX idx_activa (activa)
) ENGINE=InnoDB COMMENT='Tabla de sesiones de usuario';

-- =====================================================
-- TABLA: paquetes
-- Descripción: Almacena información de los paquetes a entregar
-- =====================================================
CREATE TABLE paquetes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_paquete VARCHAR(50) NOT NULL UNIQUE COMMENT 'Código único identificador del paquete',
    descripcion VARCHAR(255) NULL COMMENT 'Descripción del contenido',
    peso_kg DECIMAL(10,2) NULL COMMENT 'Peso del paquete en kilogramos',
    
    -- Información del destinatario
    destinatario_nombre VARCHAR(150) NOT NULL COMMENT 'Nombre del destinatario',
    destinatario_telefono VARCHAR(20) NULL COMMENT 'Teléfono del destinatario',
    
    -- Dirección de entrega
    direccion_calle VARCHAR(255) NOT NULL COMMENT 'Calle y número',
    direccion_colonia VARCHAR(100) NULL COMMENT 'Colonia o barrio',
    direccion_ciudad VARCHAR(100) NOT NULL COMMENT 'Ciudad',
    direccion_estado VARCHAR(100) NOT NULL COMMENT 'Estado o provincia',
    direccion_cp VARCHAR(10) NULL COMMENT 'Código postal',
    direccion_referencias VARCHAR(255) NULL COMMENT 'Referencias adicionales',
    
    -- Coordenadas de destino (para el mapa)
    latitud_destino DECIMAL(10,8) NULL COMMENT 'Latitud de la dirección de destino',
    longitud_destino DECIMAL(11,8) NULL COMMENT 'Longitud de la dirección de destino',
    
    -- Estado del paquete
    estado ENUM('pendiente', 'en_ruta', 'entregado', 'no_entregado', 'devuelto') 
           DEFAULT 'pendiente' COMMENT 'Estado actual del paquete',
    
    -- Asignación
    agente_asignado_id INT NULL COMMENT 'Agente asignado para la entrega',
    fecha_asignacion TIMESTAMP NULL COMMENT 'Fecha de asignación al agente',
    
    -- Fechas
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de registro del paquete',
    fecha_entrega_estimada DATE NULL COMMENT 'Fecha estimada de entrega',
    
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (agente_asignado_id) REFERENCES agentes(id) ON DELETE SET NULL,
    INDEX idx_codigo (codigo_paquete),
    INDEX idx_estado (estado),
    INDEX idx_agente (agente_asignado_id),
    INDEX idx_fecha_estimada (fecha_entrega_estimada)
) ENGINE=InnoDB COMMENT='Tabla de paquetes para entrega';

-- =====================================================
-- TABLA: entregas
-- Descripción: Registro de entregas realizadas con evidencia
-- =====================================================
CREATE TABLE entregas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    paquete_id INT NOT NULL COMMENT 'ID del paquete entregado',
    agente_id INT NOT NULL COMMENT 'ID del agente que realizó la entrega',
    
    -- Ubicación GPS de la entrega
    latitud_entrega DECIMAL(10,8) NOT NULL COMMENT 'Latitud GPS al momento de la entrega',
    longitud_entrega DECIMAL(11,8) NOT NULL COMMENT 'Longitud GPS al momento de la entrega',
    precision_gps DECIMAL(10,2) NULL COMMENT 'Precisión del GPS en metros',
    
    -- Evidencia fotográfica
    foto_evidencia_url VARCHAR(500) NULL COMMENT 'URL de la foto de evidencia',
    foto_evidencia_base64 LONGTEXT NULL COMMENT 'Foto en formato Base64 (alternativa)',
    
    -- Información adicional
    notas VARCHAR(500) NULL COMMENT 'Notas adicionales del agente',
    recibio_nombre VARCHAR(150) NULL COMMENT 'Nombre de quien recibió',
    
    -- Estado de la entrega
    estado_entrega ENUM('exitosa', 'fallida', 'parcial') DEFAULT 'exitosa' 
                   COMMENT 'Estado de la entrega',
    motivo_fallo VARCHAR(255) NULL COMMENT 'Motivo si la entrega falló',
    
    -- Timestamps
    fecha_entrega TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha y hora de la entrega',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (paquete_id) REFERENCES paquetes(id) ON DELETE CASCADE,
    FOREIGN KEY (agente_id) REFERENCES agentes(id) ON DELETE CASCADE,
    INDEX idx_paquete (paquete_id),
    INDEX idx_agente (agente_id),
    INDEX idx_fecha (fecha_entrega),
    INDEX idx_estado (estado_entrega)
) ENGINE=InnoDB COMMENT='Tabla de registros de entregas';

-- =====================================================
-- TABLA: historial_paquetes
-- Descripción: Registro de cambios de estado de paquetes
-- =====================================================
CREATE TABLE historial_paquetes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    paquete_id INT NOT NULL COMMENT 'ID del paquete',
    estado_anterior VARCHAR(50) NULL COMMENT 'Estado anterior',
    estado_nuevo VARCHAR(50) NOT NULL COMMENT 'Estado nuevo',
    agente_id INT NULL COMMENT 'Agente que realizó el cambio',
    comentario VARCHAR(255) NULL COMMENT 'Comentario del cambio',
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha del cambio',
    
    FOREIGN KEY (paquete_id) REFERENCES paquetes(id) ON DELETE CASCADE,
    FOREIGN KEY (agente_id) REFERENCES agentes(id) ON DELETE SET NULL,
    INDEX idx_paquete (paquete_id),
    INDEX idx_fecha (fecha_cambio)
) ENGINE=InnoDB COMMENT='Historial de cambios de estado de paquetes';

-- =====================================================
-- DATOS DE PRUEBA
-- =====================================================

-- Insertar agentes de prueba (contraseña: 123456 encriptada con bcrypt)
INSERT INTO agentes (username, email, password_hash, nombre_completo, telefono) VALUES
('agente1', 'agente1@paquexpress.com', '$2b$12$BefEt7FOe/BcYxMwcvajp.22yspsrEvARvNqZA2AHXp9UiU6Lm1na', 'Juan Pérez García', '5551234567'),
('agente2', 'agente2@paquexpress.com', '$2b$12$BefEt7FOe/BcYxMwcvajp.22yspsrEvARvNqZA2AHXp9UiU6Lm1na', 'María López Hernández', '5559876543'),
('agente3', 'agente3@paquexpress.com', '$2b$12$BefEt7FOe/BcYxMwcvajp.22yspsrEvARvNqZA2AHXp9UiU6Lm1na', 'Carlos Rodríguez Martínez', '5555555555');

-- Insertar paquetes de prueba
INSERT INTO paquetes (
    codigo_paquete, descripcion, peso_kg, 
    destinatario_nombre, destinatario_telefono,
    direccion_calle, direccion_colonia, direccion_ciudad, direccion_estado, direccion_cp, direccion_referencias,
    latitud_destino, longitud_destino,
    estado, agente_asignado_id, fecha_asignacion, fecha_entrega_estimada
) VALUES
-- Paquetes asignados al agente 1
('PKX-2024-001', 'Electrónicos - Laptop', 2.50, 
 'Roberto Sánchez', '5551112233',
 'Av. Insurgentes Sur 1234', 'Del Valle', 'Ciudad de México', 'CDMX', '03100', 'Edificio azul, piso 3',
 19.3910, -99.1780,
 'pendiente', 1, NOW(), CURDATE()),

('PKX-2024-002', 'Ropa y accesorios', 1.20,
 'Ana Martínez', '5554445566',
 'Calle Durango 45', 'Roma Norte', 'Ciudad de México', 'CDMX', '06700', 'Casa con portón negro',
 19.4195, -99.1628,
 'pendiente', 1, NOW(), CURDATE()),

('PKX-2024-003', 'Libros y documentos', 0.80,
 'Luis Hernández', '5557778899',
 'Av. Revolución 567', 'Mixcoac', 'Ciudad de México', 'CDMX', '03910', 'Local 5, plaza comercial',
 19.3756, -99.1834,
 'en_ruta', 1, NOW(), CURDATE()),

-- Paquetes asignados al agente 2
('PKX-2024-004', 'Medicamentos', 0.30,
 'Carmen García', '5552223344',
 'Calle Génova 30', 'Juárez', 'Ciudad de México', 'CDMX', '06600', 'Departamento 401',
 19.4267, -99.1638,
 'pendiente', 2, NOW(), CURDATE()),

('PKX-2024-005', 'Artículos deportivos', 3.00,
 'Pedro López', '5558889900',
 'Av. Universidad 1500', 'Copilco', 'Ciudad de México', 'CDMX', '04360', 'Cerca de estación metro',
 19.3336, -99.1847,
 'pendiente', 2, NOW(), CURDATE()),

-- Paquetes sin asignar
('PKX-2024-006', 'Cosméticos', 0.50,
 'Laura Ramírez', '5553334455',
 'Calle Ámsterdam 200', 'Hipódromo', 'Ciudad de México', 'CDMX', '06100', 'Edificio con jardín frontal',
 19.4112, -99.1723,
 'pendiente', NULL, NULL, DATE_ADD(CURDATE(), INTERVAL 1 DAY)),

('PKX-2024-007', 'Joyería', 0.10,
 'Miguel Torres', '5556667788',
 'Paseo de la Reforma 222', 'Cuauhtémoc', 'Ciudad de México', 'CDMX', '06600', 'Torre de oficinas, piso 15',
 19.4350, -99.1520,
 'pendiente', NULL, NULL, DATE_ADD(CURDATE(), INTERVAL 2 DAY));

-- =====================================================
-- VISTAS ÚTILES
-- =====================================================

-- Vista de paquetes con información completa
CREATE VIEW v_paquetes_completos AS
SELECT 
    p.id,
    p.codigo_paquete,
    p.descripcion,
    p.peso_kg,
    p.destinatario_nombre,
    p.destinatario_telefono,
    CONCAT(p.direccion_calle, ', ', COALESCE(p.direccion_colonia, ''), ', ', p.direccion_ciudad, ', ', p.direccion_estado) AS direccion_completa,
    p.direccion_calle,
    p.direccion_colonia,
    p.direccion_ciudad,
    p.direccion_estado,
    p.direccion_cp,
    p.direccion_referencias,
    p.latitud_destino,
    p.longitud_destino,
    p.estado,
    p.agente_asignado_id,
    a.nombre_completo AS agente_nombre,
    p.fecha_asignacion,
    p.fecha_entrega_estimada,
    p.fecha_registro
FROM paquetes p
LEFT JOIN agentes a ON p.agente_asignado_id = a.id;

-- Vista de entregas con información completa
CREATE VIEW v_entregas_completas AS
SELECT 
    e.id,
    e.paquete_id,
    p.codigo_paquete,
    p.destinatario_nombre,
    e.agente_id,
    a.nombre_completo AS agente_nombre,
    e.latitud_entrega,
    e.longitud_entrega,
    e.precision_gps,
    e.foto_evidencia_url,
    e.notas,
    e.recibio_nombre,
    e.estado_entrega,
    e.motivo_fallo,
    e.fecha_entrega
FROM entregas e
INNER JOIN paquetes p ON e.paquete_id = p.id
INNER JOIN agentes a ON e.agente_id = a.id;

-- Vista de paquetes pendientes por agente
CREATE VIEW v_paquetes_pendientes_agente AS
SELECT 
    a.id AS agente_id,
    a.nombre_completo AS agente_nombre,
    COUNT(p.id) AS total_pendientes,
    COUNT(CASE WHEN p.estado = 'en_ruta' THEN 1 END) AS en_ruta,
    COUNT(CASE WHEN p.estado = 'pendiente' THEN 1 END) AS sin_iniciar
FROM agentes a
LEFT JOIN paquetes p ON a.id = p.agente_asignado_id AND p.estado IN ('pendiente', 'en_ruta')
WHERE a.activo = TRUE
GROUP BY a.id, a.nombre_completo;

-- =====================================================
-- PROCEDIMIENTOS ALMACENADOS
-- =====================================================

DELIMITER //

-- Procedimiento para registrar una entrega
CREATE PROCEDURE sp_registrar_entrega(
    IN p_paquete_id INT,
    IN p_agente_id INT,
    IN p_latitud DECIMAL(10,8),
    IN p_longitud DECIMAL(11,8),
    IN p_precision_gps DECIMAL(10,2),
    IN p_foto_url VARCHAR(500),
    IN p_notas VARCHAR(500),
    IN p_recibio_nombre VARCHAR(150),
    IN p_estado_entrega VARCHAR(20),
    IN p_motivo_fallo VARCHAR(255)
)
BEGIN
    DECLARE v_estado_anterior VARCHAR(50);
    
    -- Obtener estado anterior del paquete
    SELECT estado INTO v_estado_anterior FROM paquetes WHERE id = p_paquete_id;
    
    -- Insertar registro de entrega
    INSERT INTO entregas (
        paquete_id, agente_id, latitud_entrega, longitud_entrega, precision_gps,
        foto_evidencia_url, notas, recibio_nombre, estado_entrega, motivo_fallo
    ) VALUES (
        p_paquete_id, p_agente_id, p_latitud, p_longitud, p_precision_gps,
        p_foto_url, p_notas, p_recibio_nombre, p_estado_entrega, p_motivo_fallo
    );
    
    -- Actualizar estado del paquete
    UPDATE paquetes 
    SET estado = CASE 
        WHEN p_estado_entrega = 'exitosa' THEN 'entregado'
        WHEN p_estado_entrega = 'fallida' THEN 'no_entregado'
        ELSE estado
    END
    WHERE id = p_paquete_id;
    
    -- Registrar en historial
    INSERT INTO historial_paquetes (paquete_id, estado_anterior, estado_nuevo, agente_id, comentario)
    VALUES (p_paquete_id, v_estado_anterior, 
            CASE WHEN p_estado_entrega = 'exitosa' THEN 'entregado' ELSE 'no_entregado' END,
            p_agente_id, p_notas);
    
    SELECT LAST_INSERT_ID() AS entrega_id;
END //

DELIMITER ;

-- =====================================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =====================================================

-- Índice compuesto para búsquedas frecuentes
CREATE INDEX idx_paquetes_agente_estado ON paquetes(agente_asignado_id, estado);
CREATE INDEX idx_paquetes_fecha_estado ON paquetes(fecha_entrega_estimada, estado);

-- =====================================================
-- MENSAJE DE ÉXITO
-- =====================================================
SELECT 'Base de datos PAQUEXPRESS creada exitosamente!' AS mensaje;
SELECT CONCAT('Agentes creados: ', (SELECT COUNT(*) FROM agentes)) AS info;
SELECT CONCAT('Paquetes creados: ', (SELECT COUNT(*) FROM paquetes)) AS info;
