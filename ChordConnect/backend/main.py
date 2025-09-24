from fastapi import FastAPI, UploadFile, File, HTTPException, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import tempfile
import os
import shutil
import json
import subprocess
import sys
from pathlib import Path
from typing import Optional, List
import uuid

# Import Basic Pitch
try:
    from basic_pitch.inference import predict
    from basic_pitch import ICASSP_2022_MODEL_PATH
except ImportError:
    print("Warning: Basic Pitch not installed. Install with: pip install basic-pitch")

app = FastAPI(
    title="ChordConnect Backend API",
    description="Audio to Tablature conversion using Basic Pitch and Tuttut",
    version="1.0.0"
)

# Configure CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify your iOS app's domain
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Global variables for model loading
basic_pitch_model = None

def load_basic_pitch_model():
    """Load Basic Pitch model once at startup"""
    global basic_pitch_model
    try:
        from basic_pitch.inference import Model
        basic_pitch_model = Model(ICASSP_2022_MODEL_PATH)
        print("✅ Basic Pitch model loaded successfully")
    except Exception as e:
        print(f"❌ Failed to load Basic Pitch model: {e}")
        basic_pitch_model = None

def convert_audio_to_midi(audio_path: str, output_dir: str) -> str:
    """Convert audio file to MIDI using Basic Pitch"""
    try:
        if basic_pitch_model is None:
            # Use predict without pre-loaded model
            model_output, midi_data, note_events = predict(audio_path)
        else:
            # Use pre-loaded model for better performance
            model_output, midi_data, note_events = predict(audio_path, basic_pitch_model)
        
        # Save MIDI file
        midi_path = os.path.join(output_dir, "output.mid")
        with open(midi_path, "wb") as f:
            midi_data.writeFile(f)
        
        print(f"✅ MIDI file saved to: {midi_path}")
        return midi_path
    except Exception as e:
        print(f"❌ Error converting audio to MIDI: {e}")
        raise HTTPException(status_code=500, detail=f"Audio to MIDI conversion failed: {str(e)}")

def convert_midi_to_tablature(midi_path: str, instrument: str = "guitar") -> dict:
    """Convert MIDI file to tablature using Tuttut"""
    try:
        # Run Tuttut command
        cmd = [
            "tuttut",
            "--input", midi_path,
            "--instrument", instrument,
            "--format", "json"
        ]
        
        result = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            timeout=60  # 60 second timeout
        )
        
        if result.returncode != 0:
            print(f"❌ Tuttut error: {result.stderr}")
            raise HTTPException(
                status_code=500, 
                detail=f"MIDI to tablature conversion failed: {result.stderr}"
            )
        
        # Parse JSON output
        tablature_data = json.loads(result.stdout)
        print(f"✅ Tablature conversion successful")
        return tablature_data
        
    except subprocess.TimeoutExpired:
        raise HTTPException(status_code=500, detail="Tablature conversion timed out")
    except json.JSONDecodeError:
        raise HTTPException(status_code=500, detail="Invalid tablature output format")
    except Exception as e:
        print(f"❌ Error converting MIDI to tablature: {e}")
        raise HTTPException(status_code=500, detail=f"MIDI to tablature conversion failed: {str(e)}")

@app.on_event("startup")
async def startup_event():
    """Initialize models and dependencies on startup"""
    print("🚀 Starting ChordConnect Backend...")
    load_basic_pitch_model()
    print("✅ Backend ready!")

@app.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "basic_pitch_loaded": basic_pitch_model is not None,
        "version": "1.0.0"
    }

