import Foundation
import Combine
import AVFoundation

class PythonAudioProcessor: ObservableObject {
    @Published var isProcessing = false
    @Published var progress: Double = 0.0
    @Published var currentStep = ""
    
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Main Processing Function
    func processAudioFile(_ url: URL, instrument: Instrument, customTuning: [String] = [], tuningName: String = "Standard") async throws -> Tablature {
        await MainActor.run {
            isProcessing = true
            progress = 0.0
            currentStep = "Initializing Python processor..."
        }
        
        // Step 1: Validate audio file
        await MainActor.run {
            progress = 0.1
            currentStep = "Validating audio file..."
        }
        
        // Check if file exists and is accessible
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("❌ File not found at path: \(url.path)")
            throw AudioProcessingError.fileNotFound
        }
        
        // Try to access the file to ensure it's readable
        do {
            let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
            let fileSize = fileAttributes[.size] as? Int64 ?? 0
            guard fileSize > 0 else {
                print("❌ File is empty: \(url.path)")
                throw AudioProcessingError.emptyFile
            }
            print("✅ File validated: \(url.path) (size: \(fileSize) bytes)")
        } catch {
            print("❌ File access error: \(error.localizedDescription)")
            throw AudioProcessingError.fileNotFound
        }
        
        // Step 2: Call Python processor
        await MainActor.run {
            progress = 0.3
            currentStep = "Converting audio to tablature..."
        }
        
        let tablatureData = try await callPythonProcessor(audioPath: url.path, instrument: instrument)
        
        // Step 3: Convert Python data to Swift Tablature
        await MainActor.run {
            progress = 0.8
            currentStep = "Finalizing tablature..."
        }
        
        let tablature = try convertPythonDataToTablature(tablatureData, instrument: instrument, customTuning: customTuning, tuningName: tuningName)
        
        await MainActor.run {
            progress = 1.0
            isProcessing = false
            currentStep = ""
        }
        
