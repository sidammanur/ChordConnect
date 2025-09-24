import SwiftUI

struct ProcessingView: View {
    @StateObject private var apiService = APIService()
    let selectedAudioURL: URL
    let selectedInstrument: Instrument
    @ObservedObject var tablatureStore: TablatureStore
    
    @Environment(\.dismiss) private var dismiss
    @State private var showingTablatureEditor = false
    @State private var processedTablature: Tablature?
    @State private var showingError = false
    @State private var errorMessage = ""
    @State private var rotationAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var showingTuningSelection = true
    @State private var selectedTuningName = "Standard"
    @State private var customTuning: [String] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                if showingTuningSelection {
                    // Tuning Selection View
                    TuningSelectionView(
                        instrument: selectedInstrument,
                        selectedTuningName: $selectedTuningName,
                        customTuning: $customTuning,
                        onStartProcessing: {
                            showingTuningSelection = false
                            startProcessing()
                        }
                    )
                } else {
                    // Processing View
                    VStack(spacing: 30) {
                        // Header
                        VStack(spacing: 10) {
                            Text("Processing Audio")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text(fileName)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 20)
                        
                        Spacer()
                        
                        // Progress Section with fluid animations
                        VStack(spacing: 25) {
                            // Animated Progress Circle
                            ZStack {
                                // Outer ring
                                Circle()
                                    .stroke(Color.white.opacity(0.1), lineWidth: 8)
                                    .frame(width: 140, height: 140)
                                
                                // Progress ring
                                Circle()
                                    .trim(from: 0, to: apiService.progress)
                                    .stroke(
                                        LinearGradient(
                                            gradient: Gradient(colors: [.white, .gray]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                    )
                                    .frame(width: 140, height: 140)
                                    .rotationEffect(.degrees(-90))
                                    .animation(.easeInOut(duration: 0.3), value: apiService.progress)
                                    .scaleEffect(apiService.isProcessing ? 1.0 : 0.95)
                                    .animation(.easeInOut(duration: 0.5), value: apiService.isProcessing)
                                
                                // Center content
                                VStack {
                                    Text("\(Int(apiService.progress * 100))%")
                                        .font(.title)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .animation(.easeInOut(duration: 0.3), value: apiService.progress)
                                    
                                    Text("Complete")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                
                                // Rotating dots
                                if apiService.isProcessing {
                                    ForEach(0..<8, id: \.self) { index in
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 4, height: 4)
                                            .offset(y: -70)
                                            .rotationEffect(.degrees(Double(index) * 45 + rotationAngle))
                                            .opacity(0.6)
                                            .animation(.linear(duration: 2.0).repeatForever(autoreverses: false), value: rotationAngle)
                                    }
                                }
                            }
                            
                            // Current Step with pulse animation
                            VStack(spacing: 8) {
                                Text(apiService.currentStep)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)
                                    .scaleEffect(pulseScale)
                                    .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseScale)
                                    .animation(.easeInOut(duration: 0.3), value: apiService.currentStep)
                                
                                // Step indicators with fluid transitions
                                HStack(spacing: 15) {
                                    StepIndicator(step: "Audio", isCompleted: apiService.progress >= 0.2, isCurrent: apiService.progress >= 0.1 && apiService.progress < 0.3)
                                    StepIndicator(step: "MIDI", isCompleted: apiService.progress >= 0.4, isCurrent: apiService.progress >= 0.3 && apiService.progress < 0.5)
                                    StepIndicator(step: "Tablature", isCompleted: apiService.progress >= 0.7, isCurrent: apiService.progress >= 0.5 && apiService.progress < 0.8)
                                    StepIndicator(step: "Complete", isCompleted: apiService.progress >= 1.0, isCurrent: apiService.progress >= 0.8 && apiService.progress < 1.0)
                                }
                                .animation(.easeInOut(duration: 0.3), value: apiService.progress)
                            }
                        }
                        
                        Spacer()
                        
                        // Action Buttons
                        if apiService.isProcessing {
                            VStack(spacing: 15) {
                                // Animated loading indicator
                                HStack(spacing: 8) {
                                    ForEach(0..<3, id: \.self) { index in
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 8, height: 8)
                                            .scaleEffect(pulseScale)
                                            .animation(
                                                .easeInOut(duration: 0.6)
                                                .repeatForever(autoreverses: true)
                                                .delay(Double(index) * 0.2),
                                                value: pulseScale
                                            )
                                    }
                                }
                                
                                Text("Please wait while we process your audio...")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                        } else if processedTablature != nil {
                            VStack(spacing: 15) {
                                Button(action: {
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                        showingTablatureEditor = true
                                    }
                                }) {
                                    HStack {
                                        Image(systemName: "music.note.list")
                                        Text("View Tablature")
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
                                
                                Button(action: {
                                    dismiss()
                                }) {
                                    Text("Done")
                                        .font(.body)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if !apiService.isProcessing && !showingTuningSelection {
                        Button("Cancel") {
                            dismiss()
                        }
                        .foregroundColor(.white)
                    }
                }
            }
        }
        .onAppear {
            startAnimations()
        }
        .onDisappear {
            cleanupFileAccess()
        }
        .sheet(isPresented: $showingTablatureEditor) {
            if let tablature = processedTablature {
                TablatureDisplayView(tablature: tablature)
            }
        }
        .alert("Processing Error", isPresented: $showingError) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var fileName: String {
        selectedAudioURL.deletingPathExtension().lastPathComponent
    }
    
    private func startAnimations() {
        // Start rotating animation
        withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
            rotationAngle = 360
        }
        
        // Start pulse animation
        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseScale = 1.2
        }
    }
    
    private func startProcessing() {
        Task {
            do {
                // Use API service to convert audio to tablature
                let tablature = try await apiService.convertAudioToTablature(
                    audioURL: selectedAudioURL,
                    instrument: selectedInstrument
                )
                
                await MainActor.run {
                    processedTablature = tablature
                    tablatureStore.saveTablature(tablature)
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    showingError = true
                }
            }
        }
    }
    
    // Clean up security-scoped URL when view disappears
    private func cleanupFileAccess() {
        selectedAudioURL.stopAccessingSecurityScopedResource()
        print("🔐 Stopped accessing security-scoped resource")
    }
    

}

struct StepIndicator: View {
    let step: String
    let isCompleted: Bool
    let isCurrent: Bool
    
