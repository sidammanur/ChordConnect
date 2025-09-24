#!/usr/bin/env python3
"""
Demo script for ChordConnect audio processor
Shows how to convert audio files to tablature
"""

import json
import os
from audio_processor import AudioProcessor

def demo_midi_processing():
    """Demo MIDI to tablature conversion"""
    print("🎸 ChordConnect Demo")
    print("=" * 50)
    
    # Create a simple MIDI file for demo
    create_demo_midi()
    
    processor = AudioProcessor()
    
    # Test with different instruments
    instruments = ["guitar", "bass", "ukulele", "banjo"]
    
    for instrument in instruments:
        print(f"\n🎼 Converting to {instrument.upper()} tablature...")
        
        try:
            result = processor.convert_midi_to_tablature("demo_midi.mid", instrument)
            
            print(f"✅ Success! Generated {len(result['notes'])} notes")
            print(f"   Tuning: {' '.join(result['tuning'])}")
            print(f"   Duration: {result['total_duration']:.2f} seconds")
            
            # Show the notes
            print("   Notes:")
            for i, note in enumerate(result['notes'][:5]):  # Show first 5 notes
                print(f"     {i+1}. String {note['string']}, Fret {note['fret']}, "
                      f"Time {note['start_time']:.1f}s, Note {note['note']}")
            
            # Save result
            output_file = f"demo_{instrument}.json"
            with open(output_file, 'w') as f:
                json.dump(result, f, indent=2)
            print(f"   💾 Saved to {output_file}")
            
        except Exception as e:
            print(f"❌ Error: {e}")

def create_demo_midi():
    """Create a demo MIDI file with a simple melody"""
    try:
        from midiutil import MIDIFile
        
        # Create MIDI file
        midi = MIDIFile(1)
        track = 0
        time = 0
        channel = 0
        volume = 100
        tempo = 120
        
        midi.addTempo(track, time, tempo)
        
        # Simple melody: C major scale
        notes = [
            (60, 0.5),   # C
            (62, 0.5),   # D
            (64, 0.5),   # E
            (65, 0.5),   # F
            (67, 0.5),   # G
            (69, 0.5),   # A
            (71, 0.5),   # B
            (72, 1.0),   # C (higher)
        ]
        
        current_time = 0
        for note, duration in notes:
            midi.addNote(track, channel, note, current_time, duration, volume)
            current_time += duration
        
        # Write the file
        with open("demo_midi.mid", "wb") as output_file:
            midi.writeFile(output_file)
        
        print("✓ Created demo_midi.mid with C major scale")
        
    except Exception as e:
        print(f"✗ Failed to create demo MIDI: {e}")

def demo_audio_processing():
    """Demo audio file processing (if sample available)"""
    sample_audio = "sample_audio.mp3"
    
    if os.path.exists(sample_audio):
        print(f"\n🎵 Processing audio file: {sample_audio}")
        
        processor = AudioProcessor()
        
        try:
            result = processor.process_audio_file(sample_audio, "guitar")
            
            print(f"✅ Audio processing successful!")
            print(f"   Generated {len(result['notes'])} notes")
            print(f"   Duration: {result['total_duration']:.2f} seconds")
            print(f"   Tempo: {result['tempo']} BPM")
            
            # Save result
            with open("demo_audio_result.json", 'w') as f:
                json.dump(result, f, indent=2)
            print("   💾 Saved to demo_audio_result.json")
            
        except Exception as e:
            print(f"❌ Audio processing failed: {e}")
    else:
        print(f"\n⚠ No sample audio file found: {sample_audio}")
        print("To test audio processing, place an MP3 file named 'sample_audio.mp3' in this directory")

def main():
    """Run the demo"""
    print("🎸 ChordConnect Audio Processor Demo")
    print("=" * 50)
    print("This demo shows how to convert MIDI files to tablature")
    print("for different instruments.")
    print("")
    
    # Demo MIDI processing
    demo_midi_processing()
    
    # Demo audio processing (if available)
    demo_audio_processing()
    
    print("\n" + "=" * 50)
    print("🎉 Demo completed!")
    print("\nGenerated files:")
    for file in ["demo_guitar.json", "demo_bass.json", "demo_ukulele.json", "demo_banjo.json"]:
        if os.path.exists(file):
            print(f"   📄 {file}")
    
    print("\nTo process your own audio file:")
    print("python audio_processor.py <your_audio.mp3> [instrument]")

if __name__ == "__main__":
    main() 