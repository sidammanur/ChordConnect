# ChordConnect

A powerful iOS app for converting audio files to guitar tablature using advanced AI-powered audio processing.

## Features

- **Real Audio-to-Tablature Conversion**: Convert MP3, WAV, M4A, FLAC, and OGG files to accurate guitar tablature
- **Multiple Instruments**: Support for Guitar, Bass, Ukulele, and Banjo
- **Custom Tunings**: Full support for custom tunings and alternate tunings
- **Advanced Techniques**: Hammer-ons, pull-offs, slides, bends, vibrato, and more
- **Export Options**: Export tablature as PDF, text, or MIDI files
- **Modern UI**: Beautiful, intuitive interface built with SwiftUI

## Audio Processing Pipeline

ChordConnect uses a sophisticated two-stage audio processing pipeline:

1. **MP3 to MIDI**: Uses [basic-pitch](https://github.com/spotify/basic-pitch) by Spotify for accurate audio-to-MIDI conversion
2. **MIDI to Tablature**: Uses [tuttut](https://github.com/natecdr/tuttut) for intelligent MIDI-to-tablature conversion

### How It Works

```
Audio File (MP3/WAV/etc.) 
    ↓ (basic-pitch)
MIDI File
    ↓ (tuttut)
Guitar Tablature
```

## Setup Instructions

### Prerequisites

- macOS 12.0 or later
- Xcode 14.0 or later
- Python 3.8 or later
- pip (Python package manager)

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/ChordConnect.git
cd ChordConnect
```

### 2. Install Python Dependencies

The app requires several Python libraries for audio processing. Run the setup script:

```bash
python3 setup_python_dependencies.py
```

This will install:
- `basic-pitch` - Spotify's audio-to-MIDI conversion library
- `tuttut` - MIDI to tablature conversion library
- `midiutil` - MIDI file manipulation
- `librosa` - Audio analysis library
- `numpy` - Numerical computing
- `tensorflow` - Machine learning framework
- `mido` - MIDI file handling

### 3. Test the Audio Processor

Before building the app, test the Python audio processor:

```bash
python3 test_audio_processor.py
```

This will verify that all dependencies are installed correctly.

### 4. Build the iOS App

1. Open `ChordConnect.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

## Usage

### Converting Audio Files

1. **Launch the App**: Open ChordConnect on your iOS device
2. **Select Audio File**: Tap "Import Audio" and choose an audio file
3. **Choose Instrument**: Select your target instrument (Guitar, Bass, Ukulele, Banjo)
4. **Set Tuning**: Choose standard or custom tuning
5. **Process**: Tap "Convert to Tablature" and wait for processing
6. **Review**: The generated tablature will appear in the editor
7. **Export**: Save or export your tablature

### Supported Audio Formats

- MP3
- WAV
- M4A
- FLAC
- OGG

### Supported Instruments

#### Guitar
- **Standard Tuning**: E A D G B E
- **Drop D**: D A D G B E
- **Open G**: D G D G B D
- **Open D**: D A D F# A D
- **DADGAD**: D A D G A D
- **Half Step Down**: D# G# C# F# A# D#
- **Full Step Down**: D G C F A D

#### Bass
- **Standard Tuning**: E A D G
- **Drop D**: D A D G
- **Half Step Down**: D# G# C# F#
- **Full Step Down**: D G C F

#### Ukulele
- **Standard Tuning**: G C E A
- **Low G**: G C E A
- **Baritone**: D G B E

#### Banjo
- **Standard Tuning**: G D G B D
- **Open G**: G D G B D
- **Double C**: C G C G C

### Advanced Features

#### Custom Tunings
- Create custom tunings for any instrument
- Save and reuse custom tunings
- Import/export tuning configurations

#### Advanced Techniques
- **Hammer-ons**: Smooth transitions between notes
- **Pull-offs**: Descending legato techniques
- **Slides**: Glissando effects
- **Bends**: Pitch bending techniques
- **Vibrato**: Sustained note modulation
- **Palm Muting**: Percussive effects
- **Harmonics**: Natural and artificial harmonics

#### Export Options
- **PDF Export**: High-quality tablature documents
- **Text Export**: Plain text format for sharing
- **MIDI Export**: Export as MIDI file for further editing
- **Guitar Pro**: Export in Guitar Pro format (if available)

## Technical Details

### Architecture

The app uses a hybrid architecture combining Swift and Python:

- **SwiftUI**: Modern iOS user interface
- **Python**: Audio processing pipeline
- **JSON**: Data exchange between Swift and Python
- **Process Communication**: Swift calls Python scripts via subprocess

### Audio Processing Pipeline

1. **Audio Validation**: Check file format and integrity
2. **MP3 to MIDI**: Use basic-pitch for accurate transcription
3. **MIDI Analysis**: Extract note timing and velocity
4. **Tablature Generation**: Convert MIDI notes to fret positions
5. **Optimization**: Choose optimal string/fret combinations
6. **Formatting**: Generate readable tablature notation

### Performance Considerations

- Processing time depends on audio file length and complexity
- Large files (>10 minutes) may take several minutes to process
- The app processes audio in the background to maintain UI responsiveness
- Progress indicators show real-time conversion status

## Troubleshooting

### Common Issues

#### Python Dependencies Not Found
```
Error: Missing required dependencies
```
**Solution**: Run the setup script again:
```bash
python3 setup_python_dependencies.py
```

#### Audio Processing Fails
```
Error: Audio conversion failed
```
**Solutions**:
1. Check that the audio file is not corrupted
2. Ensure the file format is supported
3. Try with a shorter audio file first
4. Check available disk space

#### Model Loading Issues
```
Error: Failed to load basic-pitch model
```
**Solutions**:
1. Ensure TensorFlow is installed correctly
2. Check internet connection for model download
3. Restart the app and try again

### Debug Mode

Enable debug logging by setting the environment variable:
```bash
export CHORDCONNECT_DEBUG=1
```

## Development

### Project Structure

```
ChordConnect/
├── ChordConnect/              # iOS App
│   ├── Models/               # Data models
│   ├── Views/                # SwiftUI views
│   └── Assets.xcassets/      # App resources
├── audio_processor.py        # Python audio processor
├── test_audio_processor.py   # Test script
├── setup_python_dependencies.py  # Dependency installer
└── requirements.txt          # Python dependencies
```

### Adding New Instruments

1. Add instrument definition to `TablatureModel.swift`
2. Update tunings in the Python processor
3. Add instrument-specific processing logic
4. Update the UI to include the new instrument

### Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- [basic-pitch](https://github.com/spotify/basic-pitch) by Spotify for audio-to-MIDI conversion
- [tuttut](https://github.com/natecdr/tuttut) for MIDI-to-tablature conversion
- The open-source community for the excellent libraries used in this project

## Support

For support, please:
1. Check the troubleshooting section above
2. Search existing issues on GitHub
3. Create a new issue with detailed information about your problem

---

**Note**: This app requires significant computational resources for audio processing. For best results, use on devices with adequate processing power and ensure sufficient battery life for longer processing tasks. 