import SwiftUI

struct TablatureDisplayView: View {
    let tablature: Tablature
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Text(tablature.name)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("\(tablature.instrument) • \(tablature.tempo) BPM • \(tablature.timeSignature)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    // Tablature Content
                    ScrollView {
                        VStack(alignment: .leading, spacing: 15) {
                            // Notes section
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Notes (\(tablature.notes.count))")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                ForEach(Array(tablature.notes.enumerated()), id: \.offset) { index, note in
                                    NoteRowView(note: note, index: index + 1)
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.05))
                            )
                            
                            // ASCII Tablature (if available)
                            if let rawTablature = tablature.rawTablature, !rawTablature.isEmpty {
                                VStack(alignment: .leading, spacing: 10) {
                                    Text("ASCII Tablature")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    Text(rawTablature)
                                        .font(.system(.body, design: .monospaced))
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 10)
                                                .fill(Color.white.opacity(0.05))
                                        )
                                }
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                    
                    // Action Buttons
                    VStack(spacing: 15) {
                        Button(action: {
                            // TODO: Add export functionality
                        }) {
                            HStack {
                                Image(systemName: "square.and.arrow.up")
                                Text("Export Tablature")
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
                        
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Done")
                                .font(.body)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

struct TablatureNoteRowView: View {
    let note: TablatureNote
    let index: Int
    
    var body: some View {
        HStack {
            Text("\(index)")
                .font(.caption)
                .foregroundColor(.gray)
                .frame(width: 30, alignment: .leading)
            
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("String \(note.string)")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text("Fret \(note.fret)")
                        .font(.subheadline)
                        .foregroundColor(.white)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text(note.note)
                        .font(.subheadline)
                        .foregroundColor(.green)
                    
                    if note.octave > 0 {
                        Text("(\(note.octave))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack {
                    Text("Time: \(String(format: "%.2f", note.startTime))s")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text("Duration: \(String(format: "%.2f", note.duration))s")
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text("•")
                        .foregroundColor(.gray)
                    
                    Text("Velocity: \(note.velocity)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 5)
    }
}

#Preview {
    TablatureDisplayView(
        tablature: Tablature(
            name: "Sample Tablature",
            instrument: "guitar",
            notes: [
                TablatureNote(string: 1, fret: 3, startTime: 0.0, duration: 0.5, velocity: 80, note: "G", octave: 3, technique: .normal),
                TablatureNote(string: 2, fret: 2, startTime: 0.5, duration: 0.5, velocity: 80, note: "C", octave: 4, technique: .normal)
            ],
            tempo: 120.0,
            timeSignature: "4/4"
        )
    )
} 