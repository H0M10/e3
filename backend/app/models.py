"""
Modelos SQLAlchemy para la base de datos
"""
from sqlalchemy import Column, Integer, String, Boolean, DateTime, ForeignKey, Text, DECIMAL, Enum
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from app.database import Base
import enum

class EstadoPaquete(str, enum.Enum):
    pendiente = "pendiente"
    en_ruta = "en_ruta"
    entregado = "entregado"
    no_entregado = "no_entregado"
    devuelto = "devuelto"

class EstadoEntrega(str, enum.Enum):
    exitosa = "exitosa"
    fallida = "fallida"
    parcial = "parcial"

class Agente(Base):
    __tablename__ = "agentes"
    
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, nullable=False, index=True)
    email = Column(String(100), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    nombre_completo = Column(String(150), nullable=False)
    telefono = Column(String(20), nullable=True)
    activo = Column(Boolean, default=True)
    fecha_registro = Column(DateTime, server_default=func.now())
    ultimo_acceso = Column(DateTime, nullable=True)
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    paquetes = relationship("Paquete", back_populates="agente")
    entregas = relationship("Entrega", back_populates="agente")
    sesiones = relationship("Sesion", back_populates="agente")

class Sesion(Base):
    __tablename__ = "sesiones"
    
    id = Column(Integer, primary_key=True, index=True)
    agente_id = Column(Integer, ForeignKey("agentes.id", ondelete="CASCADE"), nullable=False)
    token = Column(String(500), unique=True, nullable=False)
    dispositivo = Column(String(255), nullable=True)
    ip_address = Column(String(45), nullable=True)
    fecha_creacion = Column(DateTime, server_default=func.now())
    fecha_expiracion = Column(DateTime, nullable=False)
    activa = Column(Boolean, default=True)
    created_at = Column(DateTime, server_default=func.now())
    
    # Relaciones
    agente = relationship("Agente", back_populates="sesiones")

class Paquete(Base):
    __tablename__ = "paquetes"
    
    id = Column(Integer, primary_key=True, index=True)
    codigo_paquete = Column(String(50), unique=True, nullable=False, index=True)
    descripcion = Column(String(255), nullable=True)
    peso_kg = Column(DECIMAL(10, 2), nullable=True)
    
    # Destinatario
    destinatario_nombre = Column(String(150), nullable=False)
    destinatario_telefono = Column(String(20), nullable=True)
    
    # Dirección
    direccion_calle = Column(String(255), nullable=False)
    direccion_colonia = Column(String(100), nullable=True)
    direccion_ciudad = Column(String(100), nullable=False)
    direccion_estado = Column(String(100), nullable=False)
    direccion_cp = Column(String(10), nullable=True)
    direccion_referencias = Column(String(255), nullable=True)
    
    # Coordenadas GPS de destino
    latitud_destino = Column(DECIMAL(10, 8), nullable=True)
    longitud_destino = Column(DECIMAL(11, 8), nullable=True)
    
    # Estado
    estado = Column(String(20), default="pendiente")
    
    # Asignación
    agente_asignado_id = Column(Integer, ForeignKey("agentes.id", ondelete="SET NULL"), nullable=True)
    fecha_asignacion = Column(DateTime, nullable=True)
    fecha_entrega_estimada = Column(DateTime, nullable=True)
    
    # Timestamps
    fecha_registro = Column(DateTime, server_default=func.now())
    created_at = Column(DateTime, server_default=func.now())
    updated_at = Column(DateTime, server_default=func.now(), onupdate=func.now())
    
    # Relaciones
    agente = relationship("Agente", back_populates="paquetes")
    entregas = relationship("Entrega", back_populates="paquete")

class Entrega(Base):
    __tablename__ = "entregas"
    
    id = Column(Integer, primary_key=True, index=True)
    paquete_id = Column(Integer, ForeignKey("paquetes.id", ondelete="CASCADE"), nullable=False)
    agente_id = Column(Integer, ForeignKey("agentes.id", ondelete="CASCADE"), nullable=False)
    
    # GPS de entrega
    latitud_entrega = Column(DECIMAL(10, 8), nullable=False)
    longitud_entrega = Column(DECIMAL(11, 8), nullable=False)
    precision_gps = Column(DECIMAL(10, 2), nullable=True)
    
    # Evidencia
    foto_evidencia_url = Column(String(500), nullable=True)
    foto_evidencia_base64 = Column(Text, nullable=True)
    
    # Info adicional
    notas = Column(String(500), nullable=True)
    recibio_nombre = Column(String(150), nullable=True)
    
    # Estado
    estado_entrega = Column(String(20), default="exitosa")
    motivo_fallo = Column(String(255), nullable=True)
    
    # Timestamp
    fecha_entrega = Column(DateTime, server_default=func.now())
    created_at = Column(DateTime, server_default=func.now())
    
    # Relaciones
    paquete = relationship("Paquete", back_populates="entregas")
    agente = relationship("Agente", back_populates="entregas")

class HistorialPaquete(Base):
    __tablename__ = "historial_paquetes"
    
    id = Column(Integer, primary_key=True, index=True)
    paquete_id = Column(Integer, ForeignKey("paquetes.id", ondelete="CASCADE"), nullable=False)
    estado_anterior = Column(String(50), nullable=True)
    estado_nuevo = Column(String(50), nullable=False)
    agente_id = Column(Integer, ForeignKey("agentes.id", ondelete="SET NULL"), nullable=True)
    comentario = Column(String(255), nullable=True)
    fecha_cambio = Column(DateTime, server_default=func.now())
