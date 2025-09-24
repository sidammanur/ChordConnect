import os
from pathlib import Path
from typing import List
from pydantic import BaseSettings

class Settings(BaseSettings):
    """Application settings"""
    
    # API Settings
    app_name: str = "ChordConnect Backend"
    app_version: str = "1.0.0"
    debug: bool = False
    
    # Server Settings
    host: str = "0.0.0.0"
    port: int = 8000
    
    # CORS Settings
    allowed_origins: List[str] = ["*"]  # Configure properly for production
    
    # File Upload Settings
    max_file_size: int = 50 * 1024 * 1024  # 50MB
    allowed_audio_extensions: List[str] = [
        ".mp3", ".wav", ".m4a", ".aac", ".flac", ".ogg"
    ]
    
    # Processing Settings
    temp_dir: str = "/tmp/chordconnect"
    max_processing_time: int = 300  # 5 minutes
    
    # Model Settings
    basic_pitch_model_path: str = "ICASSP_2022_MODEL_PATH"
    
    class Config:
        env_file = ".env"
        case_sensitive = False

# Create settings instance
settings = Settings()

# Ensure temp directory exists
Path(settings.temp_dir).mkdir(parents=True, exist_ok=True) 