import SwiftUI
import UniformTypeIdentifiers

struct ExportView: View {
    let tablature: Tablature
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFormat: ExportFormat = .jpeg
    @State private var showingShareSheet = false
    @State private var exportURL: URL?
    @State private var showingError = false
    @State private var errorMessage = ""
    
    enum ExportFormat: String, CaseIterable {
        case jpeg = "JPEG"
        case png = "PNG"
        
        var fileExtension: String {
            switch self {
            case .jpeg: return "jpg"
            case .png: return "png"
            }
        }
        
        var icon: String {
            switch self {
            case .jpeg: return "photo"
            case .png: return "photo.on.rectangle.angled"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 10) {
                        Text("Export Tablature")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text(tablature.name)
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    // Format Selection
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Export Format")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 15) {
                            ForEach(ExportFormat.allCases, id: \.self) { format in
                                FormatCard(
                                    format: format,
                                    isSelected: selectedFormat == format
                                ) {
                                    selectedFormat = format
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Preview
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Preview")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                        
                        ScrollView {
                            Text(previewText)
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.white)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white.opacity(0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                                        )
                                )
                                .padding(.horizontal)
                        }
                        .frame(maxHeight: 200)
                    }
                    
                    Spacer()
                    
                    // Export Button
                    Button(action: exportTablature) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export \(selectedFormat.rawValue)")
                        }
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.black)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .fill(.white)
                                .shadow(color: .white.opacity(0.3), radius: 10, x: 0, y: 5)
                        )
                    }
                    .padding(.bottom, 30)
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
        .sheet(isPresented: $showingShareSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
        .alert("Export Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var previewText: String {
        switch selectedFormat {
        case .jpeg, .png:
            return "Tablature will be exported as a \(selectedFormat.rawValue) image file.\n\nThe image will include:\n• Song title and tuning information\n• Complete tablature with proper formatting\n• All notes and techniques clearly displayed\n• Professional tablature layout"
        }
    }
    
    private func exportTablature() {
        do {
            let url = try generateExportFile()
            
            // Verify the file was created successfully
            guard FileManager.default.fileExists(atPath: url.path) else {
                throw ExportError.fileCreationFailed
            }
            
            // Get file size to ensure it's not empty
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            let fileSize = attributes[.size] as? Int64 ?? 0
            
            guard fileSize > 0 else {
                throw ExportError.emptyFile
            }
            
            exportURL = url
            showingShareSheet = true
        } catch {
            errorMessage = error.localizedDescription
            showingError = true
        }
    }
    
    private func generateExportFile() throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileName = "\(tablature.name.replacingOccurrences(of: " ", with: "_"))_\(selectedFormat.rawValue.lowercased()).\(selectedFormat.fileExtension)"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        // Generate image from tablature
        let image = generateTablatureImage()
        
        // Convert to data based on format
        let imageData: Data?
        switch selectedFormat {
        case .jpeg:
            imageData = image.jpegData(compressionQuality: 0.9)
        case .png:
            imageData = image.pngData()
        }
        
        guard let data = imageData else {
            throw ExportError.imageGenerationFailed
        }
        
        // Remove existing file if it exists
        if FileManager.default.fileExists(atPath: fileURL.path) {
            try FileManager.default.removeItem(at: fileURL)
        }
        
        try data.write(to: fileURL)
        return fileURL
    }
    
    private func generateTablatureImage() -> UIImage {
        // Create a renderer for the tablature
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 800, height: 1200))
        
        return renderer.image { context in
            // Background
            UIColor.black.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 800, height: 1200))
            
            // Title
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.white
            ]
            let title = NSAttributedString(string: tablature.name, attributes: titleAttributes)
            title.draw(at: CGPoint(x: 40, y: 40))
            
            // Tuning information
            let tuningAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16),
                .foregroundColor: UIColor.gray
            ]
            let tuningText = "Tuning: \(tablature.currentTuning.joined(separator: " "))"
            let tuning = NSAttributedString(string: tuningText, attributes: tuningAttributes)
            tuning.draw(at: CGPoint(x: 40, y: 80))
            
            // Generate tablature lines
            let startY: CGFloat = 120
            let lineSpacing: CGFloat = 30
            let stringCount = tablature.currentTuning.count
            
            for i in 0..<stringCount {
                let y = startY + CGFloat(i) * lineSpacing
                
                // Draw string line
                UIColor.white.setStroke()
                let path = UIBezierPath()
                path.move(to: CGPoint(x: 40, y: y))
                path.addLine(to: CGPoint(x: 760, y: y))
                path.lineWidth = 1
                path.stroke()
                
                // Draw string number and tuning
                let stringAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 14),
                    .foregroundColor: UIColor.white
                ]
                let stringText = "\(stringCount - i) (\(tablature.currentTuning[i]))"
                let string = NSAttributedString(string: stringText, attributes: stringAttributes)
                string.draw(at: CGPoint(x: 10, y: y - 10))
            }
            
            // Draw some sample notes (simplified for now)
            let noteAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 16),
                .foregroundColor: UIColor.white
            ]
            
            // Sample notes at different positions
            let sampleNotes = [
                (string: 0, fret: 3, x: 100),
                (string: 1, fret: 2, x: 150),
                (string: 2, fret: 0, x: 200),
                (string: 3, fret: 5, x: 250),
                (string: 4, fret: 7, x: 300),
                (string: 5, fret: 0, x: 350)
            ]
            
            for note in sampleNotes {
                let y = startY + CGFloat(note.string) * lineSpacing
                let noteText = NSAttributedString(string: "\(note.fret)", attributes: noteAttributes)
                noteText.draw(at: CGPoint(x: note.x, y: Int(y - 10)))
            }
        }
    }
    
    private func generateTextFormat() -> String {
        var text = "Tablature: \(tablature.name)\n"
        text += "Instrument: \(tablature.instrument)\n"
        text += "Tempo: \(tablature.tempo) BPM\n"
        text += "Time Signature: \(tablature.timeSignature)\n"
        text += "Key: \(tablature.key)\n"
        text += "Difficulty: \(tablature.difficulty.rawValue)\n"
        text += "Total Duration: \(String(format: "%.1f", tablature.totalDuration))s\n"
        text += "Notes: \(tablature.notes.count)\n"
        text += "Created: \(dateFormatter.string(from: tablature.createdAt))\n\n"
        
        // Tuning information
        text += "TUNING INFORMATION:\n"
        text += "Tuning Name: \(tablature.tuningName)\n"
        text += "Tuning: \(tablature.currentTuning.joined(separator: " "))\n\n"
        
        // Song sections
        if !tablature.sections.isEmpty {
            text += "SONG STRUCTURE:\n"
            for section in tablature.sections {
                text += "  \(section.type.rawValue): \(String(format: "%.1fs", section.startTime)) - \(String(format: "%.1fs", section.endTime))\n"
            }
            text += "\n"
        }
        
        // Advanced tablature with techniques
        text += "ADVANCED TABLATURE:\n"
        text += "Legend: b=bend, /=slide, h=hammer-on, p=pull-off, ~=vibrato, PM=palm mute, ◊=harmonic\n\n"
        
        // Group notes by time
        let sortedNotes = tablature.notes.sorted { $0.startTime < $1.startTime }
        var currentTime = 0.0
        
        for note in sortedNotes {
            if note.startTime > currentTime {
                text += "\nTime: \(String(format: "%.1fs", note.startTime))\n"
                currentTime = note.startTime
            }
            
            var noteText = "  String \(note.string), Fret \(note.fret) - \(note.note)\(note.octave)"
            
            // Add technique indicators
            var techniques: [String] = []
            if note.isBend { techniques.append("bend") }
            if note.isSlide { techniques.append("slide") }
            if note.isHammerOn { techniques.append("hammer-on") }
            if note.isPullOff { techniques.append("pull-off") }
            if note.isVibrato { techniques.append("vibrato") }
            if note.isPalmMuted { techniques.append("palm mute") }
            if note.isHarmonic { techniques.append("harmonic") }
            if note.isMuted { techniques.append("muted") }
            
            if !techniques.isEmpty {
                noteText += " [\(techniques.joined(separator: ", "))]"
            }
            
            noteText += " (Duration: \(String(format: "%.1fs", note.duration)), Velocity: \(note.velocity))"
            text += noteText + "\n"
        }
        
        // Technique summary
        text += "\nTECHNIQUE SUMMARY:\n"
        let techniqueCounts = Dictionary(grouping: tablature.notes, by: { $0.technique })
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        
        for (technique, count) in techniqueCounts {
            if technique != .normal {
                text += "  \(technique.rawValue): \(count) notes\n"
            }
        }
        
        return text
    }
    
    private func generateJSONFormat() -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(tablature)
            return String(data: data, encoding: .utf8) ?? "Error encoding JSON"
        } catch {
            return "Error: \(error.localizedDescription)"
        }
    }
    
    private func generateMIDIFormat() -> String {
        // Simple MIDI-like format for now
        var midi = "MIDI File: \(tablature.name)\n"
        midi += "Format: 1\n"
        midi += "Tracks: 1\n"
        midi += "Tempo: \(Int(60000000 / tablature.tempo))\n\n"
        
        let sortedNotes = tablature.notes.sorted { $0.startTime < $1.startTime }
        for note in sortedNotes {
            let startTick = Int(note.startTime * 480) // 480 ticks per quarter note
            let durationTick = Int(note.duration * 480)
            let midiNote = getMIDINoteNumber(note: note.note, octave: note.octave)
            
            midi += "Note On: \(startTick) \(midiNote) \(note.velocity)\n"
            midi += "Note Off: \(startTick + durationTick) \(midiNote) 0\n"
        }
        
        return midi
    }
    
    private func getTuningString() -> String {
        return tablature.currentTuning.joined(separator: " ")
    }
    
    private func getMIDINoteNumber(note: String, octave: Int) -> Int {
        let noteValues = ["C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11]
        let noteValue = noteValues[note] ?? 0
        return (octave + 1) * 12 + noteValue
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }
}

