"""
Router de Autenticación
Maneja login, logout y gestión de sesiones
"""
from fastapi import APIRouter, Depends, HTTPException, status, Request
from sqlalchemy.orm import Session
from datetime import datetime, timedelta
import os

from app.database import get_db
from app.models import Agente, Sesion
from app.schemas import LoginRequest, TokenResponse, ChangePasswordRequest, MessageResponse
from app.security import (
    verify_password, 
    get_password_hash, 
    create_access_token, 
    get_current_user,
    ACCESS_TOKEN_EXPIRE_MINUTES
)

router = APIRouter()

@router.post("/login", response_model=TokenResponse)
async def login(
    request: Request,
    login_data: LoginRequest,
    db: Session = Depends(get_db)
):
    """
    Iniciar sesión con username y contraseña.
    Retorna un token JWT para autenticación.
    """
    # Buscar agente por username
    agente = db.query(Agente).filter(Agente.username == login_data.username).first()
    
    if not agente:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales incorrectas"
        )
    
    # Verificar contraseña
    if not verify_password(login_data.password, agente.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Credenciales incorrectas"
        )
    
    # Verificar que el agente está activo
    if not agente.activo:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Usuario desactivado. Contacte al administrador."
        )
    
    # Crear token JWT
    token_data = {
        "sub": agente.username,
        "agente_id": agente.id,
        "email": agente.email
    }
    expires_delta = timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(token_data, expires_delta)
    
    # Obtener info del cliente
    client_ip = request.client.host if request.client else None
    user_agent = request.headers.get("user-agent", "Unknown")
    
    # Desactivar sesiones anteriores del agente
    db.query(Sesion).filter(
        Sesion.agente_id == agente.id,
        Sesion.activa == True
    ).update({"activa": False})
    
    # Crear nueva sesión
    nueva_sesion = Sesion(
        agente_id=agente.id,
        token=access_token,
        dispositivo=user_agent[:255] if user_agent else None,
        ip_address=client_ip,
        fecha_expiracion=datetime.utcnow() + expires_delta,
        activa=True
    )
    db.add(nueva_sesion)
    
    # Actualizar último acceso
    agente.ultimo_acceso = datetime.utcnow()
    
    db.commit()
    
    return TokenResponse(
        access_token=access_token,
        token_type="bearer",
        agente_id=agente.id,
        nombre=agente.nombre_completo,
        expires_in=ACCESS_TOKEN_EXPIRE_MINUTES * 60
    )

@router.post("/logout", response_model=MessageResponse)
async def logout(
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Cerrar sesión actual del usuario.
    Invalida el token JWT.
    """
    # Desactivar todas las sesiones del usuario
    db.query(Sesion).filter(
        Sesion.agente_id == current_user.id,
        Sesion.activa == True
    ).update({"activa": False})
    
    db.commit()
    
    return MessageResponse(message="Sesión cerrada exitosamente")

@router.get("/me", response_model=dict)
async def get_current_user_info(
    current_user: Agente = Depends(get_current_user)
):
    """
    Obtener información del usuario autenticado.
    """
    return {
        "id": current_user.id,
        "username": current_user.username,
        "email": current_user.email,
        "nombre_completo": current_user.nombre_completo,
        "telefono": current_user.telefono,
        "activo": current_user.activo,
        "fecha_registro": current_user.fecha_registro.isoformat() if current_user.fecha_registro else None,
        "ultimo_acceso": current_user.ultimo_acceso.isoformat() if current_user.ultimo_acceso else None
    }

@router.post("/change-password", response_model=MessageResponse)
async def change_password(
    password_data: ChangePasswordRequest,
    current_user: Agente = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Cambiar contraseña del usuario autenticado.
    """
    # Verificar contraseña actual
    if not verify_password(password_data.password_actual, current_user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Contraseña actual incorrecta"
        )
    
    # Actualizar contraseña
    current_user.password_hash = get_password_hash(password_data.password_nuevo)
    
    # Invalidar todas las sesiones (forzar re-login)
    db.query(Sesion).filter(
        Sesion.agente_id == current_user.id
    ).update({"activa": False})
    
    db.commit()
    
    return MessageResponse(message="Contraseña actualizada exitosamente. Por favor inicie sesión nuevamente.")

@router.post("/validate-token", response_model=dict)
async def validate_token(
    current_user: Agente = Depends(get_current_user)
):
    """
    Validar si el token actual es válido.
    """
    return {
        "valid": True,
        "agente_id": current_user.id,
        "username": current_user.username
    }
