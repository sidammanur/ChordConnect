# Quick Installation Guide

## Prerequisites

- Python 3.8 or higher
- pip (Python package installer)
- Git

## Option 1: Quick Start (Recommended)

1. **Clone and setup**:
   ```bash
   git clone <your-repo-url>
   cd ChordConnect-backend
   ```

2. **Run the startup script**:
   ```bash
   ./start.sh
   ```

   This script will:
   - Create a virtual environment
   - Install all dependencies
   - Start the server

3. **Access the API**:
   - Server: http://localhost:8000
   - API Docs: http://localhost:8000/docs
   - Health Check: http://localhost:8000/health

## Option 2: Manual Installation

1. **Create virtual environment**:
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

2. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Start the server**:
   ```bash
   python main.py
   ```

## Option 3: Docker Installation

1. **Build and run with Docker Compose**:
   ```bash
   docker-compose up --build
   ```

2. **Or build manually**:
   ```bash
   docker build -t chordconnect-backend .
   docker run -p 8000:8000 chordconnect-backend
   ```

## Testing the Installation

1. **Test the API**:
   ```bash
   python test_api.py
   ```

2. **Or use curl**:
   ```bash
   # Health check
   curl http://localhost:8000/
   
   # Convert audio (replace with your audio file)
   curl -X POST "http://localhost:8000/convert-audio-to-tablature" \
        -F "audio_file=@your_audio_file.mp3"
   ```

## Troubleshooting

### Common Issues

1. **Port already in use**:
   ```bash
   # Find process using port 8000
   lsof -i :8000
   # Kill the process
   kill -9 <PID>
   ```

2. **Dependencies not found**:
   ```bash
   # Reinstall dependencies
   pip install -r requirements.txt --force-reinstall
   ```

3. **Basic Pitch model download issues**:
   - The model will be downloaded automatically on first use
   - Ensure you have internet connection
   - Check available disk space

4. **Audio processing errors**:
   - Ensure audio file is in supported format
   - Check file size (max 50MB)
   - Verify audio file is not corrupted

### System Requirements

- **RAM**: Minimum 2GB, Recommended 4GB+
- **Storage**: At least 1GB free space
- **CPU**: Multi-core recommended for faster processing

### Supported Audio Formats

- MP3 (.mp3)
- WAV (.wav)
- M4A (.m4a)
- AAC (.aac)
- FLAC (.flac)
- OGG (.ogg)

## Next Steps

1. **Configure for production**:
   - Update CORS settings in `config.py`
   - Set proper environment variables
   - Configure SSL/TLS

2. **Integrate with iOS app**:
   - Use the Swift example in `ios_integration_example.swift`
   - Update the base URL for your server

3. **Monitor and scale**:
   - Add logging
   - Implement rate limiting
   - Set up monitoring

## Support

If you encounter issues:

1. Check the logs in the terminal
2. Verify all dependencies are installed
3. Ensure audio files are in supported formats
4. Check network connectivity for model downloads 