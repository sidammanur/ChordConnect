# ChordConnect Backend API

A FastAPI backend that converts audio files to tablature using [Basic Pitch](https://github.com/spotify/basic-pitch) and [Tuttut](https://github.com/natecdr/tuttut).

## 🎯 Features

- **Audio to MIDI**: Uses Spotify's Basic Pitch for high-quality audio transcription
- **MIDI to Tablature**: Uses Tuttut for accurate tablature generation
- **Multiple Instruments**: Support for guitar, bass, ukulele, and banjo
- **RESTful API**: Clean, documented endpoints
- **Docker Support**: Easy deployment and scaling
- **Health Monitoring**: Built-in health checks and monitoring

## 🏗️ Architecture

```
Audio File (MP3/WAV/etc.) → Basic Pitch → MIDI → Tuttut → Tablature JSON
```

## 🚀 Quick Start

### Prerequisites

- Docker installed
- Python 3.11+ (for local development)

### Local Development

1. **Clone and setup**:
   ```bash
   cd backend
   pip install -r requirements.txt
   ```

2. **Run locally**:
   ```bash
   python main.py
   ```

3. **Or use Docker**:
   ```bash
   ./deploy.sh
   ```

### API Endpoints

#### Health Check
```bash
GET /health
```

#### Convert Audio to Tablature
```bash
POST /convert-audio
Content-Type: multipart/form-data

Parameters:
- file: Audio file (MP3, WAV, FLAC, M4A, OGG)
- instrument: Target instrument (guitar, bass, ukulele, banjo)
- custom_tuning: Optional custom tuning (comma-separated notes)
```

#### Convert MIDI to Tablature
```bash
POST /convert-midi
Content-Type: multipart/form-data

Parameters:
- file: MIDI file (.mid)
- instrument: Target instrument
- custom_tuning: Optional custom tuning
```

#### Get Supported Instruments
```bash
GET /instruments
```

## 📖 API Documentation

Once running, visit:
- **Interactive Docs**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

## 🐳 Docker Deployment

### Local Docker
```bash
# Build and run
./deploy.sh

# Or manually:
docker build -t chordconnect-backend .
docker run -d --name chordconnect-backend -p 8000:8000 chordconnect-backend
```

### Cloud Deployment

#### Heroku
```bash
# Install Heroku CLI
heroku create chordconnect-backend
heroku container:push web
heroku container:release web
```

#### Railway
```bash
# Connect your GitHub repo
# Railway will auto-deploy from Dockerfile
```

#### Render
```bash
# Connect your GitHub repo
# Set build command: docker build -t chordconnect-backend .
# Set start command: docker run -p $PORT:8000 chordconnect-backend
```

#### AWS Lambda
```bash
# Use AWS Lambda Container Image
# Deploy via AWS CLI or Console
```

## 🔧 Configuration

### Environment Variables

- `PORT`: Server port (default: 8000)
- `CORS_ORIGINS`: Allowed CORS origins (default: "*")

### Supported Audio Formats

- MP3
- WAV
- FLAC
- M4A
- OGG

### Supported Instruments

- **Guitar** (6 strings)
- **Bass** (4 strings)
- **Ukulele** (4 strings)
- **Banjo** (5 strings)

## 📊 Response Format

### Success Response
```json
{
  "success": true,
  "instrument": "guitar",
  "custom_tuning": null,
  "tablature": {
    "name": "Generated Tablature",
    "instrument": "guitar",
    "tempo": 120.0,
    "time_signature": "4/4",
    "notes": [
      {
        "string": 1,
        "fret": 3,
        "start_time": 0.0,
        "duration": 0.5,
        "velocity": 80,
        "note": "G",
        "octave": 4
      }
    ],
    "total_notes": 1,
    "raw_tablature": "e|---3---|"
  },
  "processing_id": "uuid-here"
}
```

### Error Response
```json
{
  "detail": "Error message here"
}
```

## 🔍 Monitoring

### Health Check
```bash
curl http://localhost:8000/health
```

Response:
```json
{
  "status": "healthy",
  "basic_pitch_loaded": true,
  "version": "1.0.0"
}
```

### Logs
```bash
# Docker logs
docker logs chordconnect-backend

# Local logs
tail -f logs/app.log
```

## 🛠️ Development

### Running Tests
```bash
pytest tests/
```

### Code Formatting
```bash
black .
isort .
```

### Type Checking
```bash
mypy .
```

## 🔒 Security Considerations

- **File Upload Limits**: Configure maximum file size
- **Rate Limiting**: Implement request throttling
- **Authentication**: Add API key or OAuth
- **CORS**: Configure allowed origins in production
- **Input Validation**: All inputs are validated
- **Error Handling**: No sensitive data in error messages

## 🚨 Troubleshooting

### Common Issues

1. **Basic Pitch Model Loading**
   ```bash
   # Check if model is loaded
   curl http://localhost:8000/health
   ```

2. **Tuttut Not Found**
   ```bash
   # Ensure tuttut is installed
   pip install tuttut
   ```

3. **Audio Processing Errors**
   ```bash
   # Check ffmpeg installation
   ffmpeg -version
   ```

4. **Memory Issues**
   ```bash
   # Increase Docker memory limit
   docker run -m 4g chordconnect-backend
   ```

### Performance Tips

- **Model Caching**: Basic Pitch model is loaded once at startup
- **File Cleanup**: Temporary files are automatically cleaned up
- **Timeout Handling**: 60-second timeout for tablature conversion
- **Error Recovery**: Graceful handling of conversion failures

## 📈 Scaling

### Horizontal Scaling
- Use load balancer with multiple instances
- Implement Redis for session management
- Add database for result caching

### Vertical Scaling
- Increase Docker memory limits
- Use larger instance types
- Optimize model loading

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🙏 Acknowledgments

- [Spotify Basic Pitch](https://github.com/spotify/basic-pitch) for audio-to-MIDI conversion
- [Tuttut](https://github.com/natecdr/tuttut) for MIDI-to-tablature conversion
- FastAPI for the excellent web framework 