    var body: some View {
        VStack(spacing: 5) {
            Circle()
                .fill(indicatorColor)
                .frame(width: 12, height: 12)
                .scaleEffect(isCurrent ? 1.3 : 1.0)
                .animation(.easeInOut(duration: 0.3), value: isCurrent)
            
            Text(step)
                .font(.caption2)
                .foregroundColor(indicatorColor)
        }
    }
    
    private var indicatorColor: Color {
        if isCompleted {
            return .white
        } else if isCurrent {
            return .white
        } else {
            return .gray.opacity(0.3)
        }
    }
}

struct TuningSelectionView: View {
    let instrument: Instrument
    @Binding var selectedTuningName: String
    @Binding var customTuning: [String]
    let onStartProcessing: () -> Void
    
    @State private var showingCustomTuning = false
    
    var body: some View {
        VStack(spacing: 25) {
            // Header
            VStack(spacing: 10) {
                Text("Select Tuning")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text("Choose the tuning for your \(instrument.rawValue.lowercased())")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
            .padding(.top, 20)
            
            // Current Tuning Display
            VStack(spacing: 15) {
                Text("Current Tuning")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 15) {
                    ForEach(Array(getCurrentTuning().enumerated()), id: \.offset) { index, note in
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
                        ForEach(Array(instrument.commonTunings.keys.sorted()), id: \.self) { tuningName in
                            Button(action: {
                                selectedTuningName = tuningName
                                customTuning = instrument.commonTunings[tuningName] ?? []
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
            
            // Start Processing Button
            Button(action: onStartProcessing) {
                HStack {
                    Image(systemName: "play.fill")
                    Text("Start Processing")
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
            .padding(.horizontal)
        }
        .padding()
        .onAppear {
            selectedTuningName = "Standard"
            customTuning = instrument.defaultTuning
        }
        .sheet(isPresented: $showingCustomTuning) {
            CustomTuningSelectionView(
                instrument: instrument,
                customTuning: $customTuning,
                selectedTuningName: $selectedTuningName
            )
        }
    }
    
    private func getCurrentTuning() -> [String] {
        if selectedTuningName == "Custom" {
            return customTuning
        } else {
            return instrument.commonTunings[selectedTuningName] ?? instrument.defaultTuning
        }
    }
}

struct CustomTuningSelectionView: View {
    let instrument: Instrument
    @Binding var customTuning: [String]
    @Binding var selectedTuningName: String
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
            selectedTuningName = "Custom"
        }
    }
}

#Preview {
    ProcessingView(
        selectedAudioURL: URL(fileURLWithPath: "/test.mp3"),
        selectedInstrument: .guitar,
        tablatureStore: TablatureStore()
    )
} 