import Foundation

struct TablatureNote: Identifiable, Codable {
    var id = UUID()
    var string: Int
    var fret: Int
    var startTime: Double
    var duration: Double
    var velocity: Int
    var note: String
    var octave: Int
    var technique: AdvancedTechnique = .normal
    var isSlide: Bool = false
    var isHammerOn: Bool = false
    var isPullOff: Bool = false
    var isBend: Bool = false
    var bendAmount: Double = 0.0
    var isVibrato: Bool = false
    var isMuted: Bool = false
    var isPalmMuted: Bool = false
    var isHarmonic: Bool = false
    var harmonicType: HarmonicType = .natural
    
    // Custom initializer
    init(string: Int, fret: Int, startTime: Double, duration: Double, velocity: Int, note: String, octave: Int, technique: AdvancedTechnique = .normal) {
        self.id = UUID()
        self.string = string
        self.fret = fret
        self.startTime = startTime
        self.duration = duration
        self.velocity = velocity
        self.note = note
        self.octave = octave
        self.technique = technique
        self.isSlide = false
        self.isHammerOn = false
        self.isPullOff = false
        self.isBend = false
        self.bendAmount = 0.0
        self.isVibrato = false
        self.isMuted = false
        self.isPalmMuted = false
        self.isHarmonic = false
        self.harmonicType = .natural
    }
    
    // Custom coding keys to handle UUID properly
    enum CodingKeys: String, CodingKey {
        case id, string, fret, startTime, duration, velocity, note, octave, technique, isSlide, isHammerOn, isPullOff, isBend, bendAmount, isVibrato, isMuted, isPalmMuted, isHarmonic, harmonicType
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle UUID decoding
        if let idString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: idString) ?? UUID()
        } else {
            self.id = UUID()
        }
        
        self.string = try container.decode(Int.self, forKey: .string)
        self.fret = try container.decode(Int.self, forKey: .fret)
        self.startTime = try container.decode(Double.self, forKey: .startTime)
        self.duration = try container.decode(Double.self, forKey: .duration)
        self.velocity = try container.decode(Int.self, forKey: .velocity)
        self.note = try container.decode(String.self, forKey: .note)
        self.octave = try container.decode(Int.self, forKey: .octave)
        self.technique = try container.decode(AdvancedTechnique.self, forKey: .technique)
        self.isSlide = try container.decode(Bool.self, forKey: .isSlide)
        self.isHammerOn = try container.decode(Bool.self, forKey: .isHammerOn)
        self.isPullOff = try container.decode(Bool.self, forKey: .isPullOff)
        self.isBend = try container.decode(Bool.self, forKey: .isBend)
        self.bendAmount = try container.decode(Double.self, forKey: .bendAmount)
        self.isVibrato = try container.decode(Bool.self, forKey: .isVibrato)
        self.isMuted = try container.decode(Bool.self, forKey: .isMuted)
        self.isPalmMuted = try container.decode(Bool.self, forKey: .isPalmMuted)
        self.isHarmonic = try container.decode(Bool.self, forKey: .isHarmonic)
        self.harmonicType = try container.decode(HarmonicType.self, forKey: .harmonicType)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(string, forKey: .string)
        try container.encode(fret, forKey: .fret)
        try container.encode(startTime, forKey: .startTime)
        try container.encode(duration, forKey: .duration)
        try container.encode(velocity, forKey: .velocity)
        try container.encode(note, forKey: .note)
        try container.encode(octave, forKey: .octave)
        try container.encode(technique, forKey: .technique)
        try container.encode(isSlide, forKey: .isSlide)
        try container.encode(isHammerOn, forKey: .isHammerOn)
        try container.encode(isPullOff, forKey: .isPullOff)
        try container.encode(isBend, forKey: .isBend)
        try container.encode(bendAmount, forKey: .bendAmount)
        try container.encode(isVibrato, forKey: .isVibrato)
        try container.encode(isMuted, forKey: .isMuted)
        try container.encode(isPalmMuted, forKey: .isPalmMuted)
        try container.encode(isHarmonic, forKey: .isHarmonic)
        try container.encode(harmonicType, forKey: .harmonicType)
    }
}

