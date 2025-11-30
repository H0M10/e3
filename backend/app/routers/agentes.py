"""
Router de Agentes
Gestión de agentes de entrega
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List

from app.database import get_db
from app.models import Agente
from app.schemas import AgenteCreate, AgenteUpdate, AgenteResponse, MessageResponse
from app.security import get_password_hash, get_current_user

router = APIRouter()

@router.get("/", response_model=List[AgenteResponse])
async def list_agentes(
    skip: int = 0,
    limit: int = 100,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Listar todos los agentes activos.
    """
    agentes = db.query(Agente).filter(Agente.activo == True).offset(skip).limit(limit).all()
    return agentes

@router.get("/{agente_id}", response_model=AgenteResponse)
async def get_agente(
    agente_id: int,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Obtener información de un agente específico.
    """
    agente = db.query(Agente).filter(Agente.id == agente_id).first()
    
    if not agente:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Agente no encontrado"
        )
    
    return agente

@router.post("/", response_model=AgenteResponse, status_code=status.HTTP_201_CREATED)
async def create_agente(
    agente_data: AgenteCreate,
    db: Session = Depends(get_db)
):
    """
    Crear un nuevo agente.
    """
    # Verificar si el username ya existe
    existing = db.query(Agente).filter(Agente.username == agente_data.username).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El nombre de usuario ya está en uso"
        )
    
    # Verificar si el email ya existe
    existing_email = db.query(Agente).filter(Agente.email == agente_data.email).first()
    if existing_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El correo electrónico ya está en uso"
        )
    
    # Crear agente
    nuevo_agente = Agente(
        username=agente_data.username,
        email=agente_data.email,
        password_hash=get_password_hash(agente_data.password),
        nombre_completo=agente_data.nombre_completo,
        telefono=agente_data.telefono,
        activo=True
    )
    
    db.add(nuevo_agente)
    db.commit()
    db.refresh(nuevo_agente)
    
    return nuevo_agente

@router.put("/{agente_id}", response_model=AgenteResponse)
async def update_agente(
    agente_id: int,
    agente_data: AgenteUpdate,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Actualizar información de un agente.
    """
    agente = db.query(Agente).filter(Agente.id == agente_id).first()
    
    if not agente:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Agente no encontrado"
        )
    
    # Solo el propio usuario puede actualizar su perfil
    if current_user.id != agente_id:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="No tienes permiso para modificar este perfil"
        )
    
    # Actualizar campos
    if agente_data.nombre_completo:
        agente.nombre_completo = agente_data.nombre_completo
    if agente_data.telefono:
        agente.telefono = agente_data.telefono
    if agente_data.email:
        # Verificar que el nuevo email no esté en uso
        existing = db.query(Agente).filter(
            Agente.email == agente_data.email,
            Agente.id != agente_id
        ).first()
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El correo electrónico ya está en uso"
            )
        agente.email = agente_data.email
    
    db.commit()
    db.refresh(agente)
    
    return agente
