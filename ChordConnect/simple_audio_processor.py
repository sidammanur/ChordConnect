#!/usr/bin/env python3
"""
Simplified Audio Processor for ChordConnect
Focuses on MIDI to tablature conversion
"""

import json
import sys
import os
from pathlib import Path
from typing import Dict, List, Any
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

try:
    import mido
    from mido import MidiFile
    from midiutil import MIDIFile
except ImportError as e:
    logger.error(f"Missing required dependencies: {e}")
    logger.error("Please run: pip install mido midiutil")
    sys.exit(1)

class SimpleAudioProcessor:
    def __init__(self):
        pass
    
    def convert_midi_to_tablature(self, midi_path: str, instrument: str = "guitar") -> Dict[str, Any]:
        """
        Convert MIDI file to tablature
        
        Args:
            midi_path: Path to the MIDI file
            instrument: Target instrument (guitar, bass, ukulele, banjo)
            
        Returns:
            Dictionary containing tablature data
        """
        try:
            logger.info(f"Converting {midi_path} to tablature for {instrument}...")
            
            # Read MIDI file
            midi_data = MidiFile(midi_path)
            
            # Extract notes and timing information
            notes = self._extract_notes_from_midi(midi_data)
            
            # Convert to tablature format
            tablature_data = self._convert_notes_to_tablature(notes, instrument)
            
            logger.info(f"Tablature conversion completed")
            return tablature_data
            
        except Exception as e:
            logger.error(f"Failed to convert MIDI to tablature: {e}")
            raise
    
    def _extract_notes_from_midi(self, midi_data: MidiFile) -> List[Dict[str, Any]]:
        """Extract note information from MIDI file"""
        notes = []
        tempo = 120.0  # Default tempo
        ticks_per_beat = 480  # Default MIDI resolution
        
        # Convert ticks to seconds
        def ticks_to_seconds(ticks):
            return (ticks / ticks_per_beat) * (60.0 / tempo)
        
        current_time = 0.0
        active_notes = {}  # Track active notes by note number
        
        for track in midi_data.tracks:
            for msg in track:
                # Update time
                current_time += ticks_to_seconds(msg.time)
                
                if msg.type == 'set_tempo':
                    tempo = mido.tempo2bpm(msg.tempo)
                elif msg.type == 'note_on' and msg.velocity > 0:
                    # Note start
                    active_notes[msg.note] = {
                        'note': msg.note,
                        'start_time': current_time,
                        'velocity': msg.velocity,
                        'channel': msg.channel
                    }
                elif msg.type == 'note_off' or (msg.type == 'note_on' and msg.velocity == 0):
                    # Note end
                    if msg.note in active_notes:
                        note_info = active_notes[msg.note]
                        note_info['duration'] = current_time - note_info['start_time']
                        notes.append(note_info)
                        del active_notes[msg.note]
        
        # Add any remaining active notes with default duration
        for note_info in active_notes.values():
            note_info['duration'] = 0.5  # Default duration
            notes.append(note_info)
        
        # Filter out notes with very short duration
        notes = [note for note in notes if note['duration'] > 0.1]
        
        return notes
    
    def _convert_notes_to_tablature(self, notes: List[Dict[str, Any]], instrument: str) -> Dict[str, Any]:
        """Convert MIDI notes to tablature format"""
        
        # Define instrument tunings
        tunings = {
            'guitar': ['E', 'A', 'D', 'G', 'B', 'E'],
            'bass': ['E', 'A', 'D', 'G'],
            'ukulele': ['G', 'C', 'E', 'A'],
            'banjo': ['G', 'D', 'G', 'B', 'D']
        }
        
        tuning = tunings.get(instrument.lower(), tunings['guitar'])
        tablature_notes = []
        
        for note_info in notes:
            midi_note = note_info['note']
            note_name = self._midi_note_to_name(midi_note)
            
            # Find optimal string and fret position
            string, fret = self._find_optimal_position(midi_note, tuning, instrument)
            
            tablature_note = {
                'string': string,
                'fret': fret,
                'start_time': note_info['start_time'],
                'duration': note_info['duration'],
                'velocity': note_info['velocity'],
                'note': note_name,
                'octave': (midi_note // 12) - 1,
                'technique': 'normal'
            }
            
            tablature_notes.append(tablature_note)
        
        # Sort by start time
        tablature_notes.sort(key=lambda x: x['start_time'])
        
        # Calculate total duration
        total_duration = max([note['start_time'] + note['duration'] for note in tablature_notes]) if tablature_notes else 0.0
        
        return {
            'notes': tablature_notes,
            'instrument': instrument,
            'tuning': tuning,
            'total_duration': total_duration,
            'tempo': 120.0,  # Default tempo
            'time_signature': '4/4'  # Default time signature
        }
    
    def _midi_note_to_name(self, midi_note: int) -> str:
        """Convert MIDI note number to note name"""
        note_names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
        return note_names[midi_note % 12]
    
    def _find_optimal_position(self, midi_note: int, tuning: List[str], instrument: str) -> tuple:
        """Find the optimal string and fret position for a MIDI note"""
        
        # Convert tuning strings to MIDI note numbers
        tuning_notes = [self._note_name_to_midi(note) for note in tuning]
        
        best_string = 1
        best_fret = 0
        best_score = float('inf')
        
        # Try each string
        for string_index, open_string_note in enumerate(tuning_notes):
            string_number = string_index + 1
            semitones_from_open = midi_note - open_string_note
            
            # Check if this position is playable
            if 0 <= semitones_from_open <= 12:  # Max 12 frets for playability
                score = self._calculate_playability_score(
                    position=(string_number, semitones_from_open),
                    instrument=instrument
                )
                
                if score < best_score:
                    best_score = score
                    best_string = string_number
                    best_fret = semitones_from_open
        
        return best_string, best_fret
    
    def _note_name_to_midi(self, note_name: str) -> int:
        """Convert note name to MIDI note number"""
        note_names = ['C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B']
        base_octave = 4  # Middle octave
        
        if note_name in note_names:
            return note_names.index(note_name) + (base_octave * 12)
        
        return 60  # Default to middle C
    
    def _calculate_playability_score(self, position: tuple, instrument: str) -> int:
        """Calculate how playable a position is"""
        string, fret = position
        score = 0
        
        # Prefer lower frets
        if fret <= 5:
            score += 10
        elif fret <= 8:
            score += 5
        else:
            score += 1
        
        # Prefer middle strings for better tone
        if instrument == 'guitar':
            middle_string = 3
        elif instrument == 'bass':
            middle_string = 2
        else:
            middle_string = 2
        
        distance_from_middle = abs(string - middle_string)
        score += (6 - distance_from_middle) * 2
        
        # Prefer open strings when possible
        if fret == 0:
            score += 3
        
        return score

def main():
    """Main function for command-line usage"""
    if len(sys.argv) < 2:
        print("Usage: python simple_audio_processor.py <midi_file> [instrument]")
        print("Instruments: guitar, bass, ukulele, banjo")
        sys.exit(1)
    
    midi_path = sys.argv[1]
    instrument = sys.argv[2] if len(sys.argv) > 2 else "guitar"
    
    if not os.path.exists(midi_path):
        print(f"Error: MIDI file not found: {midi_path}")
        sys.exit(1)
    
    try:
        processor = SimpleAudioProcessor()
        result = processor.convert_midi_to_tablature(midi_path, instrument)
        
        # Output JSON result
        print(json.dumps(result, indent=2))
        
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main() 