enum AdvancedTechnique: String, Codable, CaseIterable {
    case normal = "Normal"
    case bend = "Bend"
    case slide = "Slide"
    case hammerOn = "Hammer-on"
    case pullOff = "Pull-off"
    case vibrato = "Vibrato"
    case chord = "Chord"
    case arpeggio = "Arpeggio"
    case sustain = "Sustain"
    case melody = "Melody"
    case palmMute = "Palm Mute"
    case harmonic = "Harmonic"
    case tap = "Tap"
    case sweep = "Sweep"
    case tremolo = "Tremolo"
    
    var symbol: String {
        switch self {
        case .normal: return ""
        case .bend: return "b"
        case .slide: return "/"
        case .hammerOn: return "h"
        case .pullOff: return "p"
        case .vibrato: return "~"
        case .chord: return "●"
        case .arpeggio: return "↑"
        case .sustain: return "="
        case .melody: return "♪"
        case .palmMute: return "PM"
        case .harmonic: return "◊"
        case .tap: return "T"
        case .sweep: return "↕"
        case .tremolo: return "tr"
        }
    }
}

enum HarmonicType: String, Codable, CaseIterable {
    case natural = "Natural"
    case artificial = "Artificial"
    case pinch = "Pinch"
    case tap = "Tap"
}

struct Tablature: Identifiable, Codable {
    var id = UUID()
    var name: String
    var instrument: String
    var notes: [TablatureNote]
    var tempo: Double
    var timeSignature: String
    var createdAt: Date
    var lastModified: Date
    var totalDuration: Double
    var sections: [SongSection] = []
    var key: String = "C"
    var difficulty: Difficulty = .intermediate
    var customTuning: [String] = []
    var tuningName: String = "Standard"
    
    init(name: String, instrument: String = "Guitar", notes: [TablatureNote] = [], tempo: Double = 120.0, timeSignature: String = "4/4") {
        self.name = name
        self.instrument = instrument
        self.notes = notes
        self.tempo = tempo
        self.timeSignature = timeSignature
        self.createdAt = Date()
        self.lastModified = Date()
        self.totalDuration = notes.isEmpty ? 0.0 : notes.map { $0.startTime + $0.duration }.max() ?? 0.0
        self.sections = generateDefaultSections(duration: self.totalDuration)
        
        // Set default tuning
        let instrumentType = Instrument(rawValue: instrument) ?? .guitar
        self.customTuning = instrumentType.defaultTuning
    }
    
    var currentTuning: [String] {
        if customTuning.isEmpty {
            let instrumentType = Instrument(rawValue: instrument) ?? .guitar
            return instrumentType.defaultTuning
        }
        return customTuning
    }
    
    // Custom coding keys to handle UUID properly
    enum CodingKeys: String, CodingKey {
        case id, name, instrument, notes, tempo, timeSignature, createdAt, lastModified, totalDuration, sections, key, difficulty, customTuning, tuningName
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Handle UUID decoding
        if let idString = try? container.decode(String.self, forKey: .id) {
            self.id = UUID(uuidString: idString) ?? UUID()
        } else {
            self.id = UUID()
        }
        
        self.name = try container.decode(String.self, forKey: .name)
        self.instrument = try container.decode(String.self, forKey: .instrument)
        self.notes = try container.decode([TablatureNote].self, forKey: .notes)
        self.tempo = try container.decode(Double.self, forKey: .tempo)
        self.timeSignature = try container.decode(String.self, forKey: .timeSignature)
        self.createdAt = try container.decode(Date.self, forKey: .createdAt)
        self.lastModified = try container.decode(Date.self, forKey: .lastModified)
        self.totalDuration = try container.decode(Double.self, forKey: .totalDuration)
        self.sections = try container.decode([SongSection].self, forKey: .sections)
        self.key = try container.decode(String.self, forKey: .key)
        self.difficulty = try container.decode(Difficulty.self, forKey: .difficulty)
        self.customTuning = try container.decode([String].self, forKey: .customTuning)
        self.tuningName = try container.decode(String.self, forKey: .tuningName)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id.uuidString, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(instrument, forKey: .instrument)
        try container.encode(notes, forKey: .notes)
        try container.encode(tempo, forKey: .tempo)
        try container.encode(timeSignature, forKey: .timeSignature)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(lastModified, forKey: .lastModified)
        try container.encode(totalDuration, forKey: .totalDuration)
        try container.encode(sections, forKey: .sections)
        try container.encode(key, forKey: .key)
        try container.encode(difficulty, forKey: .difficulty)
        try container.encode(customTuning, forKey: .customTuning)
        try container.encode(tuningName, forKey: .tuningName)
    }
    
