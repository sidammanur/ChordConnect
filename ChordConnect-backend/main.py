from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import os
import tempfile
import shutil
from pathlib import Path
import json
from typing import Dict, Any
import logging

from audio_processor import AudioProcessor
from models import TablatureResponse, ErrorResponse

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="ChordConnect Backend",
    description="Audio to Tablature conversion API using Basic Pitch and Tuttut",
    version="1.0.0"
)

# Add CORS middleware for iOS app
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure this properly for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Initialize audio processor
audio_processor = AudioProcessor()

@app.get("/")
async def root():
    """Health check endpoint"""
    return {"message": "ChordConnect Backend is running", "status": "healthy"}

@app.post("/convert-audio-to-tablature", response_model=TablatureResponse)
async def convert_audio_to_tablature(
    audio_file: UploadFile = File(..., description="Audio file (MP3, WAV, etc.)")
):
    """
    Convert audio file to tablature using Basic Pitch and Tuttut
    
    Accepts audio files and returns tablature in JSON format
    """
    try:
        # Validate file type
        allowed_extensions = {'.mp3', '.wav', '.m4a', '.aac', '.flac', '.ogg'}
        file_extension = Path(audio_file.filename).suffix.lower()
        
        if file_extension not in allowed_extensions:
            raise HTTPException(
                status_code=400,
                detail=f"Unsupported file type. Allowed: {', '.join(allowed_extensions)}"
            )
        
        # Create temporary directory for processing
        with tempfile.TemporaryDirectory() as temp_dir:
            temp_dir_path = Path(temp_dir)
            
            # Save uploaded file
            audio_path = temp_dir_path / f"input{file_extension}"
            with open(audio_path, "wb") as buffer:
                shutil.copyfileobj(audio_file.file, buffer)
            
            logger.info(f"Processing audio file: {audio_file.filename}")
            
            # Process audio through pipeline
            result = await audio_processor.process_audio_to_tablature(audio_path)
            
            return TablatureResponse(
                success=True,
                message="Audio successfully converted to tablature",
                tablature=result["tablature"],
                metadata=result["metadata"]
            )
            
    except Exception as e:
        logger.error(f"Error processing audio: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/health")
async def health_check():
    """Detailed health check endpoint"""
    return {
        "status": "healthy",
        "services": {
            "basic_pitch": "available",
            "tuttut": "available"
        }
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000) 