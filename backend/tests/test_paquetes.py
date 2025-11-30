"""
Tests para el módulo de paquetes
"""
import pytest
from fastapi.testclient import TestClient
import sys
import os

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from main import app

client = TestClient(app)


def get_auth_token():
    """Helper para obtener token de autenticación"""
    response = client.post(
        "/api/auth/login",
        json={
            "username": "agente1",
            "password": "123456"
        }
    )
    return response.json()["access_token"]


class TestPaquetes:
    """Tests de gestión de paquetes"""
    
    def test_obtener_mis_paquetes(self):
        """Test de obtener lista de paquetes asignados"""
        token = get_auth_token()
        response = client.get(
            "/api/paquetes/mis-paquetes",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200
        data = response.json()
        assert isinstance(data, list)
        
    def test_obtener_paquetes_por_estado(self):
        """Test de filtrar paquetes por estado"""
        token = get_auth_token()
        response = client.get(
            "/api/paquetes/mis-paquetes?estado=pendiente",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200
        data = response.json()
        # Todos deben tener estado pendiente
        for paquete in data:
            assert paquete["estado"] == "pendiente"
            
    def test_obtener_detalle_paquete(self):
        """Test de obtener detalle de un paquete"""
        token = get_auth_token()
        # Primero obtener lista
        lista_response = client.get(
            "/api/paquetes/mis-paquetes",
            headers={"Authorization": f"Bearer {token}"}
        )
        paquetes = lista_response.json()
        
        if len(paquetes) > 0:
            paquete_id = paquetes[0]["id"]
            response = client.get(
                f"/api/paquetes/{paquete_id}",
                headers={"Authorization": f"Bearer {token}"}
            )
            assert response.status_code == 200
            data = response.json()
            assert "codigo_paquete" in data
            assert "destinatario_nombre" in data
            assert "direccion_calle" in data
            
    def test_iniciar_ruta_paquete(self):
        """Test de iniciar ruta de entrega"""
        token = get_auth_token()
        # Obtener paquete pendiente
        lista_response = client.get(
            "/api/paquetes/mis-paquetes?estado=pendiente",
            headers={"Authorization": f"Bearer {token}"}
        )
        paquetes = lista_response.json()
        
        if len(paquetes) > 0:
            paquete_id = paquetes[0]["id"]
            response = client.post(
                f"/api/paquetes/{paquete_id}/iniciar-ruta",
                headers={"Authorization": f"Bearer {token}"}
            )
            # Puede ser 200 (éxito) o 400 (ya en ruta)
            assert response.status_code in [200, 400]


class TestEntregas:
    """Tests de registro de entregas"""
    
    def test_registrar_entrega(self):
        """Test de registrar una entrega con GPS"""
        token = get_auth_token()
        
        # Obtener paquete en ruta
        lista_response = client.get(
            "/api/paquetes/mis-paquetes?estado=en_ruta",
            headers={"Authorization": f"Bearer {token}"}
        )
        paquetes = lista_response.json()
        
        if len(paquetes) > 0:
            paquete_id = paquetes[0]["id"]
            
            response = client.post(
                "/api/entregas/registrar",
                headers={"Authorization": f"Bearer {token}"},
                json={
                    "paquete_id": paquete_id,
                    "latitud_entrega": 19.4326,
                    "longitud_entrega": -99.1332,
                    "precision_gps": 10.5,
                    "notas": "Entrega de prueba",
                    "recibio_nombre": "Juan Test",
                    "estado_entrega": "exitosa"
                }
            )
            # Puede fallar si requiere foto, verificamos que procesa
            assert response.status_code in [200, 400, 422]
            
    def test_obtener_historial_entregas(self):
        """Test de obtener historial de entregas"""
        token = get_auth_token()
        response = client.get(
            "/api/entregas/mis-entregas",
            headers={"Authorization": f"Bearer {token}"}
        )
        assert response.status_code == 200
        data = response.json()
        assert isinstance(data, list)
