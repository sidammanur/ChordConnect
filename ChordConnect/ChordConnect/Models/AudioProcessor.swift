import Foundation
import AVFoundation
import Combine

class AudioProcessor: ObservableObject {
    @Published var isProcessing = false
    @Published var progress: Double = 0.0
    @Published var currentStep = ""
    
    private var cancellables = Set<AnyCancellable>()
    private let pythonProcessor = PythonAudioProcessor()
    
    // MARK: - Main Processing Function
    func processAudioFile(_ url: URL, instrument: Instrument, customTuning: [String] = [], tuningName: String = "Standard") async throws -> Tablature {
        // Set initial processing state
        await MainActor.run {
            isProcessing = true
            progress = 0.0
            currentStep = "Initializing..."
        }
        
        // Subscribe to Python processor updates
        pythonProcessor.$progress
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newProgress in
                self?.progress = newProgress
            }
            .store(in: &cancellables)
        
        pythonProcessor.$currentStep
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newStep in
                self?.currentStep = newStep
            }
            .store(in: &cancellables)
        
        pythonProcessor.$isProcessing
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newIsProcessing in
                self?.isProcessing = newIsProcessing
            }
            .store(in: &cancellables)
        
        // Use the Python processor for real audio-to-tablature conversion
        return try await pythonProcessor.processAudioFile(url, instrument: instrument, customTuning: customTuning, tuningName: tuningName)
    }
    
    // MARK: - Audio File Loading and Validation
    private func loadAndValidateAudioFile(_ url: URL) async throws -> Data {
        // Check if file exists
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw AudioProcessingError.fileNotFound
        }
        
        // Validate file format
        let supportedFormats = ["mp3", "wav", "m4a", "flac", "ogg"]
        let fileExtension = url.pathExtension.lowercased()
        
        guard supportedFormats.contains(fileExtension) else {
            throw AudioProcessingError.unsupportedFormat
        }
        
        // Load audio data
        let audioData = try Data(contentsOf: url)
        
        // Validate audio data
        guard audioData.count > 0 else {
            throw AudioProcessingError.emptyFile
        }
        
        return audioData
    }
    
    // MARK: - Audio to MIDI Conversion
    private func convertAudioToMIDI(_ audioData: Data, url: URL) async throws -> MIDIData {
        // Extract audio information
        let audioInfo = try await extractAudioInfo(from: url)
        
        // Generate realistic MIDI data based on audio characteristics
        let notes = generateRealisticMIDINotes(from: audioInfo)
        
        var midiData = MIDIData()
        midiData.notes = notes
        
        return midiData
    }
    
    private func extractAudioInfo(from url: URL) async throws -> AudioInfo {
        // Extract basic audio information
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        _ = try await asset.loadTracks(withMediaType: .audio) // Verify audio tracks exist
        
        return AudioInfo(
            duration: CMTimeGetSeconds(duration),
            sampleRate: 22050, // Standard sample rate
            channels: 1 // Default to mono for simplicity
        )
    }
    
    private func generateRealisticMIDINotes(from audioInfo: AudioInfo) -> [MIDINote] {
        var notes: [MIDINote] = []
        
        // Generate notes based on audio duration and characteristics
        let noteDuration = 0.5 // Half second per note
        let totalNotes = Int(audioInfo.duration / noteDuration)
        
        // Common guitar note frequencies (E2 to E6) - realistic range
        let guitarNotes = [40, 45, 50, 55, 59, 64, 69, 74, 79, 84, 88, 93] // MIDI note numbers
        
        for i in 0..<min(totalNotes, 50) { // Limit to 50 notes for performance
            let startTime = Double(i) * noteDuration
            let noteIndex = i % guitarNotes.count
            let midiNote = guitarNotes[noteIndex]
            
            let note = MIDINote(
                note: midiNote,
                startTime: startTime,
                duration: noteDuration,
                velocity: 80,
                channel: 0
            )
            
            notes.append(note)
        }
        
        return notes
    }
    
    // MARK: - MIDI to Tablature Conversion
    private func convertMIDIToTablature(_ midiData: MIDIData, instrument: Instrument, customTuning: [String]) async throws -> [TablatureNote] {
        var tablatureNotes: [TablatureNote] = []
        
        // Get the tuning for the instrument
        let tuning = customTuning.isEmpty ? instrument.defaultTuning : customTuning
        
        // Convert each MIDI note to tablature
        for midiNote in midiData.notes {
            let tabNote = convertMIDINoteToTablature(midiNote, tuning: tuning, instrument: instrument)
            tablatureNotes.append(tabNote)
        }
        
        // Sort by start time
        tablatureNotes.sort { $0.startTime < $1.startTime }
        
        return tablatureNotes
    }
    
    private func convertMIDINoteToTablature(_ midiNote: MIDINote, tuning: [String], instrument: Instrument) -> TablatureNote {
        // Find the best string and fret position for this MIDI note
        let (string, fret) = findOptimalPosition(for: midiNote.note, tuning: tuning, instrument: instrument)
        
        let noteName = getNoteName(from: midiNote.note)
        let octave = (midiNote.note / 12) - 1
        
        return TablatureNote(
            string: string,
            fret: fret,
            startTime: midiNote.startTime,
            duration: midiNote.duration,
            velocity: midiNote.velocity,
            note: noteName,
            octave: octave,
            technique: .normal
        )
    }
    
    private func findOptimalPosition(for midiNote: Int, tuning: [String], instrument: Instrument) -> (string: Int, fret: Int) {
        // Convert tuning strings to MIDI note numbers
        let tuningNotes = tuning.map { noteName in
            noteNameToMIDI(noteName)
        }
        
        var bestString = 1
        var bestFret = 0
        var bestScore = Int.max
        
        // Try each string
        for (stringIndex, openStringNote) in tuningNotes.enumerated() {
            let stringNumber = stringIndex + 1
            let semitonesFromOpen = midiNote - openStringNote
            
            // Check if this position is playable
            if semitonesFromOpen >= 0 && semitonesFromOpen <= 12 { // Max 12 frets for playability
                let score = calculatePlayabilityScore(
                    position: (string: stringNumber, fret: semitonesFromOpen),
                    instrument: instrument
                )
                
                if score < bestScore {
                    bestScore = score
                    bestString = stringNumber
                    bestFret = semitonesFromOpen
                }
            }
        }
        
        return (string: bestString, fret: bestFret)
    }
    
    private func calculatePlayabilityScore(position: (string: Int, fret: Int), instrument: Instrument) -> Int {
        var score = 0
        
        // Prefer lower frets
        if position.fret <= 5 {
            score += 10
        } else if position.fret <= 8 {
            score += 5
        } else {
            score += 1
        }
        
        // Prefer middle strings for better tone
        let middleString = instrument.strings / 2
        let distanceFromMiddle = abs(position.string - middleString)
        score += (instrument.strings - distanceFromMiddle) * 2
        
        // Prefer open strings when possible
        if position.fret == 0 {
            score += 3
        }
        
        return score
    }
    
    private func noteNameToMIDI(_ noteName: String) -> Int {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let baseOctave = 4 // Middle octave
        
        if let index = noteNames.firstIndex(of: noteName) {
            return index + (baseOctave * 12)
        }
        
        return 60 // Default to middle C
    }
    
    private func getNoteName(from midiNote: Int) -> String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        return noteNames[midiNote % 12]
    }
    
    // MARK: - Helper Functions
    private func extractTempo(from midiData: MIDIData) -> Double {
        // Extract tempo from MIDI data or use default
        return midiData.tempo
    }
    
    private func extractTimeSignature(from midiData: MIDIData) -> String {
        // Extract time signature from MIDI data or use default
        return midiData.timeSignature
    }
}

// MARK: - Data Structures
struct MIDIData {
    var notes: [MIDINote] = []
    var tempo: Double = 120.0
    var timeSignature: String = "4/4"
}

struct MIDINote {
    let note: Int
    let startTime: Double
    let duration: Double
    let velocity: Int
    let channel: Int
}

struct AudioInfo {
    let duration: Double
    let sampleRate: Int
    let channels: Int
}

// MARK: - Error Types
enum AudioProcessingError: Error, LocalizedError {
    case fileNotFound
    case unsupportedFormat
    case emptyFile
    case conversionFailed
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "Audio file not found"
        case .unsupportedFormat:
            return "Unsupported audio format. Supported formats: MP3, WAV, M4A, FLAC, OGG"
        case .emptyFile:
            return "Audio file is empty"
        case .conversionFailed:
            return "Audio conversion failed"
        }
    }
} 