@app.post("/convert-audio")
async def convert_audio_to_tablature(
    file: UploadFile = File(...),
    instrument: str = Form("guitar"),
    custom_tuning: Optional[str] = Form(None)
):
    """
    Convert uploaded audio file to tablature
    
    Args:
        file: Audio file (MP3, WAV, etc.)
        instrument: Target instrument (guitar, bass, ukulele, banjo)
        custom_tuning: Optional custom tuning (comma-separated notes)
    """
    
    # Validate file type
    allowed_extensions = {'.mp3', '.wav', '.flac', '.m4a', '.ogg'}
    file_extension = Path(file.filename).suffix.lower()
    
    if file_extension not in allowed_extensions:
        raise HTTPException(
            status_code=400, 
            detail=f"Unsupported file type. Allowed: {', '.join(allowed_extensions)}"
        )
    
    # Create temporary directory for processing
    temp_dir = tempfile.mkdtemp(prefix="chordconnect_")
    
    try:
        # Save uploaded file
        audio_path = os.path.join(temp_dir, f"input{file_extension}")
        with open(audio_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        print(f"📁 Saved uploaded file: {audio_path}")
        
        # Step 1: Convert audio to MIDI
        print("🎵 Converting audio to MIDI...")
        midi_path = convert_audio_to_midi(audio_path, temp_dir)
        
        # Step 2: Convert MIDI to tablature
        print("🎸 Converting MIDI to tablature...")
        tablature_data = convert_midi_to_tablature(midi_path, instrument)
        
        # Step 3: Prepare response
        response_data = {
            "success": True,
            "instrument": instrument,
            "custom_tuning": custom_tuning,
            "tablature": tablature_data,
            "processing_id": str(uuid.uuid4())
        }
        
        print("✅ Conversion completed successfully")
        return JSONResponse(content=response_data)
        
    except HTTPException:
        # Re-raise HTTP exceptions
        raise
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        raise HTTPException(status_code=500, detail=f"Processing failed: {str(e)}")
    finally:
        # Clean up temporary files
        try:
            shutil.rmtree(temp_dir)
            print(f"🧹 Cleaned up temporary directory: {temp_dir}")
        except Exception as e:
            print(f"⚠️ Failed to clean up temp directory: {e}")

@app.post("/convert-midi")
async def convert_midi_to_tablature_endpoint(
    file: UploadFile = File(...),
    instrument: str = Form("guitar"),
    custom_tuning: Optional[str] = Form(None)
):
    """
    Convert uploaded MIDI file to tablature
    
    Args:
        file: MIDI file
        instrument: Target instrument (guitar, bass, ukulele, banjo)
        custom_tuning: Optional custom tuning (comma-separated notes)
    """
    
    # Validate file type
    if not file.filename.lower().endswith('.mid'):
        raise HTTPException(
            status_code=400, 
            detail="Only MIDI files (.mid) are supported"
        )
    
    # Create temporary directory
    temp_dir = tempfile.mkdtemp(prefix="chordconnect_midi_")
    
    try:
        # Save uploaded MIDI file
        midi_path = os.path.join(temp_dir, "input.mid")
        with open(midi_path, "wb") as buffer:
            shutil.copyfileobj(file.file, buffer)
        
        print(f"📁 Saved MIDI file: {midi_path}")
        
        # Convert MIDI to tablature
        print("🎸 Converting MIDI to tablature...")
        tablature_data = convert_midi_to_tablature(midi_path, instrument)
        
        # Prepare response
        response_data = {
            "success": True,
            "instrument": instrument,
            "custom_tuning": custom_tuning,
            "tablature": tablature_data,
            "processing_id": str(uuid.uuid4())
        }
        
        print("✅ MIDI conversion completed successfully")
        return JSONResponse(content=response_data)
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        raise HTTPException(status_code=500, detail=f"MIDI processing failed: {str(e)}")
    finally:
        # Clean up temporary files
        try:
            shutil.rmtree(temp_dir)
            print(f"🧹 Cleaned up temporary directory: {temp_dir}")
        except Exception as e:
            print(f"⚠️ Failed to clean up temp directory: {e}")

@app.get("/instruments")
async def get_supported_instruments():
    """Get list of supported instruments"""
    return {
        "instruments": [
            {"id": "guitar", "name": "Guitar", "strings": 6},
            {"id": "bass", "name": "Bass Guitar", "strings": 4},
            {"id": "ukulele", "name": "Ukulele", "strings": 4},
            {"id": "banjo", "name": "Banjo", "strings": 5}
        ]
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000) 