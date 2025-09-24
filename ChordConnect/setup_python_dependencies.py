#!/usr/bin/env python3
"""
Setup script for ChordConnect Python dependencies.
This script installs the required Python libraries for audio processing.
"""

import subprocess
import sys
import os

def install_package(package):
    """Install a Python package using pip."""
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", package])
        print(f"✓ Successfully installed {package}")
        return True
    except subprocess.CalledProcessError as e:
        print(f"✗ Failed to install {package}: {e}")
        return False

def main():
    """Install all required Python packages."""
    print("Setting up Python dependencies for ChordConnect...")
    print("=" * 50)
    
    # List of required packages (simplified)
    packages = [
        "librosa>=0.10.0",
        "numpy>=1.21.0",
        "midiutil>=1.2.1",
        "mido>=1.2.10",
        "pathlib2>=2.3.7"
    ]
    
    success_count = 0
    total_packages = len(packages)
    
    for package in packages:
        if install_package(package):
            success_count += 1
    
    print("=" * 50)
    print(f"Installation complete: {success_count}/{total_packages} packages installed successfully")
    
    if success_count == total_packages:
        print("✓ All dependencies installed successfully!")
        print("You can now use ChordConnect with audio-to-tablature conversion.")
        print("\nTo test the audio processor:")
        print("python test_audio_processor.py")
        print("\nTo process an audio file:")
        print("python audio_processor.py <audio_file.mp3> [instrument]")
    else:
        print("⚠ Some packages failed to install. Please check the errors above.")
        print("You may need to install them manually or check your Python environment.")

if __name__ == "__main__":
    main() 