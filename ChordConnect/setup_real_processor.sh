#!/bin/bash

echo "🎵 Setting up Real Audio Processor with basic-pitch and tuttut"
echo "================================================================"

# Check if Python 3 is available
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3 first."
    exit 1
fi

echo "✅ Python 3 found: $(python3 --version)"

# Check if pip is available
if ! command -v pip3 &> /dev/null; then
    echo "❌ pip3 is not installed. Please install pip3 first."
    exit 1
fi

echo "✅ pip3 found: $(pip3 --version)"

# Install dependencies
echo ""
echo "📦 Installing dependencies..."
pip3 install -r requirements.txt

if [ $? -eq 0 ]; then
    echo "✅ Dependencies installed successfully"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

# Test the real audio processor
echo ""
echo "🧪 Testing the real audio processor..."

# Create a test audio file if none exists
if [ ! -f "test_audio.mp3" ] && [ ! -f "test_audio.wav" ]; then
    echo "📝 Creating test audio file..."
    python3 -c "
import numpy as np
import soundfile as sf

# Create a simple test audio (440 Hz sine wave)
sample_rate = 22050
duration = 3.0
t = np.linspace(0, duration, int(sample_rate * duration))
audio = np.sin(2 * np.pi * 440 * t) * 0.3

# Save as WAV
sf.write('test_audio.wav', audio, sample_rate)
print('✅ Created test_audio.wav')
"
fi

# Test with different instruments
echo ""
echo "🎸 Testing with different instruments..."

for instrument in "guitar" "bass" "ukulele" "banjo"; do
    echo "Testing $instrument..."
    python3 real_audio_processor.py test_audio.wav $instrument
    if [ $? -eq 0 ]; then
        echo "✅ $instrument test passed"
    else
        echo "❌ $instrument test failed"
    fi
    echo ""
done

echo "🎉 Setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Build the iOS app: xcodebuild -project ChordConnect.xcodeproj -scheme ChordConnect build"
echo "2. Copy scripts to app bundle: ./copy_python_script.sh"
echo "3. Run the app and test with real audio files"
echo ""
echo "🎵 The app will now use the real basic-pitch and tuttut libraries!" 