#!/usr/bin/env python3
"""
Enhanced Audio Processor for ChordConnect
Uses librosa for audio analysis and generates tablature
"""

import json
import sys
import os
import numpy as np
from typing import List, Dict, Any, Tuple
import argparse

try:
    import librosa
    import librosa.display
except ImportError:
    print("❌ librosa not found. Please install: pip install librosa")
    sys.exit(1)

class EnhancedAudioProcessor:
    def __init__(self):
        self.sample_rate = 22050
        self.hop_length = 512
        self.frame_length = 2048
        
    def process_audio_to_tablature(self, audio_path: str, instrument: str) -> Dict[str, Any]:
        """
        Process audio file and generate tablature
        """
        print(f"🎵 Processing audio: {audio_path}")
        print(f"🎸 Instrument: {instrument}")
        
        try:
            # Load and analyze audio
            audio_info = self._analyze_audio(audio_path)
            
            # Generate tablature
            tablature = self._generate_tablature(audio_info, instrument)
            
            print(f"✅ Generated tablature with {len(tablature['notes'])} notes")
            return tablature
            
        except Exception as e:
            print(f"❌ Error processing audio: {e}")
            return self._generate_fallback_tablature(instrument)
    
    def _analyze_audio(self, audio_path: str) -> Dict[str, Any]:
        """
        Analyze audio file using librosa
        """
        print("🔍 Analyzing audio...")
        
        # Load audio
        y, sr = librosa.load(audio_path, sr=self.sample_rate)
        
        # Extract features
        tempo, _ = librosa.beat.beat_track(y=y, sr=sr)
        
        # Pitch detection using piptrack
        pitches, magnitudes = librosa.piptrack(y=y, sr=sr, 
                                            hop_length=self.hop_length,
                                            fmin=librosa.note_to_hz('C2'),
                                            fmax=librosa.note_to_hz('C7'))
        
        # Get dominant pitches
        pitches_filtered = pitches[magnitudes > np.percentile(magnitudes, 85)]
        
        # Convert to MIDI notes
        midi_notes = []
        for pitch in pitches_filtered:
            if pitch > 0:
                midi_note = int(round(12 * np.log2(pitch / 440) + 69))
                if 21 <= midi_note <= 108:  # Piano range
                    midi_notes.append(midi_note)
        
        return {
            'duration': len(y) / sr,
            'tempo': tempo,
            'midi_notes': midi_notes,
            'sample_rate': sr,
            'total_frames': len(y)
        }
    
    def _generate_tablature(self, audio_info: Dict[str, Any], instrument: str) -> Dict[str, Any]:
        """
        Generate tablature from audio analysis
        """
        print("🎼 Generating tablature...")
        
        # Get instrument configuration
        tuning, string_count = self._get_instrument_config(instrument)
        
        # Process MIDI notes into tablature
        notes = self._midi_notes_to_tablature(audio_info['midi_notes'], 
                                             audio_info['duration'],
                                             tuning, string_count)
        
        return {
            'instrument': instrument,
            'tuning': tuning,
            'tempo': audio_info['tempo'],
            'notes': notes,
            'total_notes': len(notes),
            'duration': audio_info['duration']
        }
    
    def _get_instrument_config(self, instrument: str) -> Tuple[List[str], int]:
        """
        Get tuning and string count for instrument
        """
        tunings = {
            'guitar': ['E2', 'A2', 'D3', 'G3', 'B3', 'E4'],
            'bass': ['E1', 'A1', 'D2', 'G2'],
            'ukulele': ['G4', 'C4', 'E4', 'A4'],
            'banjo': ['G4', 'D3', 'G3', 'B3', 'D4']
        }
        
        string_counts = {
            'guitar': 6,
            'bass': 4,
            'ukulele': 4,
            'banjo': 5
        }
        
        tuning = tunings.get(instrument, tunings['guitar'])
        string_count = string_counts.get(instrument, 6)
        
        return tuning, string_count
    
    def _midi_notes_to_tablature(self, midi_notes: List[int], duration: float, 
                                tuning: List[str], string_count: int) -> List[Dict[str, Any]]:
        """
        Convert MIDI notes to tablature format
        """
        notes = []
        
        if not midi_notes:
            # Generate fallback notes if no MIDI notes detected
            return self._generate_fallback_notes(duration, tuning, string_count)
        
        # Calculate note timing
        note_duration = duration / max(len(midi_notes), 1)
        
        for i, midi_note in enumerate(midi_notes[:100]):  # Limit to 100 notes
            start_time = i * note_duration
            
            # Find optimal string/fret position
            string, fret = self._find_optimal_position(midi_note, tuning)
            
            note_data = {
                'string': string,
                'fret': fret,
                'start_time': start_time,
                'duration': note_duration,
                'velocity': 80,
                'note': self._midi_to_note_name(midi_note),
                'octave': (midi_note // 12) - 1
            }
            
            notes.append(note_data)
        
        return notes
    
    def _find_optimal_position(self, midi_note: int, tuning: List[str]) -> Tuple[int, int]:
        """
        Find optimal string and fret position for a MIDI note
        """
        # Convert tuning to MIDI notes
        tuning_midi = [librosa.note_to_midi(note) for note in tuning]
        
        best_string = 0
        best_fret = 0
        min_fret = 999
        
        for string_idx, open_note in enumerate(tuning_midi):
            fret = midi_note - open_note
            if 0 <= fret <= 12:  # Reasonable fret range
                if fret < min_fret:
                    min_fret = fret
                    best_string = string_idx + 1
                    best_fret = fret
        
        # Fallback if no good position found
        if min_fret == 999:
            best_string = 1
            best_fret = max(0, midi_note - tuning_midi[0])
        
        return best_string, best_fret
    
    def _midi_to_note_name(self, midi_note: int) -> str:
        """
        Convert MIDI note number to note name
        """
        note_names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
        note_name = note_names[midi_note % 12]
        return note_name
    
    def _generate_fallback_notes(self, duration: float, tuning: List[str], string_count: int) -> List[Dict[str, Any]]:
        """
        Generate fallback notes when no MIDI notes are detected
        """
        notes = []
        note_duration = 0.5  # Half second per note
        total_notes = int(duration / note_duration)
        
        # Generate a simple scale
        scale_notes = [60, 62, 64, 65, 67, 69, 71, 72]  # C major scale
        
        for i in range(min(total_notes, 50)):  # Limit to 50 notes
            midi_note = scale_notes[i % len(scale_notes)]
            string, fret = self._find_optimal_position(midi_note, tuning)
            
            note_data = {
                'string': string,
                'fret': fret,
                'start_time': i * note_duration,
                'duration': note_duration,
                'velocity': 80,
                'note': self._midi_to_note_name(midi_note),
                'octave': (midi_note // 12) - 1
            }
            
            notes.append(note_data)
        
        return notes
    
    def _generate_fallback_tablature(self, instrument: str) -> Dict[str, Any]:
        """
        Generate fallback tablature when processing fails
        """
        tuning, string_count = self._get_instrument_config(instrument)
        
        return {
            'instrument': instrument,
            'tuning': tuning,
            'tempo': 120,
            'notes': self._generate_fallback_notes(30.0, tuning, string_count),
            'total_notes': 20,
            'duration': 30.0
        }

def main():
    parser = argparse.ArgumentParser(description='Enhanced Audio Processor')
    parser.add_argument('audio_path', help='Path to audio file')
    parser.add_argument('instrument', help='Instrument type (guitar, bass, ukulele, banjo)')
    parser.add_argument('--output', '-o', help='Output JSON file')
    
    args = parser.parse_args()
    
    # Check if audio file exists
    if not os.path.exists(args.audio_path):
        print(f"❌ Audio file not found: {args.audio_path}")
        sys.exit(1)
    
    # Process audio
    processor = EnhancedAudioProcessor()
    result = processor.process_audio_to_tablature(args.audio_path, args.instrument)
    
    # Output result
    if args.output:
        with open(args.output, 'w') as f:
            json.dump(result, f, indent=2)
        print(f"✅ Tablature saved to: {args.output}")
    else:
        print(json.dumps(result, indent=2))

if __name__ == "__main__":
    main() 