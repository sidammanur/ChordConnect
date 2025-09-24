# ChordConnect Backend

A FastAPI backend service that converts audio files to guitar tablature using Basic Pitch and Tuttut.

## Features

- **Audio to MIDI Conversion**: Uses Spotify's Basic Pitch for accurate audio-to-MIDI conversion
- **MIDI to Tablature**: Converts MIDI data to guitar tablature using Tuttut
- **RESTful API**: Clean FastAPI endpoints for iOS app integration
- **File Upload Support**: Accepts various audio formats (MP3, WAV, M4A, etc.)
- **CORS Support**: Configured for iOS app communication
- **Error Handling**: Comprehensive error handling and validation

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd ChordConnect-backend
```

2. Create a virtual environment:
```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

3. Install dependencies:
```bash
pip install -r requirements.txt
```

## Usage

### Running the Server

```bash
python main.py
```

Or using uvicorn directly:
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

The server will be available at `http://localhost:8000`

### API Documentation

Once running, visit:
- **Interactive API docs**: `http://localhost:8000/docs`
- **ReDoc documentation**: `http://localhost:8000/redoc`

## API Endpoints

### Health Check
- `GET /` - Basic health check
- `GET /health` - Detailed health status

### Audio Processing
- `POST /convert-audio-to-tablature` - Convert audio file to tablature

#### Example Request
```bash
curl -X POST "http://localhost:8000/convert-audio-to-tablature" \
     -H "accept: application/json" \
     -H "Content-Type: multipart/form-data" \
     -F "audio_file=@your_audio_file.mp3"
```

#### Example Response
```json
{
  "success": true,
  "message": "Audio successfully converted to tablature",
  "tablature": {
    "format": "text",
    "raw_tablature": "e|---0---0---0---0---|\nB|---0---0---0---0---|\nG|---0---0---0---0---|\nD|---2---2---2---2---|\nA|---2---2---2---2---|\nE|---0---0---0---0---|"
  },
  "metadata": {
    "audio": {
      "duration": 3.5,
      "sample_rate": 44100,
      "format": ".mp3",
      "file_size": 1024000
    },
    "processing": {
      "pipeline": "audio -> midi -> tablature",
      "basic_pitch_version": "1.0.0",
      "tuttut_version": "0.1.0"
    },
    "tablature": {
      "format": "text",
      "instrument": "guitar",
      "tuning": ["E2", "A2", "D3", "G3", "B3", "E4"]
    }
  }
}
```

## Supported Audio Formats

- MP3 (.mp3)
- WAV (.wav)
- M4A (.m4a)
- AAC (.aac)
- FLAC (.flac)
- OGG (.ogg)

## Configuration

Create a `.env` file in the project root to customize settings:

```env
# Server Settings
HOST=0.0.0.0
PORT=8000
DEBUG=false

# File Upload Settings
MAX_FILE_SIZE=52428800  # 50MB in bytes

# CORS Settings (for production)
ALLOWED_ORIGINS=["https://your-ios-app.com"]
```

## Architecture

The application follows a modular architecture:

```
ChordConnect-backend/
├── main.py              # FastAPI application and endpoints
├── audio_processor.py   # Core audio processing pipeline
├── models.py           # Pydantic models for validation
├── config.py           # Application configuration
├── utils.py            # Utility functions
└── requirements.txt    # Python dependencies
```

### Processing Pipeline

1. **Audio Upload**: Accept audio file via multipart form data
2. **Validation**: Check file type, size, and format
3. **Audio Loading**: Load audio using librosa
4. **MIDI Conversion**: Convert audio to MIDI using Basic Pitch
5. **Tablature Generation**: Convert MIDI to tablature using Tuttut
6. **Response**: Return structured JSON with tablature and metadata

## Dependencies

### Core Dependencies
- **FastAPI**: Web framework for building APIs
- **Basic Pitch**: Audio to MIDI conversion (Spotify)
- **Tuttut**: MIDI to tablature conversion
- **librosa**: Audio processing and analysis
- **numpy**: Numerical computing
- **soundfile**: Audio file I/O

### Development Dependencies
- **uvicorn**: ASGI server
- **python-multipart**: File upload handling
- **pydantic**: Data validation
- **python-dotenv**: Environment variable management

## Error Handling

The API includes comprehensive error handling:

- **400 Bad Request**: Invalid file type, size, or format
- **500 Internal Server Error**: Processing errors
- **422 Unprocessable Entity**: Validation errors

## iOS Integration

For iOS app integration, use the following Swift code:

```swift
import Foundation

func convertAudioToTablature(audioFileURL: URL) async throws -> TablatureResponse {
    let url = URL(string: "http://localhost:8000/convert-audio-to-tablature")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    
    let boundary = UUID().uuidString
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
    
    var body = Data()
    
    // Add file data
    body.append("--\(boundary)\r\n".data(using: .utf8)!)
    body.append("Content-Disposition: form-data; name=\"audio_file\"; filename=\"\(audioFileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
    body.append("Content-Type: audio/mpeg\r\n\r\n".data(using: .utf8)!)
    body.append(try Data(contentsOf: audioFileURL))
    body.append("\r\n".data(using: .utf8)!)
    body.append("--\(boundary)--\r\n".data(using: .utf8)!)
    
    request.httpBody = body
    
    let (data, _) = try await URLSession.shared.data(for: request)
    return try JSONDecoder().decode(TablatureResponse.self, from: data)
}
```

## Development

### Running Tests
```bash
# Install test dependencies
pip install pytest pytest-asyncio

# Run tests
pytest
```

### Code Formatting
```bash
# Install formatting tools
pip install black isort

# Format code
black .
isort .
```

## Production Deployment

For production deployment, consider:

1. **Environment Variables**: Configure proper CORS origins
2. **File Size Limits**: Adjust based on your requirements
3. **Error Logging**: Implement proper logging
4. **Rate Limiting**: Add rate limiting for API endpoints
5. **SSL/TLS**: Use HTTPS in production
6. **Load Balancing**: For high traffic applications

## License

[Add your license information here]

## Contributing

[Add contribution guidelines here]