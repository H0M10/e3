"""
Tests para el módulo de autenticación
"""
import pytest
from fastapi.testclient import TestClient
import sys
import os

# Agregar el directorio padre al path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from main import app

client = TestClient(app)


class TestAuth:
    """Tests de autenticación"""
    
    def test_login_exitoso(self):
        """Test de login con credenciales correctas"""
        response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "123456"
            }
        )
        assert response.status_code == 200
        data = response.json()
        assert "access_token" in data
        assert data["token_type"] == "bearer"
        assert "usuario" in data
        
    def test_login_usuario_incorrecto(self):
        """Test de login con usuario incorrecto"""
        response = client.post(
            "/api/auth/login",
            json={
                "username": "usuario_no_existe",
                "password": "123456"
            }
        )
        assert response.status_code == 401
        
    def test_login_password_incorrecto(self):
        """Test de login con contraseña incorrecta"""
        response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "password_incorrecto"
            }
        )
        assert response.status_code == 401
        
    def test_acceso_sin_token(self):
        """Test de acceso a endpoint protegido sin token"""
        response = client.get("/api/paquetes/mis-paquetes")
        assert response.status_code == 403  # Forbidden sin credenciales
        
    def test_acceso_con_token_valido(self):
        """Test de acceso a endpoint protegido con token válido"""
        # Primero login
        login_response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "123456"
            }
        )
        token = login_response.json()["access_token"]
        
        # Luego acceso con token
        response = client.get(
            "/api/paquetes/mis-paquetes",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200
        
    def test_validar_token(self):
        """Test de validación de token"""
        # Login primero
        login_response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "123456"
            }
        )
        token = login_response.json()["access_token"]
        
        # Validar token
        response = client.post(
            "/api/auth/validate-token",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["valid"] == True
        
    def test_logout(self):
        """Test de cierre de sesión"""
        # Login primero
        login_response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "123456"
            }
        )
        token = login_response.json()["access_token"]
        
        # Logout
        response = client.post(
            "/api/auth/logout",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200


class TestPasswordSecurity:
    """Tests de seguridad de contraseñas"""
    
    def test_password_no_se_retorna(self):
        """Verificar que el password hash no se retorna en las respuestas"""
        response = client.post(
            "/api/auth/login",
            json={
                "username": "agente1",
                "password": "123456"
            }
        )
        data = response.json()
        assert "password" not in str(data).lower()
        assert "hash" not in str(data).lower()
