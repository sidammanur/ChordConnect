# iOS App Setup Guide - ChordConnect Audio Processing

## Overview

This guide will help you set up the ChordConnect iOS app with the Python audio processing pipeline. The app uses a hybrid architecture where Swift calls Python scripts for audio processing.

## Prerequisites

- macOS 12.0 or later
- Xcode 14.0 or later
- Python 3.8 or later
- iOS device or simulator for testing

## Step-by-Step Setup

### 1. Install Python Dependencies

```bash
# Run the installation script
./install.sh

# Or manually install dependencies
python3 setup_python_dependencies.py
```

### 2. Test the Python Processor

```bash
# Run the integration tests
python3 test_ios_integration.py

# Run the demo
python3 demo.py
```

### 3. Build the iOS App

1. **Open Xcode Project**:
   ```bash
   open ChordConnect.xcodeproj
   ```

2. **Select Target Device**:
   - Choose your iOS device or simulator
   - Ensure the deployment target is iOS 15.0 or later

3. **Build the Project**:
   - Press `⌘+B` to build
   - Fix any compilation errors (see troubleshooting below)

### 4. Copy Python Scripts to App Bundle

After building the app, copy the Python scripts to the app bundle:

```bash
# Run the copy script
./copy_python_script.sh
```

This ensures the Python scripts are available when the app runs.

## Architecture Overview

### Swift Components

- **`PythonAudioProcessor.swift`**: Bridge between Swift and Python
- **`AudioProcessor.swift`**: Main audio processing interface
- **`ProcessingView.swift`**: UI for audio processing

### Python Components

- **`simple_audio_processor.py`**: Simplified MIDI to tablature converter
- **`audio_processor.py`**: Full audio to tablature converter (with audio analysis)

### Data Flow

```
iOS App (SwiftUI)
    ↓ (Process call)
Python Script
    ↓ (JSON output)
Tablature Data
    ↓ (Swift parsing)
iOS UI Display
```

## Troubleshooting

### Common Compilation Errors

#### 1. "Cannot find 'Process' in scope"

**Solution**: The `Process` class is part of Foundation. Make sure you have:
```swift
import Foundation
```

#### 2. "Invalid redeclaration of 'AudioProcessingError'"

**Solution**: Remove the duplicate enum definition from `PythonAudioProcessor.swift`. The error is already defined in `AudioProcessor.swift`.

#### 3. "Python script not found"

**Solution**: 
1. Build the app first
2. Run `./copy_python_script.sh`
3. Ensure the script is in the app bundle

### Runtime Issues

#### 1. Python Process Fails

**Check**:
- Python 3 is installed and accessible
- Required dependencies are installed
- Script path is correct

**Debug**:
```bash
# Test Python script directly
python3 simple_audio_processor.py demo_midi.mid guitar
```

#### 2. JSON Parsing Errors

**Check**:
- Python script outputs valid JSON
- Swift parsing logic matches JSON structure

**Debug**:
```bash
# Check JSON output
python3 simple_audio_processor.py demo_midi.mid guitar | python3 -m json.tool
```

#### 3. App Crashes During Processing

**Check**:
- Memory usage (large audio files)
- Process timeout
- File permissions

**Debug**:
- Add more logging to `PythonAudioProcessor.swift`
- Check console output in Xcode

## Testing the Integration

### 1. Unit Tests

```bash
# Test Python processor
python3 test_ios_integration.py

# Test JSON output
python3 simple_audio_processor.py demo_midi.mid guitar
```

### 2. Integration Tests

1. **Build and run the app**
2. **Import an audio file** (MP3, WAV, etc.)
3. **Select an instrument** (Guitar, Bass, Ukulele, Banjo)
4. **Start processing**
5. **Verify tablature generation**

### 3. Debug Mode

Enable debug logging in `PythonAudioProcessor.swift`:

```swift
// Add these print statements for debugging
print("🔧 Using Python script: \(scriptPath)")
print("📄 Python output: \(outputString)")
```

## Performance Optimization

### 1. Background Processing

The app processes audio in the background to maintain UI responsiveness:

```swift
DispatchQueue.global(qos: .userInitiated).async {
    // Audio processing here
}
```

### 2. Progress Updates

The app shows real-time progress:

```swift
await MainActor.run {
    progress = 0.5
    currentStep = "Converting audio..."
}
```

### 3. Memory Management

- Large audio files are processed in chunks
- Temporary files are cleaned up automatically
- JSON data is streamed to avoid memory issues

## File Structure

```
ChordConnect/
├── ChordConnect/
│   ├── Models/
│   │   ├── AudioProcessor.swift
│   │   ├── PythonAudioProcessor.swift
│   │   └── TablatureModel.swift
│   ├── Views/
│   │   └── ProcessingView.swift
│   └── Resources/
│       ├── audio_processor.py
│       └── simple_audio_processor.py
├── simple_audio_processor.py
├── test_ios_integration.py
└── copy_python_script.sh
```

## Advanced Configuration

### 1. Custom Python Path

If you need to use a different Python installation:

```swift
process.executableURL = URL(fileURLWithPath: "/path/to/your/python3")
```

### 2. Custom Script Location

If the script is in a different location:

```swift
// Add custom path to getPythonScriptPath()
let customPath = "/path/to/your/script.py"
if FileManager.default.fileExists(atPath: customPath) {
    return customPath
}
```

### 3. Environment Variables

Set environment variables for the Python process:

```swift
process.environment = [
    "PYTHONPATH": "/path/to/python/packages",
    "CHORDCONNECT_DEBUG": "1"
]
```

## Monitoring and Logging

### 1. Console Output

Check Xcode console for:
- Python script execution
- JSON parsing results
- Error messages

### 2. File System

Monitor temporary files:
```bash
# Check temp directory
ls -la /tmp/chordconnect_*
```

### 3. Performance Metrics

Track processing time and memory usage in Xcode's Instruments.

## Deployment Considerations

### 1. App Store Distribution

- Python scripts must be included in the app bundle
- All dependencies must be bundled
- Test on multiple devices

### 2. Code Signing

- Ensure Python scripts are properly signed
- Handle entitlements for file access

### 3. Size Optimization

- Use the simplified processor for smaller app size
- Compress Python scripts if needed

## Support and Debugging

### 1. Enable Debug Logging

```bash
export CHORDCONNECT_DEBUG=1
```

### 2. Check System Logs

```bash
# Check system logs for Python errors
log show --predicate 'process == "python3"' --last 1h
```

### 3. Test Individual Components

```bash
# Test Python script
python3 simple_audio_processor.py test.mid guitar

# Test Swift bridge
# Add debug prints to PythonAudioProcessor.swift
```

---

**Note**: This setup provides a robust foundation for audio processing in iOS. For production use, consider additional error handling, security measures, and performance optimization. 