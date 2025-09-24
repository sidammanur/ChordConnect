#!/usr/bin/env python3
"""
Simple Enhanced Audio Processor
Converts audio files to tablature using proper audio analysis
"""

import os
import sys
import json
import tempfile
import numpy as np
import librosa
import mido
from mido import MidiFile, Message, MetaMessage
from typing import Dict, List, Any, Optional
import warnings
warnings.filterwarnings('ignore')

class SimpleEnhancedProcessor:
    def __init__(self):
        self.temp_dir = tempfile.mkdtemp()
        
    def process_audio_to_tablature(self, audio_path: str, instrument: str, custom_tuning: List[str] = None) -> Dict[str, Any]:
        """
        Convert audio file to tablature using enhanced audio analysis
        """
        try:
            print(f"🎵 Processing audio: {audio_path}")
            print(f"🎸 Instrument: {instrument}")
            
            # Step 1: Analyze audio and extract pitch information
            pitches = self._analyze_audio(audio_path)
            if len(pitches) == 0:
                raise Exception("No pitch information found in audio")
            
            print(f"✅ Found {len(pitches)} pitch events")
            
            # Step 2: Convert pitches to MIDI notes
            midi_notes = self._pitches_to_midi_notes(pitches)
            if len(midi_notes) == 0:
                raise Exception("No MIDI notes generated")
            
            print(f"✅ Generated {len(midi_notes)} MIDI notes")
            
            # Step 3: Convert MIDI notes to tablature
            tablature = self._midi_notes_to_tablature(midi_notes, instrument, custom_tuning)
            if not tablature:
                raise Exception("Failed to convert MIDI notes to tablature")
            
            print(f"✅ Created tablature with {len(tablature.get('notes', []))} notes")
            
            # Clean up temp files
            self._cleanup_temp_files()
            
            return tablature
            
        except Exception as e:
            print(f"❌ Error processing audio: {str(e)}")
            self._cleanup_temp_files()
            raise
    
    def _analyze_audio(self, audio_path: str) -> List[tuple]:
        """
        Analyze audio and extract pitch information using librosa
        """
        try:
            print("🎹 Analyzing audio for pitch information...")
            
            # Load audio
            y, sr = librosa.load(audio_path, sr=22050)
            
            # Extract pitch using librosa's piptrack
            pitches, magnitudes = librosa.piptrack(y=y, sr=sr, threshold=0.1)
            
            # Find the most prominent pitch at each time step
            pitch_events = []
            time_steps = librosa.frames_to_time(np.arange(pitches.shape[1]), sr=sr)
            
            for i, time in enumerate(time_steps):
                # Get the pitch with the highest magnitude at this time
                pitch_idx = np.argmax(magnitudes[:, i])
                pitch = pitches[pitch_idx, i]
                magnitude = magnitudes[pitch_idx, i]
                
                # Only include pitches above a certain threshold
                if pitch > 0 and magnitude > 0.1:
                    pitch_events.append((time, pitch, magnitude))
            
            # Group consecutive pitches into notes
            notes = self._group_pitches_into_notes(pitch_events)
            
            return notes
            
        except Exception as e:
            print(f"❌ Error in audio analysis: {str(e)}")
            return []
    
    def _group_pitches_into_notes(self, pitch_events: List[tuple]) -> List[tuple]:
        """
        Group consecutive pitches into musical notes
        """
        if not pitch_events:
            return []
        
        notes = []
        current_note = None
        
        for time, pitch, magnitude in pitch_events:
            # Convert frequency to MIDI note number
            midi_note = int(round(12 * np.log2(pitch / 440) + 69))
            
            if current_note is None:
                # Start a new note
                current_note = {
                    'start_time': time,
                    'pitch': midi_note,
                    'magnitude': magnitude
                }
            elif abs(midi_note - current_note['pitch']) <= 1:
                # Continue the same note
                current_note['magnitude'] = max(current_note['magnitude'], magnitude)
            else:
                # End current note and start new one
                if current_note['start_time'] < time:
                    notes.append((
                        current_note['start_time'],
                        time,
                        current_note['pitch'],
                        current_note['magnitude']
                    ))
                
                current_note = {
                    'start_time': time,
                    'pitch': midi_note,
                    'magnitude': magnitude
                }
        
        # Add the last note
        if current_note:
            notes.append((
                current_note['start_time'],
                pitch_events[-1][0] + 0.1,  # End time
                current_note['pitch'],
                current_note['magnitude']
            ))
        
        return notes
    
    def _pitches_to_midi_notes(self, pitch_notes: List[tuple]) -> List[Dict]:
        """
        Convert pitch information to MIDI notes
        """
        midi_notes = []
        
        for start_time, end_time, pitch, magnitude in pitch_notes:
            # Calculate velocity based on magnitude
            velocity = min(127, max(40, int(magnitude * 100)))
            
            # Ensure pitch is in valid MIDI range
            if 21 <= pitch <= 108:  # MIDI note range
                midi_notes.append({
                    'note': pitch,
                    'start_time': start_time,
                    'duration': end_time - start_time,
                    'velocity': velocity
                })
        
        return midi_notes
    
    def _midi_notes_to_tablature(self, midi_notes: List[Dict], instrument: str, custom_tuning: List[str] = None) -> Optional[Dict[str, Any]]:
        """
        Convert MIDI notes to tablature format
        """
        try:
            # Get instrument tuning
            tuning = self._get_instrument_tuning(instrument, custom_tuning)
            
            tablature_notes = []
            
            for note_info in midi_notes:
                midi_note = note_info['note']
                start_time = note_info['start_time']
                duration = note_info['duration']
                velocity = note_info['velocity']
                
                # Find optimal string/fret position
                string, fret = self._find_optimal_position(midi_note, tuning, instrument)
                
                # Get note name
                note_name = self._get_note_name(midi_note)
                octave = (midi_note // 12) - 1
                
                tablature_note = {
                    'string': string,
                    'fret': fret,
                    'start_time': start_time,
                    'duration': duration,
                    'velocity': velocity,
                    'note': note_name,
                    'octave': octave,
                    'technique': 'normal'
                }
                
                tablature_notes.append(tablature_note)
            
            return {
                'instrument': instrument,
                'tuning': tuning,
                'tempo': 120,
                'notes': tablature_notes,
                'total_notes': len(tablature_notes)
            }
            
        except Exception as e:
            print(f"❌ Error converting notes to tablature: {str(e)}")
            return None
    
    def _get_instrument_tuning(self, instrument: str, custom_tuning: List[str] = None) -> List[str]:
        """
        Get tuning for the specified instrument
        """
        if custom_tuning:
            return custom_tuning
        
        tunings = {
            'guitar': ['E2', 'A2', 'D3', 'G3', 'B3', 'E4'],
            'bass': ['E1', 'A1', 'D2', 'G2'],
            'ukulele': ['C4', 'E4', 'G4', 'A4'],
            'banjo': ['D3', 'G3', 'B3', 'D4', 'G4']
        }
        
        return tunings.get(instrument, ['E2', 'A2', 'D3', 'G3', 'B3', 'E4'])
    
    def _find_optimal_position(self, midi_note: int, tuning: List[str], instrument: str) -> tuple:
        """
        Find optimal string/fret position for a MIDI note
        """
        # Convert tuning to MIDI note numbers
        tuning_notes = [self._note_name_to_midi(note) for note in tuning]
        
        best_string = 1
        best_fret = 0
        best_score = float('inf')
        
        for string_idx, open_string_note in enumerate(tuning_notes):
            string_num = string_idx + 1
            semitones_from_open = midi_note - open_string_note
            
            # Check if this position is playable
            if 0 <= semitones_from_open <= 12:
                score = self._calculate_playability_score(string_num, semitones_from_open, instrument)
                
                if score < best_score:
                    best_score = score
                    best_string = string_num
                    best_fret = semitones_from_open
        
        return best_string, best_fret
    
    def _calculate_playability_score(self, string: int, fret: int, instrument: str) -> float:
        """
        Calculate playability score for a position
        """
        score = 0
        
        # Prefer lower frets
        if fret <= 5:
            score += 10
        elif fret <= 8:
            score += 5
        else:
            score += 1
        
        # Prefer middle strings for better tone
        string_count = self._get_string_count(instrument)
        middle_string = string_count // 2
        distance_from_middle = abs(string - middle_string)
        score += (string_count - distance_from_middle) * 2
        
        # Prefer open strings when possible
        if fret == 0:
            score += 3
        
        return score
    
    def _get_string_count(self, instrument: str) -> int:
        """
        Get number of strings for instrument
        """
        counts = {
            'guitar': 6,
            'bass': 4,
            'ukulele': 4,
            'banjo': 5
        }
        return counts.get(instrument, 6)
    
    def _note_name_to_midi(self, note_name: str) -> int:
        """
        Convert note name to MIDI note number
        """
        note_names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
        
        # Parse note name (e.g., "E2", "A4")
        if len(note_name) >= 2:
            note = note_name[:-1]
            octave = int(note_name[-1])
            
            if note in note_names:
                note_idx = note_names.index(note)
                return note_idx + (octave + 1) * 12
        
        return 60  # Default to middle C
    
    def _get_note_name(self, midi_note: int) -> str:
        """
        Convert MIDI note number to note name
        """
        note_names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
        return note_names[midi_note % 12]
    
    def _cleanup_temp_files(self):
        """
        Clean up temporary files
        """
        try:
            import shutil
            if os.path.exists(self.temp_dir):
                shutil.rmtree(self.temp_dir)
        except Exception as e:
            print(f"Warning: Could not clean up temp files: {e}")

def main():
    """
    Main function for testing
    """
    if len(sys.argv) < 3:
        print("Usage: python simple_enhanced_processor.py <audio_file> <instrument> [custom_tuning]")
        sys.exit(1)
    
    audio_file = sys.argv[1]
    instrument = sys.argv[2]
    custom_tuning = sys.argv[3:] if len(sys.argv) > 3 else None
    
    processor = SimpleEnhancedProcessor()
    
    try:
        result = processor.process_audio_to_tablature(audio_file, instrument, custom_tuning)
        print(json.dumps(result, indent=2))
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main() 