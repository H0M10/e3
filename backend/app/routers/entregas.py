"""
Router de Entregas
Registro de entregas con foto y GPS
"""
from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File, Form
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime
import base64
import os
import uuid

from app.database import get_db
from app.models import Agente, Paquete, Entrega, HistorialPaquete
from app.schemas import EntregaCreate, EntregaResponse, MessageResponse
from app.security import get_current_user

router = APIRouter()

UPLOAD_FOLDER = os.getenv("UPLOAD_FOLDER", "./uploads/evidencias")

def save_base64_image(base64_string: str, paquete_id: int) -> str:
    """Guardar imagen base64 como archivo y retornar la URL"""
    try:
        # Remover el prefijo data:image si existe
        if "," in base64_string:
            base64_string = base64_string.split(",")[1]
        
        # Decodificar
        image_data = base64.b64decode(base64_string)
        
        # Generar nombre único
        filename = f"entrega_{paquete_id}_{uuid.uuid4().hex[:8]}.jpg"
        filepath = os.path.join(UPLOAD_FOLDER, filename)
        
        # Asegurar que existe el directorio
        os.makedirs(UPLOAD_FOLDER, exist_ok=True)
        
        # Guardar archivo
        with open(filepath, "wb") as f:
            f.write(image_data)
        
        return f"/uploads/evidencias/{filename}"
    except Exception as e:
        print(f"Error guardando imagen: {e}")
        return None

@router.post("/registrar", response_model=dict)
async def registrar_entrega(
    entrega_data: EntregaCreate,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Registrar una entrega con foto y coordenadas GPS.
    
    Este endpoint:
    1. Valida que el paquete existe y está asignado al agente
    2. Guarda la foto de evidencia
    3. Registra las coordenadas GPS
    4. Actualiza el estado del paquete
    5. Crea el registro de entrega
    """
    # Verificar que el paquete existe
    paquete = db.query(Paquete).filter(Paquete.id == entrega_data.paquete_id).first()
    
    if not paquete:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Paquete no encontrado"
        )
    
    # Verificar que el paquete está asignado al agente
    if paquete.agente_asignado_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Este paquete no está asignado a tu cuenta"
        )
    
    # Verificar que el paquete no ha sido entregado
    if paquete.estado == "entregado":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Este paquete ya fue entregado"
        )
    
    # Procesar imagen si viene en base64
    foto_url = None
    if entrega_data.foto_evidencia_base64:
        foto_url = save_base64_image(entrega_data.foto_evidencia_base64, paquete.id)
    
    # Crear registro de entrega
    nueva_entrega = Entrega(
        paquete_id=entrega_data.paquete_id,
        agente_id=current_user.id,
        latitud_entrega=entrega_data.latitud_entrega,
        longitud_entrega=entrega_data.longitud_entrega,
        precision_gps=entrega_data.precision_gps,
        foto_evidencia_url=foto_url,
        foto_evidencia_base64=entrega_data.foto_evidencia_base64[:1000] if entrega_data.foto_evidencia_base64 else None,  # Solo guardar primeros 1000 chars como referencia
        notas=entrega_data.notas,
        recibio_nombre=entrega_data.recibio_nombre,
        estado_entrega=entrega_data.estado_entrega,
        motivo_fallo=entrega_data.motivo_fallo
    )
    
    db.add(nueva_entrega)
    
    # Actualizar estado del paquete
    estado_anterior = paquete.estado
    if entrega_data.estado_entrega == "exitosa":
        paquete.estado = "entregado"
    elif entrega_data.estado_entrega == "fallida":
        paquete.estado = "no_entregado"
    
    # Registrar en historial
    historial = HistorialPaquete(
        paquete_id=paquete.id,
        estado_anterior=estado_anterior,
        estado_nuevo=paquete.estado,
        agente_id=current_user.id,
        comentario=entrega_data.notas or f"Entrega {entrega_data.estado_entrega}"
    )
    db.add(historial)
    
    db.commit()
    db.refresh(nueva_entrega)
    
    return {
        "success": True,
        "message": "Entrega registrada exitosamente",
        "entrega_id": nueva_entrega.id,
        "paquete_id": paquete.id,
        "estado_paquete": paquete.estado,
        "foto_url": foto_url,
        "coordenadas": {
            "latitud": float(nueva_entrega.latitud_entrega),
            "longitud": float(nueva_entrega.longitud_entrega)
        }
    }

@router.get("/mis-entregas", response_model=List[dict])
async def get_mis_entregas(
    limit: int = 50,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Obtener historial de entregas del agente autenticado.
    """
    entregas = db.query(Entrega).filter(
        Entrega.agente_id == current_user.id
    ).order_by(Entrega.fecha_entrega.desc()).limit(limit).all()
    
    result = []
    for e in entregas:
        paquete = db.query(Paquete).filter(Paquete.id == e.paquete_id).first()
        result.append({
            "id": e.id,
            "paquete_id": e.paquete_id,
            "codigo_paquete": paquete.codigo_paquete if paquete else None,
            "destinatario": paquete.destinatario_nombre if paquete else None,
            "latitud_entrega": float(e.latitud_entrega),
            "longitud_entrega": float(e.longitud_entrega),
            "foto_evidencia_url": e.foto_evidencia_url,
            "notas": e.notas,
            "recibio_nombre": e.recibio_nombre,
            "estado_entrega": e.estado_entrega,
            "fecha_entrega": e.fecha_entrega.isoformat() if e.fecha_entrega else None
        })
    
    return result

@router.get("/{entrega_id}", response_model=dict)
async def get_entrega(
    entrega_id: int,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Obtener detalle de una entrega específica.
    """
    entrega = db.query(Entrega).filter(Entrega.id == entrega_id).first()
    
    if not entrega:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Entrega no encontrada"
        )
    
    if entrega.agente_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes acceso a esta entrega"
        )
    
    paquete = db.query(Paquete).filter(Paquete.id == entrega.paquete_id).first()
    
    return {
        "id": entrega.id,
        "paquete_id": entrega.paquete_id,
        "codigo_paquete": paquete.codigo_paquete if paquete else None,
        "destinatario": paquete.destinatario_nombre if paquete else None,
        "direccion": f"{paquete.direccion_calle}, {paquete.direccion_ciudad}" if paquete else None,
        "latitud_entrega": float(entrega.latitud_entrega),
        "longitud_entrega": float(entrega.longitud_entrega),
        "precision_gps": float(entrega.precision_gps) if entrega.precision_gps else None,
        "foto_evidencia_url": entrega.foto_evidencia_url,
        "notas": entrega.notas,
        "recibio_nombre": entrega.recibio_nombre,
        "estado_entrega": entrega.estado_entrega,
        "motivo_fallo": entrega.motivo_fallo,
        "fecha_entrega": entrega.fecha_entrega.isoformat() if entrega.fecha_entrega else None
    }
