#!/usr/bin/env python3
"""
Audio Processing Pipeline for ChordConnect
Simplified version using librosa for audio analysis
"""

import json
import sys
import os
import tempfile
import subprocess
from pathlib import Path
from typing import Dict, List, Any, Optional
import logging

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

try:
    import librosa
    import numpy as np
    from midiutil import MIDIFile
    import mido
    from mido import MidiFile
except ImportError as e:
    logger.error(f"Missing required dependencies: {e}")
    logger.error("Please run: pip install librosa numpy midiutil mido")
    sys.exit(1)

class AudioProcessor:
    def __init__(self):
        self.temp_dir = None
        
    def create_temp_directory(self):
        """Create temporary directory for processing"""
        self.temp_dir = tempfile.mkdtemp(prefix="chordconnect_")
        logger.info(f"Created temporary directory: {self.temp_dir}")
    
    def cleanup_temp_directory(self):
        """Clean up temporary files"""
        if self.temp_dir and os.path.exists(self.temp_dir):
            import shutil
            shutil.rmtree(self.temp_dir)
            logger.info("Cleaned up temporary directory")
    
    def convert_audio_to_midi(self, audio_path: str) -> str:
        """
        Convert audio file to MIDI using librosa for pitch detection
        
        Args:
            audio_path: Path to the input audio file
            
        Returns:
            Path to the generated MIDI file
        """
        try:
            logger.info(f"Converting {audio_path} to MIDI...")
            
            # Load audio file
            y, sr = librosa.load(audio_path, sr=22050)
            
            # Extract pitch using librosa
            pitches, magnitudes = librosa.piptrack(y=y, sr=sr)
            
            # Create MIDI file
            audio_name = Path(audio_path).stem
            midi_path = os.path.join(self.temp_dir, f"{audio_name}.mid")
            
            # Convert pitch data to MIDI notes
            notes = self._extract_notes_from_pitch(pitches, magnitudes, sr)
            
            # Create MIDI file
            self._create_midi_file(notes, midi_path)
            
            logger.info(f"MIDI file created: {midi_path}")
            return midi_path
            
        except Exception as e:
            logger.error(f"Failed to convert audio to MIDI: {e}")
            raise
    
    def _extract_notes_from_pitch(self, pitches, magnitudes, sr):
        """Extract notes from pitch data"""
        notes = []
        frame_time = librosa.frames_to_time(np.arange(pitches.shape[1]), sr=sr)
        
        # Find peaks in magnitude
        threshold = np.percentile(magnitudes, 80)
        
        for frame_idx in range(pitches.shape[1]):
            frame_pitches = pitches[:, frame_idx]
            frame_magnitudes = magnitudes[:, frame_idx]
            
            # Find notes above threshold
            strong_notes = frame_magnitudes > threshold
            
            for freq_idx in np.where(strong_notes)[0]:
                freq = frame_pitches[freq_idx]
                if freq > 0:
                    # Convert frequency to MIDI note
                    midi_note = int(round(12 * np.log2(freq / 440) + 69))
                    
                    # Ensure note is in reasonable range
                    if 21 <= midi_note <= 108:  # Piano range
                        notes.append({
                            'note': midi_note,
                            'start_time': frame_time[frame_idx],
                            'duration': 0.5,  # Default duration
                            'velocity': 80,
                            'channel': 0
                        })
        
        return notes
    
    def _create_midi_file(self, notes, midi_path):
        """Create MIDI file from notes"""
        midi = MIDIFile(1)  # One track
        track = 0
        time = 0
        channel = 0
        tempo = 120
        
        midi.addTempo(track, time, tempo)
        
        for note_info in notes:
            midi.addNote(
                track, channel, 
                note_info['note'], 
                note_info['start_time'], 
                note_info['duration'], 
                note_info['velocity']
            )
        
        with open(midi_path, 'wb') as output_file:
            midi.writeFile(output_file)
    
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
    
    def process_audio_file(self, audio_path: str, instrument: str = "guitar") -> Dict[str, Any]:
        """
        Complete pipeline: Audio -> MIDI -> Tablature
        
        Args:
            audio_path: Path to the input audio file
            instrument: Target instrument for tablature
            
        Returns:
            Dictionary containing complete tablature data
        """
        try:
            # Setup
            self.create_temp_directory()
            
            # Step 1: Convert audio to MIDI
            midi_path = self.convert_audio_to_midi(audio_path)
            
            # Step 2: Convert MIDI to Tablature
            tablature_data = self.convert_midi_to_tablature(midi_path, instrument)
            
            # Add metadata
            audio_name = Path(audio_path).stem
            tablature_data['name'] = audio_name
            tablature_data['created_at'] = str(Path(audio_path).stat().st_mtime)
            
            return tablature_data
            
        except Exception as e:
            logger.error(f"Processing failed: {e}")
            raise
        finally:
            self.cleanup_temp_directory()

def main():
    """Main function for command-line usage"""
    if len(sys.argv) < 2:
        print("Usage: python audio_processor.py <audio_file> [instrument]")
        print("Instruments: guitar, bass, ukulele, banjo")
        sys.exit(1)
    
    audio_path = sys.argv[1]
    instrument = sys.argv[2] if len(sys.argv) > 2 else "guitar"
    
    if not os.path.exists(audio_path):
        print(f"Error: Audio file not found: {audio_path}")
        sys.exit(1)
    
    try:
        processor = AudioProcessor()
        result = processor.process_audio_file(audio_path, instrument)
        
        # Output JSON result
        print(json.dumps(result, indent=2))
        
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main() 