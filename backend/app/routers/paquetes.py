"""
Router de Paquetes
Gestión de paquetes asignados a agentes
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import datetime

from app.database import get_db
from app.models import Agente, Paquete, HistorialPaquete
from app.schemas import PaqueteCreate, PaqueteResponse, PaqueteListResponse, MessageResponse
from app.security import get_current_user

router = APIRouter()

def build_direccion_completa(paquete: Paquete) -> str:
    """Construir dirección completa del paquete"""
    partes = [paquete.direccion_calle]
    if paquete.direccion_colonia:
        partes.append(paquete.direccion_colonia)
    partes.extend([paquete.direccion_ciudad, paquete.direccion_estado])
    if paquete.direccion_cp:
        partes.append(f"C.P. {paquete.direccion_cp}")
    return ", ".join(partes)

@router.get("/mis-paquetes", response_model=List[dict])
async def get_mis_paquetes(
    estado: Optional[str] = None,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Obtener paquetes asignados al agente autenticado.
    Puede filtrar por estado: pendiente, en_ruta, entregado, no_entregado
    """
    query = db.query(Paquete).filter(Paquete.agente_asignado_id == current_user.id)
    
    if estado:
        query = query.filter(Paquete.estado == estado)
    else:
        # Por defecto, mostrar solo pendientes y en_ruta
        query = query.filter(Paquete.estado.in_(["pendiente", "en_ruta"]))
    
    paquetes = query.order_by(Paquete.fecha_entrega_estimada).all()
    
    result = []
    for p in paquetes:
        result.append({
            "id": p.id,
            "codigo_paquete": p.codigo_paquete,
            "descripcion": p.descripcion,
            "destinatario_nombre": p.destinatario_nombre,
            "destinatario_telefono": p.destinatario_telefono,
            "direccion_completa": build_direccion_completa(p),
            "direccion_calle": p.direccion_calle,
            "direccion_colonia": p.direccion_colonia,
            "direccion_ciudad": p.direccion_ciudad,
            "direccion_estado": p.direccion_estado,
            "direccion_cp": p.direccion_cp,
            "direccion_referencias": p.direccion_referencias,
            "latitud_destino": float(p.latitud_destino) if p.latitud_destino else None,
            "longitud_destino": float(p.longitud_destino) if p.longitud_destino else None,
            "estado": p.estado,
            "peso_kg": float(p.peso_kg) if p.peso_kg else None,
            "fecha_entrega_estimada": p.fecha_entrega_estimada.isoformat() if p.fecha_entrega_estimada else None,
            "fecha_registro": p.fecha_registro.isoformat() if p.fecha_registro else None
        })
    
    return result

@router.get("/{paquete_id}", response_model=dict)
async def get_paquete(
    paquete_id: int,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Obtener detalle de un paquete específico.
    """
    paquete = db.query(Paquete).filter(Paquete.id == paquete_id).first()
    
    if not paquete:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Paquete no encontrado"
        )
    
    # Verificar que el paquete está asignado al agente
    if paquete.agente_asignado_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes acceso a este paquete"
        )
    
    return {
        "id": paquete.id,
        "codigo_paquete": paquete.codigo_paquete,
        "descripcion": paquete.descripcion,
        "peso_kg": float(paquete.peso_kg) if paquete.peso_kg else None,
        "destinatario_nombre": paquete.destinatario_nombre,
        "destinatario_telefono": paquete.destinatario_telefono,
        "direccion_completa": build_direccion_completa(paquete),
        "direccion_calle": paquete.direccion_calle,
        "direccion_colonia": paquete.direccion_colonia,
        "direccion_ciudad": paquete.direccion_ciudad,
        "direccion_estado": paquete.direccion_estado,
        "direccion_cp": paquete.direccion_cp,
        "direccion_referencias": paquete.direccion_referencias,
        "latitud_destino": float(paquete.latitud_destino) if paquete.latitud_destino else None,
        "longitud_destino": float(paquete.longitud_destino) if paquete.longitud_destino else None,
        "estado": paquete.estado,
        "fecha_asignacion": paquete.fecha_asignacion.isoformat() if paquete.fecha_asignacion else None,
        "fecha_entrega_estimada": paquete.fecha_entrega_estimada.isoformat() if paquete.fecha_entrega_estimada else None,
        "fecha_registro": paquete.fecha_registro.isoformat() if paquete.fecha_registro else None
    }

@router.post("/{paquete_id}/iniciar-ruta", response_model=MessageResponse)
async def iniciar_ruta(
    paquete_id: int,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Marcar un paquete como 'en_ruta'.
    """
    paquete = db.query(Paquete).filter(Paquete.id == paquete_id).first()
    
    if not paquete:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Paquete no encontrado"
        )
    
    if paquete.agente_asignado_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes acceso a este paquete"
        )
    
    if paquete.estado != "pendiente":
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"El paquete no puede iniciar ruta. Estado actual: {paquete.estado}"
        )
    
    # Actualizar estado
    estado_anterior = paquete.estado
    paquete.estado = "en_ruta"
    
    # Registrar en historial
    historial = HistorialPaquete(
        paquete_id=paquete_id,
        estado_anterior=estado_anterior,
        estado_nuevo="en_ruta",
        agente_id=current_user.id,
        comentario="Paquete en camino a entrega"
    )
    db.add(historial)
    
    db.commit()
    
    return MessageResponse(message="Paquete marcado como en ruta")

@router.post("/", response_model=dict, status_code=status.HTTP_201_CREATED)
async def create_paquete(
    paquete_data: PaqueteCreate,
    db: Session = Depends(get_db)
):
    """
    Crear un nuevo paquete (endpoint administrativo).
    """
    # Verificar que no existe el código
    existing = db.query(Paquete).filter(Paquete.codigo_paquete == paquete_data.codigo_paquete).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El código de paquete ya existe"
        )
    
    nuevo_paquete = Paquete(
        codigo_paquete=paquete_data.codigo_paquete,
        descripcion=paquete_data.descripcion,
        peso_kg=paquete_data.peso_kg,
        destinatario_nombre=paquete_data.destinatario_nombre,
        destinatario_telefono=paquete_data.destinatario_telefono,
        direccion_calle=paquete_data.direccion_calle,
        direccion_colonia=paquete_data.direccion_colonia,
        direccion_ciudad=paquete_data.direccion_ciudad,
        direccion_estado=paquete_data.direccion_estado,
        direccion_cp=paquete_data.direccion_cp,
        direccion_referencias=paquete_data.direccion_referencias,
        latitud_destino=paquete_data.latitud_destino,
        longitud_destino=paquete_data.longitud_destino,
        agente_asignado_id=paquete_data.agente_asignado_id,
        fecha_asignacion=datetime.utcnow() if paquete_data.agente_asignado_id else None,
        fecha_entrega_estimada=paquete_data.fecha_entrega_estimada,
        estado="pendiente"
    )
    
    db.add(nuevo_paquete)
    db.commit()
    db.refresh(nuevo_paquete)
    
    return {"id": nuevo_paquete.id, "codigo_paquete": nuevo_paquete.codigo_paquete, "message": "Paquete creado exitosamente"}
