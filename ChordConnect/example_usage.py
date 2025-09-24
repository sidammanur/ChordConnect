#!/usr/bin/env python3
"""
Example usage of the ChordConnect audio processor
"""

import json
import sys
import os
from audio_processor import AudioProcessor

def example_mp3_to_tablature():
    """Example: Convert an MP3 file to guitar tablature"""
    print("🎸 Example: MP3 to Guitar Tablature")
    print("=" * 40)
    
    # Check if we have a sample MP3 file
    sample_mp3 = "sample_audio.mp3"
    if not os.path.exists(sample_mp3):
        print(f"⚠ No sample MP3 file found: {sample_mp3}")
        print("Please place an MP3 file named 'sample_audio.mp3' in this directory")
        return
    
    try:
        # Initialize processor
        processor = AudioProcessor()
        
        # Convert MP3 to tablature
        print(f"Processing {sample_mp3}...")
        result = processor.process_audio_file(sample_mp3, "guitar")
        
        # Display results
        print(f"✅ Conversion successful!")
        print(f"   Generated {len(result['notes'])} notes")
        print(f"   Duration: {result['total_duration']:.2f} seconds")
        print(f"   Tempo: {result['tempo']} BPM")
        print(f"   Tuning: {' '.join(result['tuning'])}")
        
        # Show first few notes
        print("\nFirst 5 notes:")
        for i, note in enumerate(result['notes'][:5]):
            print(f"   Note {i+1}: String {note['string']}, Fret {note['fret']}, "
                  f"Time {note['start_time']:.2f}s, Duration {note['duration']:.2f}s")
        
        # Save result to JSON
        output_file = "example_output.json"
        with open(output_file, 'w') as f:
            json.dump(result, f, indent=2)
        print(f"\n💾 Results saved to {output_file}")
        
    except Exception as e:
        print(f"❌ Error: {e}")

def example_midi_to_tablature():
    """Example: Convert a MIDI file to tablature"""
    print("\n🎹 Example: MIDI to Bass Tablature")
    print("=" * 40)
    
    # Check if we have a sample MIDI file
    sample_midi = "test_sample.mid"
    if not os.path.exists(sample_midi):
        print(f"⚠ No sample MIDI file found: {sample_midi}")
        print("Run test_audio_processor.py first to create a sample MIDI file")
        return
    
    try:
        # Initialize processor
        processor = AudioProcessor()
        
        # Convert MIDI to bass tablature
        print(f"Processing {sample_midi} for bass...")
        result = processor.convert_midi_to_tablature(sample_midi, "bass")
        
        # Display results
        print(f"✅ Conversion successful!")
        print(f"   Generated {len(result['notes'])} notes")
        print(f"   Duration: {result['total_duration']:.2f} seconds")
        print(f"   Tuning: {' '.join(result['tuning'])}")
        
        # Show all notes
        print("\nAll notes:")
        for i, note in enumerate(result['notes']):
            print(f"   Note {i+1}: String {note['string']}, Fret {note['fret']}, "
                  f"Time {note['start_time']:.2f}s, Duration {note['duration']:.2f}s")
        
        # Save result to JSON
        output_file = "bass_example_output.json"
        with open(output_file, 'w') as f:
            json.dump(result, f, indent=2)
        print(f"\n💾 Results saved to {output_file}")
        
    except Exception as e:
        print(f"❌ Error: {e}")

def example_multiple_instruments():
    """Example: Convert the same MIDI to different instruments"""
    print("\n🎼 Example: Same MIDI, Different Instruments")
    print("=" * 50)
    
    sample_midi = "test_sample.mid"
    if not os.path.exists(sample_midi):
        print(f"⚠ No sample MIDI file found: {sample_midi}")
        return
    
    instruments = ["guitar", "bass", "ukulele", "banjo"]
    
    try:
        processor = AudioProcessor()
        
        for instrument in instruments:
            print(f"\nProcessing for {instrument.upper()}...")
            result = processor.convert_midi_to_tablature(sample_midi, instrument)
            
            print(f"   ✅ {len(result['notes'])} notes generated")
            print(f"   Tuning: {' '.join(result['tuning'])}")
            
            # Save individual results
            output_file = f"{instrument}_output.json"
            with open(output_file, 'w') as f:
                json.dump(result, f, indent=2)
            print(f"   💾 Saved to {output_file}")
            
    except Exception as e:
        print(f"❌ Error: {e}")

def main():
    """Run all examples"""
    print("🎸 ChordConnect Audio Processor Examples")
    print("=" * 50)
    print("This script demonstrates how to use the audio processor")
    print("")
    
    # Example 1: MP3 to Guitar Tablature
    example_mp3_to_tablature()
    
    # Example 2: MIDI to Bass Tablature
    example_midi_to_tablature()
    
    # Example 3: Multiple Instruments
    example_multiple_instruments()
    
    print("\n" + "=" * 50)
    print("🎉 All examples completed!")
    print("\nGenerated files:")
    for file in ["example_output.json", "bass_example_output.json", 
                 "guitar_output.json", "bass_output.json", 
                 "ukulele_output.json", "banjo_output.json"]:
        if os.path.exists(file):
            print(f"   📄 {file}")

if __name__ == "__main__":
    main() 