    private func generateDefaultSections(duration: Double) -> [SongSection] {
        var sections: [SongSection] = []
        var currentTime: Double = 0.0
        
        if duration > 0 {
            // Intro
            let introDuration = min(30.0, duration * 0.2)
            sections.append(SongSection(type: .intro, startTime: currentTime, duration: introDuration))
            currentTime += introDuration
            
            // Main sections
            let remainingDuration = duration - currentTime
            if remainingDuration > 0 {
                let sectionDuration = remainingDuration / 3
                sections.append(SongSection(type: .verse, startTime: currentTime, duration: sectionDuration))
                currentTime += sectionDuration
                
                if currentTime < duration {
                    sections.append(SongSection(type: .chorus, startTime: currentTime, duration: sectionDuration))
                    currentTime += sectionDuration
                }
                
                if currentTime < duration {
                    sections.append(SongSection(type: .outro, startTime: currentTime, duration: duration - currentTime))
                }
            }
        }
        
        return sections
    }
}

enum Difficulty: String, Codable, CaseIterable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case advanced = "Advanced"
    case expert = "Expert"
}

enum Instrument: String, CaseIterable, Codable {
    case guitar = "Guitar"
    case bass = "Bass"
    case ukulele = "Ukulele"
    case banjo = "Banjo"
    
    var strings: Int {
        switch self {
        case .guitar: return 6
        case .bass: return 4
        case .ukulele: return 4
        case .banjo: return 5
        }
    }
    
    var defaultTuning: [String] {
        switch self {
        case .guitar: return ["E", "A", "D", "G", "B", "E"]
        case .bass: return ["E", "A", "D", "G"]
        case .ukulele: return ["G", "C", "E", "A"]
        case .banjo: return ["G", "D", "G", "B", "D"]
        }
    }
    
    var commonTunings: [String: [String]] {
        switch self {
        case .guitar:
            return [
                "Standard": ["E", "A", "D", "G", "B", "E"],
                "Drop D": ["D", "A", "D", "G", "B", "E"],
                "Open G": ["D", "G", "D", "G", "B", "D"],
                "Open D": ["D", "A", "D", "F#", "A", "D"],
                "DADGAD": ["D", "A", "D", "G", "A", "D"],
                "Half Step Down": ["D#", "G#", "C#", "F#", "A#", "D#"],
                "Full Step Down": ["D", "G", "C", "F", "A", "D"]
            ]
        case .bass:
            return [
                "Standard": ["E", "A", "D", "G"],
                "Drop D": ["D", "A", "D", "G"],
                "Half Step Down": ["D#", "G#", "C#", "F#"],
                "Full Step Down": ["D", "G", "C", "F"]
            ]
        case .ukulele:
            return [
                "Standard": ["G", "C", "E", "A"],
                "Low G": ["G", "C", "E", "A"],
                "Baritone": ["D", "G", "B", "E"]
            ]
        case .banjo:
            return [
                "Standard": ["G", "D", "G", "B", "D"],
                "Open G": ["G", "D", "G", "B", "D"],
                "Double C": ["C", "G", "C", "G", "C"]
            ]
        }
    }
    
    var advancedTechniques: [AdvancedTechnique] {
        switch self {
        case .guitar:
            return [.bend, .slide, .hammerOn, .pullOff, .vibrato, .palmMute, .harmonic, .tap, .sweep, .tremolo]
        case .bass:
            return [.slide, .hammerOn, .pullOff, .vibrato, .tap]
        case .ukulele:
            return [.slide, .hammerOn, .pullOff, .vibrato]
        case .banjo:
            return [.slide, .hammerOn, .pullOff, .vibrato, .tremolo]
        }
    }
}

enum SongSectionType: String, Codable, CaseIterable {
    case intro = "Intro"
    case verse = "Verse"
    case chorus = "Chorus"
    case bridge = "Bridge"
    case solo = "Solo"
    case outro = "Outro"
    case preChorus = "Pre-Chorus"
    case postChorus = "Post-Chorus"
    case instrumental = "Instrumental"
}

struct SongSection: Codable {
    let type: SongSectionType
    let startTime: Double
    let duration: Double
    
    var endTime: Double {
        startTime + duration
    }
} 