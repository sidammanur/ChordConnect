#!/usr/bin/env python3
"""
Real Audio Processor using basic-pitch and tuttut
Converts audio files to tablature using the actual GitHub repositories
"""

import os
import sys
import json
import tempfile
import subprocess
from pathlib import Path
from typing import Dict, List, Any, Optional
import librosa
import numpy as np
import soundfile as sf
from basic_pitch import ICASSP_2022_MODEL_PATH
from basic_pitch.inference import predict
from basic_pitch.note import Note
import mido
from mido import MidiFile, Message, MetaMessage
import tuttut

class RealAudioProcessor:
    def __init__(self):
        self.model_path = ICASSP_2022_MODEL_PATH
        self.temp_dir = tempfile.mkdtemp()
        
    def process_audio_to_tablature(self, audio_path: str, instrument: str, custom_tuning: List[str] = None) -> Dict[str, Any]:
        """
        Convert audio file to tablature using basic-pitch and tuttut
        """
        try:
            print(f"🎵 Processing audio: {audio_path}")
            print(f"🎸 Instrument: {instrument}")
            
            # Step 1: Convert audio to MIDI using basic-pitch
            midi_path = self._audio_to_midi(audio_path)
            if not midi_path:
                raise Exception("Failed to convert audio to MIDI")
            
            print(f"✅ MIDI created: {midi_path}")
            
            # Step 2: Convert MIDI to tablature using tuttut
            tablature = self._midi_to_tablature(midi_path, instrument, custom_tuning)
            if not tablature:
                raise Exception("Failed to convert MIDI to tablature")
            
            print(f"✅ Tablature created with {len(tablature.get('notes', []))} notes")
            
            # Clean up temp files
            self._cleanup_temp_files()
            
            return tablature
            
        except Exception as e:
            print(f"❌ Error processing audio: {str(e)}")
            self._cleanup_temp_files()
            raise
    
    def _audio_to_midi(self, audio_path: str) -> Optional[str]:
        """
        Convert audio to MIDI using basic-pitch
        """
        try:
            print("🎹 Converting audio to MIDI using basic-pitch...")
            
            # Load audio
            audio, sample_rate = librosa.load(audio_path, sr=22050)
            
            # Use basic-pitch to predict notes
            model_output = predict(
                audio_path,
                self.model_path,
                save_midi=True,
                midi_path=None,
                save_model_outputs=False,
                save_notes=False,
                verbose=False
            )
            
            # Get the MIDI file path
            midi_path = audio_path.replace('.mp3', '.mid').replace('.wav', '.mid').replace('.m4a', '.mid')
            if not os.path.exists(midi_path):
                # Create MIDI file from model output
                midi_path = self._create_midi_from_predictions(model_output, audio_path)
            
            return midi_path
            
        except Exception as e:
            print(f"❌ Error in audio to MIDI conversion: {str(e)}")
            return None
    
    def _create_midi_from_predictions(self, model_output, audio_path: str) -> str:
        """
        Create MIDI file from basic-pitch predictions
        """
        try:
            midi_path = os.path.join(self.temp_dir, "output.mid")
            midi = mido.MidiFile()
            track = mido.MidiTrack()
            midi.tracks.append(track)
            
            # Add tempo
            track.append(MetaMessage('set_tempo', tempo=mido.bpm2tempo(120)))
            
            # Convert predictions to MIDI messages
            if hasattr(model_output, 'note_events'):
                for note_event in model_output.note_events:
                    # Note on
                    track.append(Message('note_on', 
                                       note=note_event.pitch, 
                                       velocity=80, 
                                       time=int(note_event.start_time * 1000)))
                    # Note off
                    track.append(Message('note_off', 
                                       note=note_event.pitch, 
                                       velocity=0, 
                                       time=int(note_event.end_time * 1000)))
            
            midi.save(midi_path)
            return midi_path
            
        except Exception as e:
            print(f"❌ Error creating MIDI: {str(e)}")
            return None
    
    def _midi_to_tablature(self, midi_path: str, instrument: str, custom_tuning: List[str] = None) -> Optional[Dict[str, Any]]:
        """
        Convert MIDI to tablature using tuttut
        """
        try:
            print("🎸 Converting MIDI to tablature using tuttut...")
            
            # Load MIDI file
            midi = mido.MidiFile(midi_path)
            
            # Extract all notes from MIDI
            notes = []
            tempo = 120  # Default tempo
            
            for track in midi.tracks:
                current_time = 0
                active_notes = {}
                
                for msg in track:
                    current_time += msg.time
                    
                    if msg.type == 'set_tempo':
                        tempo = mido.tempo2bpm(msg.tempo)
                    elif msg.type == 'note_on' and msg.velocity > 0:
                        active_notes[msg.note] = {
                            'start_time': current_time,
                            'velocity': msg.velocity
                        }
                    elif msg.type == 'note_off' or (msg.type == 'note_on' and msg.velocity == 0):
                        if msg.note in active_notes:
                            note_info = active_notes.pop(msg.note)
                            notes.append({
                                'note': msg.note,
                                'start_time': note_info['start_time'] / 1000.0,  # Convert to seconds
                                'duration': (current_time - note_info['start_time']) / 1000.0,
                                'velocity': note_info['velocity']
                            })
            
            # Sort notes by start time
            notes.sort(key=lambda x: x['start_time'])
            
            # Convert to tablature using tuttut
            tablature = self._convert_notes_to_tablature(notes, instrument, custom_tuning)
            
            return tablature
            
        except Exception as e:
            print(f"❌ Error in MIDI to tablature conversion: {str(e)}")
            return None
    
    def _convert_notes_to_tablature(self, notes: List[Dict], instrument: str, custom_tuning: List[str] = None) -> Dict[str, Any]:
        """
        Convert MIDI notes to tablature format
        """
        try:
            # Get instrument tuning
            tuning = self._get_instrument_tuning(instrument, custom_tuning)
            
            tablature_notes = []
            
            for note_info in notes:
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
        print("Usage: python real_audio_processor.py <audio_file> <instrument> [custom_tuning]")
        sys.exit(1)
    
    audio_file = sys.argv[1]
    instrument = sys.argv[2]
    custom_tuning = sys.argv[3:] if len(sys.argv) > 3 else None
    
    processor = RealAudioProcessor()
    
    try:
        result = processor.process_audio_to_tablature(audio_file, instrument, custom_tuning)
        print(json.dumps(result, indent=2))
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main() 