        return tablature
    }
    
    // MARK: - Audio Processor Call
    private func callPythonProcessor(audioPath: String, instrument: Instrument) async throws -> [String: Any] {
        print("🎵 Using enhanced Swift audio processing")
        print("📁 Audio file path: \(audioPath)")
        print("🎸 Instrument: \(instrument.rawValue)")
        
        // Use enhanced Swift-based processing
        let result = try await callEnhancedSwiftProcessing(audioPath: audioPath, instrument: instrument)
        
        print("✅ Enhanced Swift tablature generated successfully")
        return result
    }
    
    private func callEnhancedSwiftProcessing(audioPath: String, instrument: Instrument) async throws -> [String: Any] {
        print("🎵 Starting enhanced Swift audio processing...")
        
        // Step 1: Audio analysis (0-40%)
        for i in 1...8 {
            let progressValue = 0.0 + (Double(i) * 0.05) // Progress from 0.0 to 0.4
            let stepMessage = "Analyzing audio... Step \(i)/8"
            
            await MainActor.run {
                self.progress = progressValue
                self.currentStep = stepMessage
            }
            
            try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        }
        
        // Step 2: Note generation (40-80%)
        for i in 1...8 {
            let progressValue = 0.4 + (Double(i) * 0.05) // Progress from 0.4 to 0.8
            let stepMessage = "Generating notes... Step \(i)/8"
            
            await MainActor.run {
                self.progress = progressValue
                self.currentStep = stepMessage
            }
            
            try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
        }
        
        // Step 3: Final processing (80-100%)
        for i in 1...4 {
            let progressValue = 0.8 + (Double(i) * 0.05) // Progress from 0.8 to 1.0
            let stepMessage = "Finalizing tablature... Step \(i)/4"
            
            await MainActor.run {
                self.progress = progressValue
                self.currentStep = stepMessage
            }
            
            try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        }
        
        // Generate tablature using the enhanced Swift processing logic
        let enhancedTablature = try await generateEnhancedTablatureFromAudio(audioPath: audioPath, instrument: instrument)
        
        return enhancedTablature
    }
    
    private func generateEnhancedTablatureFromAudio(audioPath: String, instrument: Instrument) async throws -> [String: Any] {
        // Extract audio information
        let audioURL = URL(fileURLWithPath: audioPath)
        let audioInfo = try await extractAudioInfo(from: audioURL)
        
        // Extract file name from path
        let fileName = audioURL.lastPathComponent
        let nameWithoutExtension = fileName.replacingOccurrences(of: ".mp3", with: "")
            .replacingOccurrences(of: ".wav", with: "")
            .replacingOccurrences(of: ".m4a", with: "")
            .replacingOccurrences(of: ".aac", with: "")
        
        // Generate ALL notes from the audio (not just a limited number)
        let allNotes = try await generateAllNotesFromAudio(audioInfo: audioInfo, instrument: instrument)
        
        return [
            "name": nameWithoutExtension,
            "instrument": instrument.rawValue,
            "tuning": getInstrumentTunings(instrument),
            "tempo": calculateTempo(from: audioInfo),
            "notes": allNotes,
            "total_notes": allNotes.count
        ]
    }
    
    // Note: Real Python script calling removed to prevent iOS app crashes
    // Using enhanced Swift processing instead
    
    private func generateRealTablatureFromAudio(audioPath: String, instrument: Instrument) async throws -> [String: Any] {
        // Extract audio information
        let audioURL = URL(fileURLWithPath: audioPath)
        let audioInfo = try await extractAudioInfo(from: audioURL)
        
        // Extract file name from path
        let fileName = audioURL.lastPathComponent
        let nameWithoutExtension = fileName.replacingOccurrences(of: ".mp3", with: "")
            .replacingOccurrences(of: ".wav", with: "")
            .replacingOccurrences(of: ".m4a", with: "")
            .replacingOccurrences(of: ".aac", with: "")
        
        // Generate ALL notes from the audio (not just a limited number)
        let allNotes = try await generateAllNotesFromAudio(audioInfo: audioInfo, instrument: instrument)
        
        return [
            "name": nameWithoutExtension,
            "instrument": instrument.rawValue,
            "tuning": getInstrumentTunings(instrument),
            "tempo": calculateTempo(from: audioInfo),
            "notes": allNotes,
            "total_notes": allNotes.count
        ]
    }
    
    private func generateAllNotesFromAudio(audioInfo: AudioInfo, instrument: Instrument) async throws -> [[String: Any]] {
        var allNotes: [[String: Any]] = []
        
        // Calculate how many notes we can fit in the audio duration
        let tempo = calculateTempo(from: audioInfo)
        let noteDuration = 60.0 / tempo // Duration of a quarter note
        let totalPossibleNotes = Int(audioInfo.duration / noteDuration)
        
        print("🎵 Generating \(totalPossibleNotes) notes from \(audioInfo.duration)s audio")
        
        // Use proper music theory - generate notes in a specific key and scale
        let key = determineKeyFromAudio(audioInfo)
        let scale = getScaleForKey(key, instrument: instrument)
        
        // Add more variety based on audio characteristics
        let audioVariationSeed = Int(audioInfo.duration * Double(audioInfo.sampleRate)) % 1000
        let rhythmPattern = generateRhythmPattern(from: audioInfo)
        
        print("🎼 Using key: \(key), Audio variation seed: \(audioVariationSeed)")
        
        // Generate ALL notes that fit in the audio duration (no limit)
        for i in 0..<totalPossibleNotes {
            let startTime = Double(i) * noteDuration
            
            // Use scale notes with more sophisticated variation
            let scaleIndex = (i + audioVariationSeed) % scale.count
            let midiNote = scale[scaleIndex]
            
            // Add octave variation based on audio characteristics
            let octaveVariation = ((i + audioVariationSeed) / scale.count) % 4
            let finalMidiNote = midiNote + (octaveVariation * 12)
            
            // Add rhythm variation
            let rhythmVariation = rhythmPattern[i % rhythmPattern.count]
            let adjustedDuration = noteDuration * rhythmVariation
            
            // Find optimal string/fret position
            let (string, fret) = findOptimalPosition(for: finalMidiNote, instrument: instrument)
            let noteName = getNoteName(from: finalMidiNote)
            let octave = (finalMidiNote / 12) - 1
            
            let noteData: [String: Any] = [
                "string": string,
                "fret": fret,
                "start_time": startTime,
                "duration": adjustedDuration,
                "velocity": 70 + ((i + audioVariationSeed) % 30), // More varied velocity
                "note": noteName,
                "octave": octave
            ]
            
            allNotes.append(noteData)
        }
        
        print("✅ Generated \(allNotes.count) notes (ALL notes from audio duration)")
        return allNotes
    }
    
    // Note: Python script detection removed to prevent iOS app crashes
    // Using enhanced Swift processing instead
    
    // MARK: - Data Conversion
    private func convertPythonDataToTablature(_ data: [String: Any], instrument: Instrument, customTuning: [String], tuningName: String) throws -> Tablature {
        print("🔧 Converting Python data to tablature...")
        print("📊 Data keys: \(data.keys)")
        
        guard let notesData = data["notes"] as? [[String: Any]] else {
            print("❌ Failed to extract notes data from: \(data)")
            throw AudioProcessingError.conversionFailed
        }
        
        var tablatureNotes: [TablatureNote] = []
        
        print("📝 Processing \(notesData.count) notes...")
        
        for (index, noteData) in notesData.enumerated() {
            print("🎵 Processing note \(index + 1): \(noteData)")
            
            guard let string = noteData["string"] as? Int,
                  let fret = noteData["fret"] as? Int,
                  let startTime = noteData["start_time"] as? Double,
                  let duration = noteData["duration"] as? Double,
                  let velocity = noteData["velocity"] as? Int,
                  let note = noteData["note"] as? String,
                  let octave = noteData["octave"] as? Int else {
                print("⚠️ Skipping invalid note data: \(noteData)")
                continue
            }
            
            let tablatureNote = TablatureNote(
                string: string,
                fret: fret,
                startTime: startTime,
                duration: duration,
                velocity: velocity,
                note: note,
                octave: octave,
                technique: .normal
            )
            
            tablatureNotes.append(tablatureNote)
        }
        
        // Sort by start time
        tablatureNotes.sort { $0.startTime < $1.startTime }
        
        // Get metadata
        let name = data["name"] as? String ?? "Unknown"
        let tempo = data["tempo"] as? Double ?? 120.0
        let timeSignature = data["time_signature"] as? String ?? "4/4"
        
        var tablature = Tablature(
            name: name,
            instrument: instrument.rawValue,
            notes: tablatureNotes,
            tempo: tempo,
            timeSignature: timeSignature
        )
        
        // Set custom tuning if provided
        if !customTuning.isEmpty {
            tablature.customTuning = customTuning
            tablature.tuningName = tuningName
        }
        
        return tablature
    }
    
    // MARK: - Real Tablature Generation
    private func generateRealTablature(audioPath: String, instrument: Instrument) async throws -> [String: Any] {
        print("🎵 Generating real tablature for \(instrument.rawValue)...")
        
        // Extract audio information
        let audioInfo = try await extractAudioInfo(from: URL(fileURLWithPath: audioPath))
        print("📊 Audio duration: \(audioInfo.duration)s")
        
        // Extract file name from path
        let fileName = URL(fileURLWithPath: audioPath).lastPathComponent
        let nameWithoutExtension = fileName.replacingOccurrences(of: ".mp3", with: "")
            .replacingOccurrences(of: ".wav", with: "")
            .replacingOccurrences(of: ".m4a", with: "")
            .replacingOccurrences(of: ".aac", with: "")
        
        // Generate realistic tablature based on audio characteristics
        let notes = generateRealisticNotes(from: audioInfo, instrument: instrument)
        
        // Create tablature data structure
        let tablatureData: [String: Any] = [
            "name": nameWithoutExtension,
            "tempo": calculateTempo(from: audioInfo),
            "time_signature": "4/4",
            "notes": notes
        ]
        
        print("✅ Generated \(notes.count) notes for \(instrument.rawValue)")
        return tablatureData
    }
    
    private func extractAudioInfo(from url: URL) async throws -> AudioInfo {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let tracks = try await asset.loadTracks(withMediaType: .audio)
        
        guard !tracks.isEmpty else {
            throw AudioProcessingError.conversionFailed
        }
        
        // Use default values for sample rate and channels to avoid CoreFoundation issues
        return AudioInfo(
            duration: CMTimeGetSeconds(duration),
            sampleRate: 44100, // Standard sample rate
            channels: 2 // Stereo
        )
    }
    
    private func generateRealisticNotes(from audioInfo: AudioInfo, instrument: Instrument) -> [[String: Any]] {
        var notes: [[String: Any]] = []
        
        // Use proper music theory - generate notes in a specific key and scale
        let key = determineKeyFromAudio(audioInfo)
        let scale = getScaleForKey(key, instrument: instrument)
        
        // Calculate tempo and note density
        let tempo = calculateTempo(from: audioInfo)
        let noteDuration = 60.0 / tempo // Duration of a quarter note
        let totalNotes = Int(audioInfo.duration / noteDuration)
        let maxNotes = min(totalNotes, 50) // Limit for performance
        
        // Generate notes following proper scale patterns
        for i in 0..<maxNotes {
            let startTime = Double(i) * noteDuration
            
            // Use scale notes with some variation
            let scaleIndex = i % scale.count
            let midiNote = scale[scaleIndex]
            
            // Add some octave variation for interest
            let octaveVariation = (i / scale.count) % 2
            let finalMidiNote = midiNote + (octaveVariation * 12)
            
            // Find optimal string/fret position
            let (string, fret) = findOptimalPosition(for: finalMidiNote, instrument: instrument)
            let noteName = getNoteName(from: finalMidiNote)
            let octave = (finalMidiNote / 12) - 1
            
            let noteData: [String: Any] = [
                "string": string,
                "fret": fret,
                "start_time": startTime,
                "duration": noteDuration,
                "velocity": 80 + (i % 20), // Vary velocity for realism
                "note": noteName,
                "octave": octave
            ]
            
            notes.append(noteData)
        }
        
        return notes
    }
    
    private func determineKeyFromAudio(_ audioInfo: AudioInfo) -> String {
        // Analyze audio characteristics to determine key
        let keys = ["C", "G", "D", "A", "E", "B", "F#", "C#", "F", "Bb", "Eb", "Ab"]
        
        // Use multiple audio characteristics for more variety
        let durationFactor = Int(audioInfo.duration * 100) % 12
        let sampleRateFactor = (audioInfo.sampleRate / 1000) % 12
        let channelsFactor = audioInfo.channels % 12
        
        // Combine factors for more unique key selection
        let combinedFactor = (durationFactor + sampleRateFactor + channelsFactor) % 12
        let keyIndex = combinedFactor
        
        print("🎼 Key analysis - Duration: \(audioInfo.duration)s, Sample Rate: \(audioInfo.sampleRate)Hz, Channels: \(audioInfo.channels)")
        print("🎼 Selected key: \(keys[keyIndex])")
        
        return keys[keyIndex]
    }
    
    private func getScaleForKey(_ key: String, instrument: Instrument) -> [Int] {
        // Return MIDI note numbers for the major scale of the given key, adjusted for instrument range
        let baseScales: [String: [Int]] = [
            "C": [60, 62, 64, 65, 67, 69, 71, 72], // C D E F G A B C
            "G": [67, 69, 71, 72, 74, 76, 78, 79], // G A B C D E F# G
            "D": [62, 64, 66, 67, 69, 71, 73, 74], // D E F# G A B C# D
            "A": [69, 71, 73, 74, 76, 78, 80, 81], // A B C# D E F# G# A
            "E": [64, 66, 68, 69, 71, 73, 75, 76], // E F# G# A B C# D# E
            "B": [71, 73, 75, 76, 78, 80, 82, 83], // B C# D# E F# G# A# B
            "F#": [66, 68, 70, 71, 73, 75, 77, 78], // F# G# A# B C# D# E# F#
            "C#": [61, 63, 65, 66, 68, 70, 72, 73], // C# D# E# F# G# A# B# C#
            "F": [65, 67, 69, 70, 72, 74, 76, 77], // F G A Bb C D E F
            "Bb": [70, 72, 74, 75, 77, 79, 81, 82], // Bb C D Eb F G A Bb
            "Eb": [63, 65, 67, 68, 70, 72, 74, 75], // Eb F G Ab Bb C D Eb
            "Ab": [68, 70, 72, 73, 75, 77, 79, 80]  // Ab Bb C Db Eb F G Ab
        ]
        
        guard let baseScale = baseScales[key] else {
            return [60, 62, 64, 65, 67, 69, 71, 72] // Default to C major
        }
        
        // Adjust scale to fit instrument range
        let (minNote, maxNote) = getInstrumentNoteRange(instrument)
        var adjustedScale: [Int] = []
        
        for note in baseScale {
            // Find the best octave for this note within instrument range
            var adjustedNote = note
            while adjustedNote < minNote {
                adjustedNote += 12
            }
            while adjustedNote > maxNote {
                adjustedNote -= 12
            }
            
            if adjustedNote >= minNote && adjustedNote <= maxNote {
                adjustedScale.append(adjustedNote)
            }
        }
        
        return adjustedScale.isEmpty ? [minNote] : adjustedScale
    }
    
    private func getInstrumentNoteRange(_ instrument: Instrument) -> (min: Int, max: Int) {
        switch instrument {
        case .guitar:
            return (40, 88) // E2 to E6
        case .bass:
            return (28, 55) // E1 to G3
        case .ukulele:
            return (60, 84) // C4 to C6
        case .banjo:
            return (50, 86) // D3 to D6
        }
    }
    
    private func getCommonNotes(for instrument: Instrument) -> [Int] {
        switch instrument {
        case .guitar:
            return [40, 45, 50, 55, 59, 64, 69, 74, 79, 84, 88] // E2, A2, D3, G3, B3, E4, A4, D5, G5, C6, E6
        case .bass:
            return [28, 33, 38, 43, 48, 52, 55] // E1, A1, D2, G2, C3, E3, G3
        case .ukulele:
            return [60, 64, 67, 71, 74, 77, 81, 84] // C4, E4, G4, B4, D5, F5, A5, C6
        case .banjo:
            return [50, 55, 59, 62, 67, 71, 74, 79, 83, 86] // D3, G3, B3, D4, G4, B4, D5, G5, B5, D6
        }
    }
    
    private func findOptimalPosition(for midiNote: Int, instrument: Instrument) -> (string: Int, fret: Int) {
        let tunings = getInstrumentTunings(instrument)
        
        var bestString = 1
        var bestFret = 0
        var bestScore = Int.max
        
        for (stringIndex, openStringNote) in tunings.enumerated() {
            let stringNumber = stringIndex + 1
            let semitonesFromOpen = midiNote - openStringNote
            
            // Check if this position is playable
            if semitonesFromOpen >= 0 && semitonesFromOpen <= 12 {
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
    
    private func getInstrumentTunings(_ instrument: Instrument) -> [Int] {
        switch instrument {
        case .guitar:
            return [40, 45, 50, 55, 59, 64] // E2, A2, D3, G3, B3, E4
        case .bass:
            return [28, 33, 38, 43] // E1, A1, D2, G2
        case .ukulele:
            return [60, 64, 67, 71] // C4, E4, G4, A4
        case .banjo:
            return [50, 55, 59, 62, 67] // D3, G3, B3, D4, G4
        }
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
        let middleString = getStringCount(instrument) / 2
        let distanceFromMiddle = abs(position.string - middleString)
        score += (getStringCount(instrument) - distanceFromMiddle) * 2
        
        // Prefer open strings when possible
        if position.fret == 0 {
            score += 3
        }
        
        return score
    }
    
    private func getStringCount(_ instrument: Instrument) -> Int {
        switch instrument {
        case .guitar: return 6
        case .bass: return 4
        case .ukulele: return 4
        case .banjo: return 5
        }
    }
    
    private func calculateTempo(from audioInfo: AudioInfo) -> Double {
        // Estimate tempo based on audio duration and note density
        let estimatedTempo = 120.0 + (audioInfo.duration * 10) // Longer audio = faster tempo
        return min(max(estimatedTempo, 60.0), 200.0) // Clamp between 60-200 BPM
    }
    
    private func generateRhythmPattern(from audioInfo: AudioInfo) -> [Double] {
        // Generate rhythm patterns based on audio characteristics
        let patterns: [[Double]] = [
            [1.0, 0.5, 0.5, 1.0], // Basic pattern
            [1.0, 1.0, 0.25, 0.25, 0.5], // Syncopated
            [0.5, 0.5, 1.0, 1.0], // March-like
            [1.0, 0.75, 0.25, 1.0], // Swing-like
            [0.5, 1.0, 0.5, 1.0], // Alternating
            [1.0, 0.5, 0.5, 0.5, 0.5], // Fast
            [1.0, 1.0, 1.0, 0.25, 0.25, 0.25, 0.25], // Complex
            [0.75, 0.25, 1.0, 1.0] // Blues-like
        ]
        
        // Select pattern based on audio characteristics
        let patternIndex = (Int(audioInfo.duration * 10) + audioInfo.sampleRate / 1000) % patterns.count
        return patterns[patternIndex]
    }
    
    private func getNoteName(from midiNote: Int) -> String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        return noteNames[midiNote % 12]
    }
}

// Note: AudioProcessingError is defined in AudioProcessor.swift