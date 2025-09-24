#!/usr/bin/env python3
"""
Test script to simulate iOS app integration
"""

import json
import sys
import os
from simple_audio_processor import SimpleAudioProcessor

def test_ios_integration():
    """Test the integration as if called from iOS app"""
    print("🧪 Testing iOS Integration")
    print("=" * 40)
    
    # Test with demo MIDI file
    test_file = "demo_midi.mid"
    if not os.path.exists(test_file):
        print(f"❌ Test file not found: {test_file}")
        print("Run demo.py first to create the test file")
        return False
    
    try:
        # Simulate iOS app call
        processor = SimpleAudioProcessor()
        
        # Test different instruments
        instruments = ["guitar", "bass", "ukulele", "banjo"]
        
        for instrument in instruments:
            print(f"\n🎼 Testing {instrument.upper()}...")
            
            # This is what the iOS app would call
            result = processor.convert_midi_to_tablature(test_file, instrument)
            
            # Verify the result structure matches what iOS expects
            required_keys = ["notes", "instrument", "tuning", "total_duration", "tempo", "time_signature"]
            missing_keys = [key for key in required_keys if key not in result]
            
            if missing_keys:
                print(f"❌ Missing keys: {missing_keys}")
                return False
            
            # Verify notes structure
            if "notes" in result and len(result["notes"]) > 0:
                note = result["notes"][0]
                note_keys = ["string", "fret", "start_time", "duration", "velocity", "note", "octave", "technique"]
                missing_note_keys = [key for key in note_keys if key not in note]
                
                if missing_note_keys:
                    print(f"❌ Missing note keys: {missing_note_keys}")
                    return False
            
            print(f"✅ {instrument} test passed")
            print(f"   Generated {len(result['notes'])} notes")
            print(f"   Duration: {result['total_duration']:.2f} seconds")
            print(f"   Tuning: {' '.join(result['tuning'])}")
        
        print("\n🎉 All iOS integration tests passed!")
        return True
        
    except Exception as e:
        print(f"❌ iOS integration test failed: {e}")
        return False

def test_json_output():
    """Test JSON output format"""
    print("\n📄 Testing JSON Output Format")
    print("=" * 40)
    
    try:
        processor = SimpleAudioProcessor()
        result = processor.convert_midi_to_tablature("demo_midi.mid", "guitar")
        
        # Convert to JSON and back to test serialization
        json_string = json.dumps(result, indent=2)
        parsed_result = json.loads(json_string)
        
        # Verify the parsed result matches the original
        if result == parsed_result:
            print("✅ JSON serialization/deserialization works correctly")
            print(f"📄 JSON length: {len(json_string)} characters")
            return True
        else:
            print("❌ JSON serialization/deserialization failed")
            return False
            
    except Exception as e:
        print(f"❌ JSON test failed: {e}")
        return False

def main():
    """Run all integration tests"""
    print("🎸 iOS Integration Test Suite")
    print("=" * 50)
    
    # Test iOS integration
    integration_success = test_ios_integration()
    
    # Test JSON output
    json_success = test_json_output()
    
    print("\n" + "=" * 50)
    if integration_success and json_success:
        print("🎉 All tests passed! iOS integration is ready.")
        print("\nThe Python processor is compatible with the iOS app.")
    else:
        print("❌ Some tests failed. Please check the errors above.")

if __name__ == "__main__":
    main() 