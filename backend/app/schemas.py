"""
Esquemas Pydantic para validación de datos
"""
from pydantic import BaseModel, EmailStr, Field
from typing import Optional, List
from datetime import datetime
from decimal import Decimal

# =====================================================
# ESQUEMAS DE AUTENTICACIÓN
# =====================================================

class LoginRequest(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    password: str = Field(..., min_length=4)

class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    agente_id: int
    nombre: str
    expires_in: int

class ChangePasswordRequest(BaseModel):
    password_actual: str
    password_nuevo: str = Field(..., min_length=6)

# =====================================================
# ESQUEMAS DE AGENTE
# =====================================================

class AgenteBase(BaseModel):
    username: str = Field(..., min_length=3, max_length=50)
    email: EmailStr
    nombre_completo: str = Field(..., min_length=3, max_length=150)
    telefono: Optional[str] = None

class AgenteCreate(AgenteBase):
    password: str = Field(..., min_length=6)

class AgenteUpdate(BaseModel):
    nombre_completo: Optional[str] = None
    telefono: Optional[str] = None
    email: Optional[EmailStr] = None

class AgenteResponse(AgenteBase):
    id: int
    activo: bool
    fecha_registro: datetime
    ultimo_acceso: Optional[datetime] = None
    
    class Config:
        from_attributes = True

# =====================================================
# ESQUEMAS DE PAQUETE
# =====================================================

class PaqueteBase(BaseModel):
    codigo_paquete: str = Field(..., max_length=50)
    descripcion: Optional[str] = None
    peso_kg: Optional[float] = None
    destinatario_nombre: str = Field(..., max_length=150)
    destinatario_telefono: Optional[str] = None
    direccion_calle: str = Field(..., max_length=255)
    direccion_colonia: Optional[str] = None
    direccion_ciudad: str = Field(..., max_length=100)
    direccion_estado: str = Field(..., max_length=100)
    direccion_cp: Optional[str] = None
    direccion_referencias: Optional[str] = None
    latitud_destino: Optional[float] = None
    longitud_destino: Optional[float] = None

class PaqueteCreate(PaqueteBase):
    agente_asignado_id: Optional[int] = None
    fecha_entrega_estimada: Optional[datetime] = None

class PaqueteResponse(PaqueteBase):
    id: int
    estado: str
    agente_asignado_id: Optional[int] = None
    fecha_asignacion: Optional[datetime] = None
    fecha_entrega_estimada: Optional[datetime] = None
    fecha_registro: datetime
    direccion_completa: Optional[str] = None
    
    class Config:
        from_attributes = True
    
    def __init__(self, **data):
        super().__init__(**data)
        # Construir dirección completa
        partes = [self.direccion_calle]
        if self.direccion_colonia:
            partes.append(self.direccion_colonia)
        partes.extend([self.direccion_ciudad, self.direccion_estado])
        if self.direccion_cp:
            partes.append(f"C.P. {self.direccion_cp}")
        self.direccion_completa = ", ".join(partes)

class PaqueteListResponse(BaseModel):
    id: int
    codigo_paquete: str
    descripcion: Optional[str] = None
    destinatario_nombre: str
    direccion_completa: str
    estado: str
    latitud_destino: Optional[float] = None
    longitud_destino: Optional[float] = None
    fecha_entrega_estimada: Optional[datetime] = None
    
    class Config:
        from_attributes = True

# =====================================================
# ESQUEMAS DE ENTREGA
# =====================================================

class EntregaCreate(BaseModel):
    paquete_id: int
    latitud_entrega: float = Field(..., ge=-90, le=90)
    longitud_entrega: float = Field(..., ge=-180, le=180)
    precision_gps: Optional[float] = None
    foto_evidencia_base64: Optional[str] = None
    notas: Optional[str] = Field(None, max_length=500)
    recibio_nombre: Optional[str] = Field(None, max_length=150)
    estado_entrega: str = Field(default="exitosa")
    motivo_fallo: Optional[str] = None

class EntregaResponse(BaseModel):
    id: int
    paquete_id: int
    agente_id: int
    latitud_entrega: float
    longitud_entrega: float
    precision_gps: Optional[float] = None
    foto_evidencia_url: Optional[str] = None
    notas: Optional[str] = None
    recibio_nombre: Optional[str] = None
    estado_entrega: str
    motivo_fallo: Optional[str] = None
    fecha_entrega: datetime
    
    class Config:
        from_attributes = True

# =====================================================
# ESQUEMAS GENERALES
# =====================================================

class MessageResponse(BaseModel):
    message: str
    success: bool = True

class ErrorResponse(BaseModel):
    detail: str
    success: bool = False