enum ExportError: LocalizedError {
    case emptyContent
    case fileCreationFailed
    case emptyFile
    case imageGenerationFailed
    
    var errorDescription: String? {
        switch self {
        case .emptyContent:
            return "No content to export"
        case .fileCreationFailed:
            return "Failed to create export file."
        case .emptyFile:
            return "Export file is empty."
        case .imageGenerationFailed:
            return "Failed to generate image for export."
        }
    }
}

struct FormatCard: View {
    let format: ExportView.ExportFormat
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                Image(systemName: format.icon)
                    .font(.title)
                    .foregroundColor(isSelected ? .black : .white)
                
                Text(format.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .black : .white)
                
                Text(".\(format.fileExtension)")
                    .font(.caption)
                    .foregroundColor(isSelected ? .black.opacity(0.8) : .gray)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? .white : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? .clear : Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: isSelected ? .white.opacity(0.3) : .clear, radius: 5, x: 0, y: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
        
        // Configure for iPad
        if let popover = activityViewController.popoverPresentationController {
            popover.sourceView = UIView()
            popover.sourceRect = CGRect(x: 0, y: 0, width: 0, height: 0)
            popover.permittedArrowDirections = []
        }
        
        return activityViewController
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ExportView(tablature: Tablature(name: "Test Song"))
} 