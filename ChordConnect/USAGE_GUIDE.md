# ChordConnect Audio Processing Pipeline - Usage Guide

## Overview

ChordConnect now includes a complete audio processing pipeline that can convert audio files (MP3, WAV, etc.) to guitar tablature using advanced audio analysis techniques. The system uses:

1. **librosa** for audio analysis and pitch detection
2. **MIDI processing** for note extraction and timing
3. **Intelligent tablature generation** with optimal string/fret positioning

## Quick Start

### 1. Install Dependencies

```bash
# Run the installation script
./install.sh

# Or manually install dependencies
python3 setup_python_dependencies.py
```

### 2. Test the System

```bash
# Run the test suite
python3 test_audio_processor.py

# Run the demo
python3 demo.py
```

### 3. Process Your Audio Files

```bash
# Convert an audio file to guitar tablature
python3 audio_processor.py your_song.mp3 guitar

# Convert to different instruments
python3 audio_processor.py your_song.mp3 bass
python3 audio_processor.py your_song.mp3 ukulele
python3 audio_processor.py your_song.mp3 banjo
```

## How It Works

### Audio Processing Pipeline

```
Audio File (MP3/WAV/etc.)
    ↓ (librosa pitch detection)
MIDI Notes
    ↓ (intelligent positioning)
Guitar Tablature
```

### Step-by-Step Process

1. **Audio Loading**: Loads audio file using librosa
2. **Pitch Detection**: Extracts pitch information using librosa's piptrack
3. **Note Extraction**: Converts frequencies to MIDI note numbers
4. **MIDI Generation**: Creates a MIDI file with timing information
5. **Tablature Conversion**: Converts MIDI notes to optimal string/fret positions
6. **JSON Output**: Returns structured tablature data

## Supported Formats

### Input Audio Formats
- MP3
- WAV
- M4A
- FLAC
- OGG

### Output Formats
- JSON (for app integration)
- MIDI (intermediate format)

## Supported Instruments

### Guitar
- **Standard Tuning**: E A D G B E
- **Drop D**: D A D G B E
- **Open G**: D G D G B D
- **Open D**: D A D F# A D
- **DADGAD**: D A D G A D

### Bass
- **Standard Tuning**: E A D G
- **Drop D**: D A D G

### Ukulele
- **Standard Tuning**: G C E A
- **Low G**: G C E A

### Banjo
- **Standard Tuning**: G D G B D
- **Open G**: G D G B D

## API Usage

### Python API

```python
from audio_processor import AudioProcessor

# Initialize processor
processor = AudioProcessor()

# Process audio file
result = processor.process_audio_file("song.mp3", "guitar")

# Access results
print(f"Generated {len(result['notes'])} notes")
print(f"Duration: {result['total_duration']} seconds")
print(f"Tuning: {result['tuning']}")

# Access individual notes
for note in result['notes']:
    print(f"String {note['string']}, Fret {note['fret']}, "
          f"Time {note['start_time']}s, Note {note['note']}")
```

### Command Line API

```bash
# Basic usage
python3 audio_processor.py input.mp3 guitar

# With custom output
python3 audio_processor.py input.mp3 bass > output.json

# Process multiple files
for file in *.mp3; do
    python3 audio_processor.py "$file" guitar > "${file%.mp3}_tab.json"
done
```

## Output Format

The system outputs JSON with the following structure:

```json
{
  "notes": [
    {
      "string": 6,
      "fret": 8,
      "start_time": 0.0,
      "duration": 0.5,
      "velocity": 100,
      "note": "C",
      "octave": 4,
      "technique": "normal"
    }
  ],
  "instrument": "guitar",
  "tuning": ["E", "A", "D", "G", "B", "E"],
  "total_duration": 4.5,
  "tempo": 120.0,
  "time_signature": "4/4"
}
```

## Integration with iOS App

The Python processor is integrated with the iOS app through:

1. **Swift Bridge**: `PythonAudioProcessor.swift` calls the Python script
2. **JSON Communication**: Data is exchanged via JSON format
3. **Process Management**: Swift manages Python subprocess execution

### iOS Integration Example

```swift
let processor = PythonAudioProcessor()
let tablature = try await processor.processAudioFile(audioURL, instrument: .guitar)
```

## Performance Considerations

### Processing Time
- **Short files (< 1 minute)**: 10-30 seconds
- **Medium files (1-5 minutes)**: 1-3 minutes
- **Long files (> 5 minutes)**: 3-10 minutes

### Memory Usage
- **Audio loading**: ~50MB per minute of audio
- **Processing**: ~100MB peak usage
- **Output**: ~1MB per minute of audio

### Optimization Tips
1. Use shorter audio files for testing
2. Process in background threads
3. Show progress indicators for long files
4. Cache results for repeated processing

## Troubleshooting

### Common Issues

#### "Missing required dependencies"
```bash
# Reinstall dependencies
python3 setup_python_dependencies.py
```

#### "Audio file not found"
- Check file path is correct
- Ensure file format is supported
- Verify file permissions

#### "Processing failed"
- Check audio file is not corrupted
- Try with a shorter audio file
- Ensure sufficient disk space

#### "No notes generated"
- Audio may be too quiet or complex
- Try adjusting the pitch detection threshold
- Check if audio contains musical content

### Debug Mode

Enable detailed logging:

```bash
export CHORDCONNECT_DEBUG=1
python3 audio_processor.py input.mp3 guitar
```

## Advanced Usage

### Custom Tuning

You can modify the tunings in `audio_processor.py`:

```python
tunings = {
    'guitar': ['E', 'A', 'D', 'G', 'B', 'E'],
    'custom': ['D', 'A', 'D', 'G', 'A', 'D']  # Add custom tuning
}
```

### Batch Processing

```bash
#!/bin/bash
# Process all MP3 files in a directory
for file in *.mp3; do
    echo "Processing $file..."
    python3 audio_processor.py "$file" guitar > "${file%.mp3}_tab.json"
done
```

### Quality Settings

You can adjust pitch detection sensitivity in `audio_processor.py`:

```python
# Adjust threshold for more/less sensitive detection
threshold = np.percentile(magnitudes, 80)  # 80 = more sensitive, 90 = less sensitive
```

## Examples

### Example 1: Basic Guitar Tablature

```bash
python3 audio_processor.py song.mp3 guitar
```

Output:
```json
{
  "notes": [
    {"string": 6, "fret": 8, "start_time": 0.0, "duration": 0.5, "note": "C"},
    {"string": 6, "fret": 10, "start_time": 0.5, "duration": 0.5, "note": "D"}
  ],
  "instrument": "guitar",
  "tuning": ["E", "A", "D", "G", "B", "E"]
}
```

### Example 2: Bass Tablature

```bash
python3 audio_processor.py bass_line.mp3 bass
```

### Example 3: Ukulele Tablature

```bash
python3 audio_processor.py ukulele_song.mp3 ukulele
```

## Future Enhancements

- **Real-time processing**: Stream audio for live conversion
- **Chord detection**: Identify and display chord diagrams
- **Rhythm analysis**: Detect strumming patterns
- **Multiple tracks**: Separate different instruments
- **Export formats**: PDF, Guitar Pro, MusicXML
- **Cloud processing**: Upload audio for remote processing

## Support

For issues and questions:

1. Check the troubleshooting section above
2. Run the test suite: `python3 test_audio_processor.py`
3. Check the demo: `python3 demo.py`
4. Review the logs for error messages

---

**Note**: This system provides a solid foundation for audio-to-tablature conversion. For production use, consider additional validation, error handling, and quality assurance measures. 