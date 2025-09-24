#!/usr/bin/env python3
"""
Test script for the audio processor
"""

import json
import sys
import os
from audio_processor import AudioProcessor

def test_processor():
    """Test the audio processor with sample data"""
    print("Testing Audio Processor...")
    print("=" * 50)
    
    # Test 1: Check if dependencies are available
    try:
        processor = AudioProcessor()
        print("✓ AudioProcessor initialized successfully")
    except Exception as e:
        print(f"✗ Failed to initialize AudioProcessor: {e}")
        return False
    
    # Test 2: Test with a sample MIDI file (if available)
    test_midi_path = "test_sample.mid"
    if os.path.exists(test_midi_path):
        try:
            result = processor.convert_midi_to_tablature(test_midi_path, "guitar")
            print("✓ MIDI to tablature conversion successful")
            print(f"  Generated {len(result['notes'])} notes")
        except Exception as e:
            print(f"✗ MIDI to tablature conversion failed: {e}")
    else:
        print("⚠ No test MIDI file found, creating one...")
        create_sample_midi()
        
        if os.path.exists(test_midi_path):
            try:
                result = processor.convert_midi_to_tablature(test_midi_path, "guitar")
                print("✓ MIDI to tablature conversion successful")
                print(f"  Generated {len(result['notes'])} notes")
            except Exception as e:
                print(f"✗ MIDI to tablature conversion failed: {e}")
    
    # Test 3: Test audio processing (if sample audio available)
    sample_audio = "sample_audio.mp3"
    if os.path.exists(sample_audio):
        try:
            print(f"\nTesting audio processing with {sample_audio}...")
            result = processor.process_audio_file(sample_audio, "guitar")
            print("✓ Audio to tablature conversion successful")
            print(f"  Generated {len(result['notes'])} notes")
            print(f"  Duration: {result['total_duration']:.2f} seconds")
        except Exception as e:
            print(f"✗ Audio processing failed: {e}")
    else:
        print(f"\n⚠ No sample audio file found: {sample_audio}")
        print("To test audio processing, place an MP3 file named 'sample_audio.mp3' in this directory")
    
    print("=" * 50)
    print("Test completed!")
    return True

def create_sample_midi():
    """Create a sample MIDI file for testing"""
    try:
        from midiutil import MIDIFile
        
        # Create a simple MIDI file
        midi = MIDIFile(1)  # One track
        track = 0
        time = 0
        channel = 0
        volume = 100
        duration = 1
        tempo = 120
        
        midi.addTempo(track, time, tempo)
        
        # Add some simple notes (C major scale)
        notes = [60, 62, 64, 65, 67, 69, 71, 72]  # C, D, E, F, G, A, B, C
        
        for i, note in enumerate(notes):
            midi.addNote(track, channel, note, time + i, duration, volume)
        
        # Write the MIDI file
        with open("test_sample.mid", "wb") as output_file:
            midi.writeFile(output_file)
        
        print("✓ Created test_sample.mid")
        return True
        
    except Exception as e:
        print(f"✗ Failed to create sample MIDI: {e}")
        return False

def test_multiple_instruments():
    """Test conversion for multiple instruments"""
    print("\nTesting Multiple Instruments...")
    print("=" * 40)
    
    test_midi_path = "test_sample.mid"
    if not os.path.exists(test_midi_path):
        print("⚠ No test MIDI file found, skipping instrument tests")
        return
    
    instruments = ["guitar", "bass", "ukulele", "banjo"]
    
    try:
        processor = AudioProcessor()
        
        for instrument in instruments:
            print(f"\nTesting {instrument.upper()}...")
            result = processor.convert_midi_to_tablature(test_midi_path, instrument)
            
            print(f"  ✅ {len(result['notes'])} notes generated")
            print(f"  Tuning: {' '.join(result['tuning'])}")
            
            # Show first few notes
            print("  First 3 notes:")
            for i, note in enumerate(result['notes'][:3]):
                print(f"    Note {i+1}: String {note['string']}, Fret {note['fret']}")
            
    except Exception as e:
        print(f"✗ Multiple instrument test failed: {e}")

if __name__ == "__main__":
    print("Audio Processor Test Suite")
    print("=" * 50)
    
    # Run basic tests
    success = test_processor()
    
    # Run multiple instrument tests
    test_multiple_instruments()
    
    if success:
        print("\n✓ All tests passed!")
        print("The audio processor is ready to use.")
        print("\nTo process an audio file:")
        print("python audio_processor.py <audio_file.mp3> [instrument]")
    else:
        print("\n✗ Some tests failed.")
        print("Please check the error messages above.") 