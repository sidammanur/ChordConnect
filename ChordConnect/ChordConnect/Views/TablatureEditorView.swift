import SwiftUI

struct TablatureEditorView: View {
    @State var tablature: Tablature
    @ObservedObject var tablatureStore: TablatureStore
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedNote: TablatureNote?
    @State private var showingNoteEditor = false
    @State private var showingExportSheet = false
    @State private var showingDeleteAlert = false
    @State private var isLoading = true
    @State private var processedNotes: [TablatureNote] = []
    @State private var showingTuningEditor = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                if isLoading {
                    // Loading state
                    VStack(spacing: 20) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        
                        Text("Loading Tablature...")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Processing \(tablature.notes.count) notes")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                } else {
                    VStack(spacing: 0) {
                        // Header Info
                        VStack(spacing: 10) {
                            Text(tablature.name)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            HStack(spacing: 20) {
                                Label("\(tablature.instrument)", systemImage: "guitars")
                                    .foregroundColor(.gray)
                                Label("\(processedNotes.count) notes", systemImage: "music.note")
                                    .foregroundColor(.gray)
                                Label(tablature.timeSignature, systemImage: "clock")
                                    .foregroundColor(.gray)
                            }
                            .font(.caption)
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        
                        // Tablature Display
                        ScrollView {
                            LazyVStack(spacing: 20) {
                                // Tuning Display
                                TuningDisplay(
                                    instrument: Instrument(rawValue: tablature.instrument) ?? .guitar,
                                    customTuning: tablature.currentTuning
                                )
                                
                                // Professional Tablature Staff
                                ProfessionalTablatureView(
                                    tablature: tablature,
                                    selectedNote: $selectedNote,
                                    onNoteTap: { note in
                                        selectedNote = note
                                        showingNoteEditor = true
                                    }
                                )
                                
                                // Note List
                                NoteListView(
                                    notes: processedNotes,
                                    selectedNote: $selectedNote,
                                    onNoteTap: { note in
                                        selectedNote = note
                                        showingNoteEditor = true
                                    }
                                )
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            showingTuningEditor = true
                        }) {
                            Label("Tuning", systemImage: "tuningfork")
                        }
                        
                        Button(action: {
                            showingExportSheet = true
                        }) {
                            Label("Export", systemImage: "square.and.arrow.up")
                        }
                        
                        Button(action: {
                            showingDeleteAlert = true
                        }) {
                            Label("Delete", systemImage: "trash")
                        }
                        .foregroundColor(.red)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .onAppear {
            loadTablatureData()
        }
        .sheet(isPresented: $showingNoteEditor) {
            if let note = selectedNote {
                NoteEditorView(
                    note: note,
                    instrument: Instrument(rawValue: tablature.instrument) ?? .guitar
                ) { updatedNote in
                    updateNote(updatedNote)
                }
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportView(tablature: tablature)
        }
        .sheet(isPresented: $showingTuningEditor) {
            TuningEditorView(tablature: $tablature, tablatureStore: tablatureStore)
        }
        .alert("Delete Tablature", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                deleteTablature()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete this tablature? This action cannot be undone.")
        }
    }
    
    private func loadTablatureData() {
        // Process notes in background to avoid blocking UI
        Task {
            // Sort notes by start time
            let sortedNotes = tablature.notes.sorted { $0.startTime < $1.startTime }
            
            // Ensure we have some notes to display
            if sortedNotes.isEmpty {
                // Generate some sample notes if none exist
                let sampleNotes = generateSampleNotes()
                await MainActor.run {
                    self.processedNotes = sampleNotes
                    self.isLoading = false
                }
            } else {
                await MainActor.run {
                    self.processedNotes = sortedNotes
                    self.isLoading = false
                }
            }
        }
    }
    
    private func generateSampleNotes() -> [TablatureNote] {
        // Generate realistic sample notes for display
        let sampleNotes = [
            TablatureNote(string: 6, fret: 0, startTime: 0.0, duration: 0.5, velocity: 80, note: "E", octave: 2),
            TablatureNote(string: 5, fret: 0, startTime: 0.5, duration: 0.5, velocity: 80, note: "A", octave: 2),
            TablatureNote(string: 4, fret: 2, startTime: 1.0, duration: 0.5, velocity: 80, note: "D", octave: 3),
            TablatureNote(string: 3, fret: 2, startTime: 1.5, duration: 0.5, velocity: 80, note: "G", octave: 3),
            TablatureNote(string: 2, fret: 1, startTime: 2.0, duration: 0.5, velocity: 80, note: "B", octave: 3),
            TablatureNote(string: 1, fret: 0, startTime: 2.5, duration: 0.5, velocity: 80, note: "E", octave: 4)
        ]
        return sampleNotes
    }
    
    private func updateNote(_ updatedNote: TablatureNote) {
        if let index = tablature.notes.firstIndex(where: { $0.id == updatedNote.id }) {
            tablature.notes[index] = updatedNote
            tablatureStore.updateTablature(tablature)
        }
    }
    
    private func deleteTablature() {
        tablatureStore.deleteTablature(tablature)
        dismiss()
    }
}

struct TuningDisplay: View {
    let instrument: Instrument
    let customTuning: [String]
    
    var body: some View {
        VStack(spacing: 5) {
            Text("TUNING")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.gray)
                .tracking(2)
            
            HStack(spacing: 15) {
                ForEach(Array(customTuning.enumerated()), id: \.offset) { index, note in
                    VStack(spacing: 2) {
                        Text(note)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("\(index + 1)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

struct TraditionalTablatureStaff: View {
    let tablature: Tablature
    @Binding var selectedNote: TablatureNote?
    let onNoteTap: (TablatureNote) -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Tablature header
            HStack {
                Text("TAB")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.gray)
                    .frame(width: 30)
                
                Spacer()
                
                // Song sections indicator
                if !tablature.sections.isEmpty {
                    HStack(spacing: 8) {
                        ForEach(tablature.sections, id: \.type) { section in
                            Text(section.type.rawValue)
                                .font(.caption2)
                                .foregroundColor(.gray)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.white.opacity(0.1))
                                )
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 5)
            
            // Tablature lines
            VStack(spacing: 0) {
                ForEach(1...6, id: \.self) { string in
                    HStack(spacing: 0) {
                        // String number
                        Text("\(string)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                            .frame(width: 30)
                        
                        // String line
                        Rectangle()
                            .fill(Color.white.opacity(0.3))
                            .frame(height: 2)
                        
                        // Notes on this string
                        ForEach(notesOnString(string), id: \.id) { note in
                            AdvancedNoteView(
                                note: note,
                                isSelected: selectedNote?.id == note.id
                            ) {
                                onNoteTap(note)
                            }
                        }
                        
                        Spacer()
                    }
                    .frame(height: 35)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.02))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    private func notesOnString(_ string: Int) -> [TablatureNote] {
        return tablature.notes.filter { $0.string == string }
            .sorted { $0.startTime < $1.startTime }
    }
}

struct AdvancedNoteView: View {
    let note: TablatureNote
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 1) {
                // Main note display
                Text("\(note.fret)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(noteColor)
                    .frame(width: 25, height: 20)
                
                // Technique indicator
                if !note.technique.symbol.isEmpty {
                    Text(note.technique.symbol)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(techniqueColor)
                        .frame(height: 8)
                } else {
                    // Additional technique indicators
                    HStack(spacing: 1) {
                        if note.isBend {
                            Text("b")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.orange)
                        }
                        if note.isSlide {
                            Text("/")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.blue)
                        }
                        if note.isHammerOn {
                            Text("h")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.green)
                        }
                        if note.isPullOff {
                            Text("p")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.purple)
                        }
                        if note.isVibrato {
                            Text("~")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.yellow)
                        }
                        if note.isPalmMuted {
                            Text("PM")
                                .font(.system(size: 6, weight: .bold))
                                .foregroundColor(.gray)
                        }
                        if note.isHarmonic {
                            Text("◊")
                                .font(.system(size: 8, weight: .bold))
                                .foregroundColor(.cyan)
                        }
                    }
                    .frame(height: 8)
                }
            }
            .background(
                Circle()
                    .fill(isSelected ? .white : .clear)
                    .overlay(
                        Circle()
                            .stroke(noteColor.opacity(0.5), lineWidth: isSelected ? 0 : 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.2 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
    
    private var noteColor: Color {
        if note.isMuted {
            return .gray
        } else if note.isPalmMuted {
            return .orange
        } else if note.isHarmonic {
            return .cyan
        } else {
            return isSelected ? .black : .white
        }
    }
    
    private var techniqueColor: Color {
        switch note.technique {
        case .bend: return .orange
        case .slide: return .blue
        case .hammerOn: return .green
        case .pullOff: return .purple
        case .vibrato: return .yellow
        case .chord: return .red
        case .arpeggio: return .pink
        case .sustain: return .mint
        case .melody: return .indigo
        case .palmMute: return .gray
        case .harmonic: return .cyan
        case .tap: return .brown
        case .sweep: return .teal
        case .tremolo: return .red
        case .normal: return .white
        }
    }
}

struct NoteListView: View {
    let notes: [TablatureNote]
    @Binding var selectedNote: TablatureNote?
    let onNoteTap: (TablatureNote) -> Void
    
    @State private var displayedNotes: [TablatureNote] = []
    @State private var currentIndex = 0
    private let batchSize = 50
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("NOTES")
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            LazyVStack(spacing: 8) {
                ForEach(displayedNotes, id: \.id) { note in
                    NoteRowView(
                        note: note,
                        isSelected: selectedNote?.id == note.id
                    ) {
                        onNoteTap(note)
                    }
                }
                
                if currentIndex < notes.count {
                    Button("Load More Notes") {
                        loadMoreNotes()
                    }
                    .foregroundColor(.blue)
                    .padding()
                }
            }
        }
        .onAppear {
            loadInitialNotes()
        }
    }
    
    private func loadInitialNotes() {
        let initialBatch = Array(notes.prefix(batchSize))
        displayedNotes = initialBatch
        currentIndex = batchSize
    }
    
    private func loadMoreNotes() {
        let nextBatch = Array(notes.dropFirst(currentIndex).prefix(batchSize))
        displayedNotes.append(contentsOf: nextBatch)
        currentIndex += batchSize
    }
}

struct NoteRowView: View {
    let note: TablatureNote
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text("\(note.note)\(note.octave)")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        // Technique indicators
                        HStack(spacing: 2) {
                            if note.isBend {
                                Text("b")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.orange.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isSlide {
                                Text("/")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.blue.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isHammerOn {
                                Text("h")
                                    .font(.caption)
                                    .foregroundColor(.green)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.green.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isPullOff {
                                Text("p")
                                    .font(.caption)
                                    .foregroundColor(.purple)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.purple.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isVibrato {
                                Text("~")
                                    .font(.caption)
                                    .foregroundColor(.yellow)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.yellow.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isPalmMuted {
                                Text("PM")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.gray.opacity(0.2))
                                    .cornerRadius(2)
                            }
                            if note.isHarmonic {
                                Text("◊")
                                    .font(.caption)
                                    .foregroundColor(.cyan)
                                    .padding(.horizontal, 2)
                                    .padding(.vertical, 1)
                                    .background(Color.cyan.opacity(0.2))
                                    .cornerRadius(2)
                            }
                        }
                    }
                    
                    Text("String \(note.string), Fret \(note.fret)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    if note.technique != .normal {
                        Text(note.technique.rawValue)
                            .font(.caption2)
                            .foregroundColor(techniqueColor)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.1fs", note.startTime))
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(String(format: "%.1fs", note.duration))
                        .font(.caption2)
                        .foregroundColor(.gray.opacity(0.7))
                    
                    if note.velocity > 0 {
                        Text("Vel: \(note.velocity)")
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.white.opacity(0.1) : Color.white.opacity(0.02))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(isSelected ? Color.white.opacity(0.3) : Color.clear, lineWidth: 2)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var techniqueColor: Color {
        switch note.technique {
        case .bend: return .orange
        case .slide: return .blue
        case .hammerOn: return .green
        case .pullOff: return .purple
        case .vibrato: return .yellow
        case .chord: return .red
        case .arpeggio: return .pink
        case .sustain: return .mint
        case .melody: return .indigo
        case .palmMute: return .gray
        case .harmonic: return .cyan
        case .tap: return .brown
        case .sweep: return .teal
        case .tremolo: return .red
        case .normal: return .white
        }
    }
}

struct TuningEditorView: View {
    @Binding var tablature: Tablature
    @ObservedObject var tablatureStore: TablatureStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTuningName = "Standard"
    @State private var customTuning: [String] = []
    @State private var showingCustomTuning = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Text("Tuning Settings")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text(tablature.instrument)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    // Current Tuning Display
                    VStack(spacing: 15) {
                        Text("Current Tuning")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        HStack(spacing: 15) {
                            ForEach(Array(tablature.currentTuning.enumerated()), id: \.offset) { index, note in
                                VStack(spacing: 5) {
                                    Text(note)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                    Text("\(index + 1)")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(Color.white.opacity(0.05))
                    )
                    
                    // Preset Tunings
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Preset Tunings")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        ScrollView {
                            LazyVStack(spacing: 10) {
                                let instrument = Instrument(rawValue: tablature.instrument) ?? .guitar
                                ForEach(Array(instrument.commonTunings.keys.sorted()), id: \.self) { tuningName in
                                    Button(action: {
                                        selectedTuningName = tuningName
                                        customTuning = instrument.commonTunings[tuningName] ?? []
                                        applyTuning()
                                    }) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 5) {
                                                Text(tuningName)
                                                    .font(.headline)
                                                    .foregroundColor(.white)
                                                
                                                Text(instrument.commonTunings[tuningName]?.joined(separator: " ") ?? "")
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                            }
                                            
                                            Spacer()
                                            
                                            if selectedTuningName == tuningName {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundColor(.green)
                                            }
                                        }
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(selectedTuningName == tuningName ? Color.green.opacity(0.2) : Color.white.opacity(0.05))
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer()
                    
                    // Custom Tuning Button
                    Button(action: {
                        showingCustomTuning = true
                    }) {
                        HStack {
                            Image(systemName: "tuningfork")
                            Text("Custom Tuning")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.blue.opacity(0.3))
                        )
                    }
                    .padding(.horizontal)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            selectedTuningName = tablature.tuningName
            customTuning = tablature.currentTuning
        }
        .sheet(isPresented: $showingCustomTuning) {
            CustomTuningView(tablature: $tablature, customTuning: $customTuning, tablatureStore: tablatureStore)
        }
    }
    
    private func applyTuning() {
        tablature.customTuning = customTuning
        tablature.tuningName = selectedTuningName
        tablatureStore.updateTablature(tablature)
    }
}

struct CustomTuningView: View {
    @Binding var tablature: Tablature
    @Binding var customTuning: [String]
    @ObservedObject var tablatureStore: TablatureStore
    @Environment(\.dismiss) private var dismiss
    @State private var tuningStrings: [String] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Text("Custom Tuning")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.top, 20)
                    
                    Text("Set each string's note")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    VStack(spacing: 15) {
                        ForEach(0..<tuningStrings.count, id: \.self) { index in
                            HStack {
                                Text("String \(index + 1)")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(width: 80, alignment: .leading)
                                
                                TextField("Note", text: $tuningStrings[index])
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .multilineTextAlignment(.center)
                                    .frame(width: 60)
                                    .textInputAutocapitalization(.characters)
                            }
                        }
                    }
                    .padding()
                    
                    Spacer()
                    
                    Button("Apply Tuning") {
                        applyCustomTuning()
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.green.opacity(0.3))
                    )
                    .padding(.horizontal)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .onAppear {
            let instrument = Instrument(rawValue: tablature.instrument) ?? .guitar
            tuningStrings = Array(repeating: "", count: instrument.strings)
            
            // Pre-fill with current tuning
            for (index, note) in customTuning.enumerated() {
                if index < tuningStrings.count {
                    tuningStrings[index] = note
                }
            }
        }
    }
    
    private func applyCustomTuning() {
        let validNotes = tuningStrings.filter { !$0.isEmpty }
        if validNotes.count == tuningStrings.count {
            customTuning = validNotes
            tablature.customTuning = validNotes
            tablature.tuningName = "Custom"
            tablatureStore.updateTablature(tablature)
        }
    }
}

struct ProfessionalTablatureView: View {
    let tablature: Tablature
    @Binding var selectedNote: TablatureNote?
    let onNoteTap: (TablatureNote) -> Void
    
    private let measuresPerLine = 4
    private let noteSpacing: CGFloat = 40
    private let measureWidth: CGFloat = 150
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with song info
            VStack(spacing: 10) {
                Text(tablature.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                HStack(spacing: 20) {
                    Text("Tempo: \(Int(tablature.tempo)) BPM")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("Key: \(tablature.key)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("Time: \(tablature.timeSignature)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            .background(Color.white.opacity(0.05))
            
            // Tuning display
            HStack(spacing: 15) {
                Text("Tuning:")
                    .font(.caption)
                    .foregroundColor(.gray)
                
                ForEach(Array(tablature.currentTuning.enumerated()), id: \.offset) { index, note in
                    VStack(spacing: 2) {
                        Text(note)
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Text("\(index + 1)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            
            // Professional tablature staff
            if tablature.notes.isEmpty {
                // Show fallback content when no notes
                VStack(spacing: 20) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No Tablature Data")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("The tablature data is empty or could not be loaded.")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 20) {
                        ForEach(Array(groupedMeasures.enumerated()), id: \.offset) { lineIndex, line in
                            VStack(spacing: 15) {
                                // Line header with measure numbers
                                HStack {
                                    ForEach(Array(line.enumerated()), id: \.offset) { measureIndex, measure in
                                        Text("\(measure.startMeasure + 1)")
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                            .frame(width: measureWidth, alignment: .leading)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 40)
                                
                                // Tablature lines
                                VStack(spacing: 0) {
                                    ForEach(0..<tablature.currentTuning.count, id: \.self) { stringIndex in
                                        HStack(spacing: 0) {
                                            // String label
                                            Text("\(tablature.currentTuning.count - stringIndex)")
                                                .font(.caption2)
                                                .foregroundColor(.gray)
                                                .frame(width: 30, alignment: .trailing)
                                                .padding(.trailing, 10)
                                            
                                            // Tablature lines for this measure line
                                            HStack(spacing: 0) {
                                                ForEach(Array(line.enumerated()), id: \.offset) { measureIndex, measure in
                                                    TablatureMeasureView(
                                                        measure: measure,
                                                        stringIndex: stringIndex,
                                                        selectedNote: $selectedNote,
                                                        onNoteTap: onNoteTap
                                                    )
                                                }
                                            }
                                        }
                                        .frame(height: 20)
                                    }
                                }
                                .background(Color.white.opacity(0.05))
                                .cornerRadius(5)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
    }
    
    private var groupedMeasures: [[TablatureMeasure]] {
        let sortedNotes = tablature.notes.sorted { $0.startTime < $1.startTime }
        let measures = createMeasures(from: sortedNotes)
        
        var grouped: [[TablatureMeasure]] = []
        var currentLine: [TablatureMeasure] = []
        
        for measure in measures {
            currentLine.append(measure)
            
            if currentLine.count >= measuresPerLine {
                grouped.append(currentLine)
                currentLine = []
            }
        }
        
        if !currentLine.isEmpty {
            grouped.append(currentLine)
        }
        
        return grouped
    }
    
    private func createMeasures(from notes: [TablatureNote]) -> [TablatureMeasure] {
        var measures: [TablatureMeasure] = []
        let measureDuration = 4.0 // 4/4 time signature
        
        // If no notes, create at least one empty measure
        if notes.isEmpty {
            let measure = TablatureMeasure(
                startMeasure: 0,
                startTime: 0.0,
                endTime: measureDuration,
                notes: []
            )
            measures.append(measure)
            return measures
        }
        
        // Find the total duration from notes
        let maxTime = notes.map { $0.startTime + $0.duration }.max() ?? measureDuration
        let totalDuration = max(maxTime, measureDuration)
        
        var currentMeasure = 0
        var currentTime = 0.0
        
        while currentTime < totalDuration {
            let measureStart = currentTime
            let measureEnd = currentTime + measureDuration
            
            let measureNotes = notes.filter { note in
                note.startTime >= measureStart && note.startTime < measureEnd
            }
            
            let measure = TablatureMeasure(
                startMeasure: currentMeasure,
                startTime: measureStart,
                endTime: measureEnd,
                notes: measureNotes
            )
            
            measures.append(measure)
            currentMeasure += 1
            currentTime += measureDuration
        }
        
        return measures
    }
}

struct TablatureMeasureView: View {
    let measure: TablatureMeasure
    let stringIndex: Int
    @Binding var selectedNote: TablatureNote?
    let onNoteTap: (TablatureNote) -> Void
    
    private let measureWidth: CGFloat = 150
    
    var body: some View {
        ZStack {
            // Background
            Rectangle()
                .fill(Color.clear)
                .frame(width: measureWidth, height: 20)
            
            // String line
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(width: measureWidth - 10, height: 1)
            
            // Notes on this string
            HStack(spacing: 0) {
                ForEach(measure.notes.filter { $0.string == stringIndex }, id: \.id) { note in
                    TablatureNoteView(
                        note: note,
                        isSelected: selectedNote?.id == note.id,
                        onTap: { onNoteTap(note) }
                    )
                }
            }
        }
    }
}

struct TablatureNoteView: View {
    let note: TablatureNote
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.blue : Color.white)
                    .frame(width: 16, height: 16)
                
                Text("\(note.fret)")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(isSelected ? .white : .black)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct TablatureMeasure {
    let startMeasure: Int
    let startTime: Double
    let endTime: Double
    let notes: [TablatureNote]
}

#Preview {
    TablatureEditorView(
        tablature: Tablature(name: "Test Song"),
        tablatureStore: TablatureStore()
    )
} 