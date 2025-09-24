import os
import hashlib
import tempfile
from pathlib import Path
from typing import Optional, Tuple
import logging

logger = logging.getLogger(__name__)

def validate_audio_file(file_path: Path, max_size: int = 50 * 1024 * 1024) -> Tuple[bool, str]:
    """
    Validate audio file for processing
    
    Args:
        file_path: Path to the audio file
        max_size: Maximum file size in bytes
        
    Returns:
        Tuple of (is_valid, error_message)
    """
    try:
        # Check if file exists
        if not file_path.exists():
            return False, "File does not exist"
        
        # Check file size
        file_size = file_path.stat().st_size
        if file_size > max_size:
            return False, f"File size ({file_size} bytes) exceeds maximum allowed size ({max_size} bytes)"
        
        # Check if file is readable
        if not os.access(file_path, os.R_OK):
            return False, "File is not readable"
        
        return True, ""
        
    except Exception as e:
        return False, f"Error validating file: {str(e)}"

def generate_file_hash(file_path: Path) -> str:
    """Generate SHA-256 hash of file for caching"""
    try:
        hash_sha256 = hashlib.sha256()
        with open(file_path, "rb") as f:
            for chunk in iter(lambda: f.read(4096), b""):
                hash_sha256.update(chunk)
        return hash_sha256.hexdigest()
    except Exception as e:
        logger.error(f"Error generating file hash: {e}")
        return ""

def create_temp_file(prefix: str = "chordconnect_", suffix: str = "") -> Path:
    """Create a temporary file and return its path"""
    try:
        temp_file = tempfile.NamedTemporaryFile(
            prefix=prefix,
            suffix=suffix,
            delete=False
        )
        temp_path = Path(temp_file.name)
        temp_file.close()
        return temp_path
    except Exception as e:
        logger.error(f"Error creating temp file: {e}")
        raise

def cleanup_temp_files(*file_paths: Path) -> None:
    """Clean up temporary files"""
    for file_path in file_paths:
        try:
            if file_path.exists():
                file_path.unlink()
                logger.debug(f"Cleaned up temp file: {file_path}")
        except Exception as e:
            logger.warning(f"Could not clean up temp file {file_path}: {e}")

def format_file_size(size_bytes: int) -> str:
    """Format file size in human-readable format"""
    if size_bytes == 0:
        return "0B"
    
    size_names = ["B", "KB", "MB", "GB"]
    i = 0
    while size_bytes >= 1024 and i < len(size_names) - 1:
        size_bytes /= 1024.0
        i += 1
    
    return f"{size_bytes:.1f}{size_names[i]}"

def get_audio_duration(file_path: Path) -> Optional[float]:
    """Get audio file duration in seconds"""
    try:
        import librosa
        duration = librosa.get_duration(path=str(file_path))
        return duration
    except Exception as e:
        logger.error(f"Error getting audio duration: {e}")
        return None

def sanitize_filename(filename: str) -> str:
    """Sanitize filename for safe file operations"""
    import re
    # Remove or replace unsafe characters
    sanitized = re.sub(r'[<>:"/\\|?*]', '_', filename)
    # Limit length
    if len(sanitized) > 255:
        name, ext = os.path.splitext(sanitized)
        sanitized = name[:255-len(ext)] + ext
    return sanitized 