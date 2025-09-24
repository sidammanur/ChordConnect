import SwiftUI

struct SavedTablaturesView: View {
    @ObservedObject var tablatureStore: TablatureStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var searchText = ""
    @State private var selectedInstrument: Instrument?
    @State private var showingTablatureEditor = false
    @State private var selectedTablature: Tablature?
    @State private var cardOpacity: Double = 0.0
    @State private var cardOffset: CGFloat = 50
    
    var filteredTablatures: [Tablature] {
        var filtered = tablatureStore.savedTablatures
        
        if !searchText.isEmpty {
            filtered = filtered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        
        if let instrument = selectedInstrument {
            filtered = filtered.filter { $0.instrument == instrument.rawValue }
        }
        
        return filtered.sorted { $0.lastModified > $1.lastModified }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search and Filter Bar
                    VStack(spacing: 10) {
                        SearchBar(text: $searchText)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                FilterChip(
                                    title: "All",
                                    isSelected: selectedInstrument == nil
                                ) {
                                    selectedInstrument = nil
                                }
                                
                                ForEach(Instrument.allCases, id: \.self) { instrument in
                                    FilterChip(
                                        title: instrument.rawValue,
                                        isSelected: selectedInstrument == instrument
                                    ) {
                                        selectedInstrument = instrument
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical)
                    .background(Color.white.opacity(0.02))
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
                    
                    // Tablatures List
                    if filteredTablatures.isEmpty {
                        EmptyStateView()
                            .opacity(cardOpacity)
                            .offset(y: cardOffset)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredTablatures, id: \.id) { tablature in
                                    TablatureRowView(tablature: tablature) {
                                        selectedTablature = tablature
                                        showingTablatureEditor = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .opacity(cardOpacity)
                        .offset(y: cardOffset)
                    }
                }
            }
            .navigationTitle("Saved Tablatures")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
            .onAppear {
                startEntranceAnimation()
            }
        }
        .sheet(isPresented: $showingTablatureEditor) {
            if let tablature = selectedTablature {
                TablatureEditorView(tablature: tablature, tablatureStore: tablatureStore)
            }
        }
    }
    
    private func startEntranceAnimation() {
        withAnimation(.easeOut(duration: 1.0).delay(0.2)) {
            cardOpacity = 1.0
            cardOffset = 0
        }
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search tablatures...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(.white)
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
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
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .black : .white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 15)
                        .fill(isSelected ? .white : Color.white.opacity(0.05))
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(isSelected ? .clear : Color.white.opacity(0.1), lineWidth: 1)
                        )
                )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

struct TablatureRowView: View {
    let tablature: Tablature
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                // Icon
                VStack {
                    Image(systemName: iconName)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                .frame(width: 40)
                
                // Content
                VStack(alignment: .leading, spacing: 4) {
                    Text(tablature.name)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(1)
                    
                    HStack(spacing: 15) {
                        Label(tablature.instrument, systemImage: "guitars")
                            .foregroundColor(.gray)
                        Label("\(tablature.notes.count) notes", systemImage: "music.note")
                            .foregroundColor(.gray)
                        Label(tablature.timeSignature, systemImage: "clock")
                            .foregroundColor(.gray)
                    }
                    .font(.caption)
                }
                
                Spacer()
                
                // Date
                VStack(alignment: .trailing, spacing: 2) {
                    Text(dateFormatter.string(from: tablature.lastModified))
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Text(timeFormatter.string(from: tablature.lastModified))
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(0.02))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var iconName: String {
        switch tablature.instrument {
        case "Guitar": return "guitars"
        case "Bass": return "music.note.list"
        case "Ukulele": return "music.note"
        case "Banjo": return "music.mic"
        default: return "music.note"
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "music.note.list")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            VStack(spacing: 8) {
                Text("No Tablatures Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Text("Create your first tablature by converting an audio file")
                    .font(.body)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    SavedTablaturesView(tablatureStore: TablatureStore())
} 