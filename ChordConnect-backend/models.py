from pydantic import BaseModel, Field
from typing import Dict, Any, List, Optional

class TablatureResponse(BaseModel):
    """Response model for tablature conversion"""
    success: bool = Field(..., description="Whether the conversion was successful")
    message: str = Field(..., description="Human-readable message")
    tablature: Dict[str, Any] = Field(..., description="The generated tablature data")
    metadata: Dict[str, Any] = Field(..., description="Additional metadata about the conversion")

class ErrorResponse(BaseModel):
    """Error response model"""
    success: bool = Field(default=False, description="Always false for errors")
    error: str = Field(..., description="Error message")
    details: Optional[Dict[str, Any]] = Field(default=None, description="Additional error details")

class AudioMetadata(BaseModel):
    """Metadata about the processed audio"""
    duration: float = Field(..., description="Audio duration in seconds")
    sample_rate: int = Field(..., description="Audio sample rate")
    format: str = Field(..., description="Audio format")
    file_size: int = Field(..., description="File size in bytes")

class TablatureMetadata(BaseModel):
    """Metadata about the generated tablature"""
    instrument: str = Field(..., description="Target instrument")
    tuning: List[str] = Field(..., description="String tuning")
    tempo: Optional[float] = Field(None, description="Tempo in BPM")
    key: Optional[str] = Field(None, description="Musical key")
    time_signature: Optional[str] = Field(None, description="Time signature")
    total_measures: int = Field(..., description="Total number of measures") 