import SwiftUI
import UniformTypeIdentifiers

struct MainScreenView: View {
    @StateObject private var audioProcessor = AudioProcessor()
    @StateObject private var tablatureStore = TablatureStore()
    @State private var showingFilePicker = false
    @State private var showingInstrumentPicker = false
    @State private var selectedInstrument: Instrument = .guitar
    @State private var showingSavedTablatures = false
    @State private var showingRecentFiles = false
    @State private var showingProcessingView = false
    @State private var selectedAudioURL: URL?
    @State private var buttonScale: CGFloat = 1.0
    @State private var cardOpacity: Double = 0.0
    @State private var cardOffset: CGFloat = 50
    
    var recentTablatures: [Tablature] {
        Array(tablatureStore.savedTablatures.prefix(5))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header with fluid entrance
                    VStack(spacing: 10) {
                        Text("ChordConnect")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Convert your audio to tablature")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
                    
                    Spacer()
                    
                    // Main Add Button with fluid animations
                    VStack(spacing: 20) {
                        Button(action: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                buttonScale = 0.95
                            }
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                    buttonScale = 1.0
                                }
                                showingInstrumentPicker = true
                            }
                        }) {
                            VStack(spacing: 15) {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 80))
                                    .foregroundColor(.white)
                                    .shadow(color: .white.opacity(0.3), radius: 15, x: 0, y: 8)
                                
                                Text("Add Audio File")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                
                                Text("Convert MP3 to tablature")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            .padding(40)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                                    )
                                    .shadow(color: .white.opacity(0.1), radius: 20, x: 0, y: 10)
                            )
                        }
                        .scaleEffect(buttonScale)
                        .opacity(cardOpacity)
                        .offset(y: cardOffset)
                        
                        // Instrument indicator
                        HStack {
                            Image(systemName: "guitars")
                                .foregroundColor(.white)
                            Text("Selected: \(selectedInstrument.rawValue)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .opacity(cardOpacity)
                        .offset(y: cardOffset)
                    }
                    
                    Spacer()
                    
                    // Quick Actions with staggered animation
                    VStack(spacing: 15) {
                        QuickActionButton(
                            title: "Saved Tablatures",
                            subtitle: "\(tablatureStore.savedTablatures.count) files",
                            icon: "folder.fill",
                            color: .white,
                            delay: 0.0
                        ) {
                            showingSavedTablatures = true
                        }
                        
                        QuickActionButton(
                            title: "Recent Files",
                            subtitle: "\(recentTablatures.count) recent conversions",
                            icon: "clock.fill",
                            color: .white,
                            delay: 0.2
                        ) {
                            showingRecentFiles = true
                        }
                    }
                    .padding(.horizontal, 20)
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
                }
                .padding()
            }
            .navigationBarHidden(true)
            .onAppear {
                startEntranceAnimation()
            }
        }
        .sheet(isPresented: $showingInstrumentPicker) {
            InstrumentPickerView(selectedInstrument: $selectedInstrument) {
                showingFilePicker = true
            }
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [UTType.audio],
            allowsMultipleSelection: false
        ) { result in
            handleFileSelection(result)
        }
        .sheet(isPresented: $showingProcessingView) {
            ProcessingView(
                audioProcessor: audioProcessor,
                selectedAudioURL: selectedAudioURL!,
                selectedInstrument: selectedInstrument,
                tablatureStore: tablatureStore
            )
        }
        .sheet(isPresented: $showingSavedTablatures) {
            SavedTablaturesView(tablatureStore: tablatureStore)
        }
        .sheet(isPresented: $showingRecentFiles) {
            RecentFilesView(tablatureStore: tablatureStore, recentTablatures: recentTablatures)
        }
    }
    
    private func startEntranceAnimation() {
        withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
            cardOpacity = 1.0
            cardOffset = 0
        }
    }
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            if let url = urls.first {
                print("📁 Selected file: \(url.path)")
                print("📁 File exists: \(FileManager.default.fileExists(atPath: url.path))")
                
                // Start accessing the security-scoped resource
                let didStartAccessing = url.startAccessingSecurityScopedResource()
                print("🔐 Security access started: \(didStartAccessing)")
                
                selectedAudioURL = url
                showingProcessingView = true
            }
        case .failure(let error):
            print("File selection error: \(error)")
        }
    }
}

struct RecentFilesView: View {
    @ObservedObject var tablatureStore: TablatureStore
    let recentTablatures: [Tablature]
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTablature: Tablature?
    @State private var showingTablatureEditor = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 10) {
                        Text("Recent Files")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Your recently converted tablatures")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    if recentTablatures.isEmpty {
                        VStack(spacing: 20) {
                            Image(systemName: "clock")
                                .font(.system(size: 60))
                                .foregroundColor(.gray.opacity(0.5))
                            
                            VStack(spacing: 8) {
                                Text("No Recent Files")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                
                                Text("Convert your first audio file to see it here")
                                    .font(.body)
                                    .foregroundColor(.gray)
                                    .multilineTextAlignment(.center)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(recentTablatures, id: \.id) { tablature in
                                    TablatureRowView(tablature: tablature) {
                                        selectedTablature = tablature
                                        showingTablatureEditor = true
                                    }
                                }
                            }
                            .padding(.horizontal)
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
            }
        }
        .sheet(isPresented: $showingTablatureEditor) {
            if let tablature = selectedTablature {
                TablatureEditorView(tablature: tablature, tablatureStore: tablatureStore)
            }
        }
    }
}

struct QuickActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let delay: Double
    let action: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .opacity(isVisible ? 1.0 : 0.0)
        .offset(x: isVisible ? 0 : -30)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(delay)) {
                isVisible = true
            }
        }
    }
}

#Preview {
    MainScreenView()
} 