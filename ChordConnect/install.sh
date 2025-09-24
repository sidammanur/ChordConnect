#!/bin/bash

# ChordConnect Installation Script
# This script sets up the Python dependencies and tests the audio processor

set -e  # Exit on any error

echo "🎸 ChordConnect Installation Script"
echo "=================================="
echo ""

# Check if Python 3 is installed
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.8 or later."
    echo "   Visit: https://www.python.org/downloads/"
    exit 1
fi

echo "✅ Python 3 found: $(python3 --version)"

# Check if pip is installed
if ! command -v pip3 &> /dev/null; then
    echo "❌ pip3 is not installed. Please install pip."
    exit 1
fi

echo "✅ pip3 found: $(pip3 --version)"

# Install Python dependencies
echo ""
echo "📦 Installing Python dependencies..."
python3 setup_python_dependencies.py

# Test the audio processor
echo ""
echo "🧪 Testing audio processor..."
python3 test_audio_processor.py

echo ""
echo "🎉 Installation complete!"
echo ""
echo "Next steps:"
echo "1. Open ChordConnect.xcodeproj in Xcode"
echo "2. Build and run the project (⌘+R)"
echo "3. Import an audio file and convert to tablature"
echo ""
echo "For help, see README.md" 