#!/usr/bin/env python3
"""
Simple test script for the ChordConnect API
"""

import requests
import json
from pathlib import Path
import tempfile
import numpy as np
import soundfile as sf

def create_test_audio():
    """Create a simple test audio file"""
    # Generate a simple sine wave
    sample_rate = 44100
    duration = 2.0  # 2 seconds
    frequency = 440  # A4 note
    
    t = np.linspace(0, duration, int(sample_rate * duration), False)
    audio = np.sin(2 * np.pi * frequency * t)
    
    # Create temporary file
    temp_file = tempfile.NamedTemporaryFile(suffix='.wav', delete=False)
    sf.write(temp_file.name, audio, sample_rate)
    return temp_file.name

def test_health_endpoint():
    """Test the health endpoint"""
    try:
        response = requests.get("http://localhost:8000/")
        print(f"Health check: {response.status_code}")
        print(f"Response: {response.json()}")
        return response.status_code == 200
    except Exception as e:
        print(f"Health check failed: {e}")
        return False

def test_audio_conversion():
    """Test the audio conversion endpoint"""
    try:
        # Create test audio file
        test_audio_path = create_test_audio()
        
        # Prepare the request
        url = "http://localhost:8000/convert-audio-to-tablature"
        
        with open(test_audio_path, 'rb') as audio_file:
            files = {'audio_file': ('test_audio.wav', audio_file, 'audio/wav')}
            response = requests.post(url, files=files)
        
        print(f"Audio conversion: {response.status_code}")
        
        if response.status_code == 200:
            result = response.json()
            print("Success! Tablature generated:")
            print(json.dumps(result, indent=2))
        else:
            print(f"Error: {response.text}")
        
        # Clean up
        Path(test_audio_path).unlink()
        
        return response.status_code == 200
        
    except Exception as e:
        print(f"Audio conversion test failed: {e}")
        return False

def main():
    """Run all tests"""
    print("Testing ChordConnect API...")
    print("=" * 50)
    
    # Test health endpoint
    print("\n1. Testing health endpoint...")
    health_ok = test_health_endpoint()
    
    # Test audio conversion
    print("\n2. Testing audio conversion...")
    conversion_ok = test_audio_conversion()
    
    # Summary
    print("\n" + "=" * 50)
    print("Test Results:")
    print(f"Health endpoint: {'✓ PASS' if health_ok else '✗ FAIL'}")
    print(f"Audio conversion: {'✓ PASS' if conversion_ok else '✗ FAIL'}")
    
    if health_ok and conversion_ok:
        print("\n🎉 All tests passed! The API is working correctly.")
    else:
        print("\n❌ Some tests failed. Check the server logs for details.")

if __name__ == "__main__":
    main() 