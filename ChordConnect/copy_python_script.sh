#!/bin/bash

# Script to copy the Python audio processor scripts to the app bundle
# This ensures the scripts are available when the app runs

echo "Copying Python scripts to app bundle..."

# Find the app bundle
APP_BUNDLE=$(find . -name "*.app" -type d | head -n 1)

if [ -z "$APP_BUNDLE" ]; then
    echo "No app bundle found. Please build the app first."
    exit 1
fi

echo "Found app bundle: $APP_BUNDLE"

# Copy the enhanced audio processor (priority)
if [ -f "enhanced_audio_processor.py" ]; then
    cp enhanced_audio_processor.py "$APP_BUNDLE/Contents/Resources/"
    echo "✅ Successfully copied enhanced_audio_processor.py to app bundle"
else
    echo "⚠️ enhanced_audio_processor.py not found"
fi

# Copy the real audio processor
if [ -f "real_audio_processor.py" ]; then
    cp real_audio_processor.py "$APP_BUNDLE/Contents/Resources/"
    echo "✅ Successfully copied real_audio_processor.py to app bundle"
else
    echo "⚠️ real_audio_processor.py not found"
fi

# Copy the simplified audio processor
if [ -f "simple_audio_processor.py" ]; then
    cp simple_audio_processor.py "$APP_BUNDLE/Contents/Resources/"
    echo "✅ Successfully copied simple_audio_processor.py to app bundle"
else
    echo "⚠️ simple_audio_processor.py not found"
fi

# Copy the original audio processor
if [ -f "audio_processor.py" ]; then
    cp audio_processor.py "$APP_BUNDLE/Contents/Resources/"
    echo "✅ Successfully copied audio_processor.py to app bundle"
else
    echo "⚠️ audio_processor.py not found"
fi

# Copy the requirements file
if [ -f "requirements.txt" ]; then
    cp requirements.txt "$APP_BUNDLE/Contents/Resources/"
    echo "✅ Successfully copied requirements.txt to app bundle"
else
    echo "⚠️ requirements.txt not found"
fi

echo "🎉 All Python scripts copied to app bundle!"
echo "📱 The app can now access the Python scripts at runtime." 