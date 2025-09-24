import SwiftUI

struct NoteEditorView: View {
    @State var note: TablatureNote
    let instrument: Instrument
    let onSave: (TablatureNote) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var editedNote: TablatureNote
    
    init(note: TablatureNote, instrument: Instrument, onSave: @escaping (TablatureNote) -> Void) {
        self.note = note
        self.instrument = instrument
        self.onSave = onSave
        self._editedNote = State(initialValue: note)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                Form {
                    Section("Note Information") {
                        HStack {
                            Text("Note")
                                .foregroundColor(.white)
                            Spacer()
                            Text("\(editedNote.note)\(editedNote.octave)")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                        }
                        
                        HStack {
                            Text("String")
                                .foregroundColor(.white)
                            Spacer()
                            Picker("String", selection: $editedNote.string) {
                                ForEach(1...instrument.strings, id: \.self) { string in
                                    Text("\(string)").tag(string)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                        
                        HStack {
                            Text("Fret")
                                .foregroundColor(.white)
                            Spacer()
                            Picker("Fret", selection: $editedNote.fret) {
                                ForEach(0...24, id: \.self) { fret in
                                    Text("\(fret)").tag(fret)
                                }
                            }
                            .pickerStyle(SegmentedPickerStyle())
                        }
                    }
                    
                    Section("Timing") {
                        HStack {
                            Text("Start Time")
                                .foregroundColor(.white)
                            Spacer()
                            TextField("Start Time", value: $editedNote.startTime, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .foregroundColor(.white)
                        }
                        
                        HStack {
                            Text("Duration")
                                .foregroundColor(.white)
                            Spacer()
                            TextField("Duration", value: $editedNote.duration, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .foregroundColor(.white)
                        }
                        
                        HStack {
                            Text("Velocity")
                                .foregroundColor(.white)
                            Spacer()
                            Slider(value: Binding(
                                get: { Double(editedNote.velocity) },
                                set: { editedNote.velocity = Int($0) }
                            ), in: 1...127, step: 1)
                            .accentColor(.white)
                            Text("\(editedNote.velocity)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Section("Preview") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Current Position:")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            HStack {
                                Text("String \(editedNote.string)")
                                Spacer()
                                Text("Fret \(editedNote.fret)")
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            
                            Text("Note: \(editedNote.note)\(editedNote.octave)")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                            
                            Text("Time: \(String(format: "%.1fs", editedNote.startTime)) - \(String(format: "%.1fs", editedNote.startTime + editedNote.duration))")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.vertical, 5)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        onSave(editedNote)
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

#Preview {
    NoteEditorView(
        note: TablatureNote(
            string: 1,
            fret: 3,
            startTime: 0.0,
            duration: 0.5,
            velocity: 80,
            note: "C",
            octave: 4
        ),
        instrument: .guitar
    ) { _ in }
} 