import SwiftUI

struct InstrumentPickerView: View {
    @Binding var selectedInstrument: Instrument
    @Environment(\.dismiss) private var dismiss
    let onContinue: () -> Void
    
    @State private var cardOpacity: Double = 0.0
    @State private var cardOffset: CGFloat = 50
    
    var body: some View {
        NavigationView {
            ZStack {
                // Dark background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Header
                    VStack(spacing: 10) {
                        Text("Select Instrument")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Choose the instrument for your tablature")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
                    
                    // Instrument Grid
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 20) {
                        ForEach(Array(Instrument.allCases.enumerated()), id: \.element) { index, instrument in
                            InstrumentCard(
                                instrument: instrument,
                                isSelected: selectedInstrument == instrument,
                                delay: Double(index) * 0.1
                            ) {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                                    selectedInstrument = instrument
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
                    
                    Spacer()
                    
                    // Continue Button
                    Button(action: {
                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                            dismiss()
                            onContinue()
                        }
                    }) {
                        HStack {
                            Text("Continue")
                                .font(.title2)
                                .fontWeight(.semibold)
                            Image(systemName: "arrow.right")
                                .font(.title2)
                        }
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
                    .opacity(cardOpacity)
                    .offset(y: cardOffset)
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
            .onAppear {
                startEntranceAnimation()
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

struct InstrumentCard: View {
    let instrument: Instrument
    let isSelected: Bool
    let delay: Double
    let action: () -> Void
    
    @State private var isVisible = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 15) {
                // Instrument Icon
                Image(systemName: iconName)
                    .font(.system(size: 40))
                    .foregroundColor(isSelected ? .black : .white)
                
                // Instrument Name
                Text(instrument.rawValue)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(isSelected ? .black : .white)
                
                // String Count
                Text("\(instrument.strings) strings")
                    .font(.caption)
                    .foregroundColor(isSelected ? .black.opacity(0.8) : .gray)
                
                // Tuning Preview
                Text(tuningPreview)
                    .font(.caption2)
                    .foregroundColor(isSelected ? .black.opacity(0.7) : .gray)
                    .multilineTextAlignment(.center)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(isSelected ? .white : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(isSelected ? .clear : Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: isSelected ? .white.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .opacity(isVisible ? 1.0 : 0.0)
        .offset(y: isVisible ? 0 : 30)
        .animation(.easeInOut(duration: 0.3), value: isSelected)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(delay)) {
                isVisible = true
            }
        }
    }
    
    private var iconName: String {
        switch instrument {
        case .guitar: return "guitars"
        case .bass: return "music.note.list"
        case .ukulele: return "music.note"
        case .banjo: return "music.mic"
        }
    }
    
    private var tuningPreview: String {
        let tuning = instrument.defaultTuning
        return tuning.joined(separator: " ")
    }
}

#Preview {
    InstrumentPickerView(selectedInstrument: .constant(.guitar)) {}
} 