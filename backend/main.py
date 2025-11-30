"""
Paquexpress Backend API
=======================
API REST desarrollada con FastAPI para el sistema de entregas de Paquexpress S.A. de C.V.
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import os
from dotenv import load_dotenv

# Cargar variables de entorno
load_dotenv()

# Importar routers
from app.routers import auth, paquetes, entregas, agentes

# Importar configuración de base de datos
from app.database import engine, Base

# Crear tablas si no existen
Base.metadata.create_all(bind=engine)

# Crear instancia de FastAPI
app = FastAPI(
    title="Paquexpress API",
    description="API para el sistema de entregas de Paquexpress S.A. de C.V.",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Crear carpeta de uploads si no existe
upload_folder = os.getenv("UPLOAD_FOLDER", "./uploads/evidencias")
os.makedirs(upload_folder, exist_ok=True)
os.makedirs("uploads", exist_ok=True)

# Montar carpeta de archivos estáticos
app.mount("/uploads", StaticFiles(directory="uploads"), name="uploads")

# Incluir routers
app.include_router(auth.router, prefix="/api/auth", tags=["Autenticación"])
app.include_router(agentes.router, prefix="/api/agentes", tags=["Agentes"])
app.include_router(paquetes.router, prefix="/api/paquetes", tags=["Paquetes"])
app.include_router(entregas.router, prefix="/api/entregas", tags=["Entregas"])

@app.get("/", tags=["Root"])
async def root():
    return {
        "mensaje": "Bienvenido a la API de Paquexpress",
        "version": "1.0.0",
        "documentacion": "/docs"
    }

@app.get("/health", tags=["Health"])
async def health_check():
    return {"status": "healthy", "service": "paquexpress-api"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host=os.getenv("API_HOST", "0.0.0.0"),
        port=int(os.getenv("API_PORT", 8000)),
        reload=os.getenv("DEBUG", "True").lower() == "true"
    )
