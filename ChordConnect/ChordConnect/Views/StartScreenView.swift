import SwiftUI

struct StartScreenView: View {
    @State private var isAnimating = false
    @State private var showMainScreen = false
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0.0
    @State private var textOpacity: Double = 0.0
    @State private var buttonScale: CGFloat = 0.9
    
    var body: some View {
        ZStack {
            // Dark background
            Color.black
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                // App Logo with fluid animations
                VStack(spacing: 20) {
                    Image(systemName: "music.note.list")
                        .font(.system(size: 80, weight: .light))
                        .foregroundColor(.white)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                    
                    Text("ChordConnect")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(textOpacity)
                        .animation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: isAnimating)
                }
                
                // Subtitle
                Text("Transform Audio into Tablature")
                    .font(.title2)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .opacity(textOpacity)
                
                Spacer()
                
                // Get Started Button with fluid animation
                Button(action: {
                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                        showMainScreen = true
                    }
                }) {
                    HStack {
                        Text("Get Started")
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
                            .shadow(color: .white.opacity(0.3), radius: 15, x: 0, y: 8)
                    )
                }
                .scaleEffect(buttonScale)
                .opacity(textOpacity)
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: isAnimating)
                
                Spacer()
                
                // Features with staggered animation
                VStack(spacing: 15) {
                    FeatureRow(icon: "waveform", text: "Audio to MIDI Conversion", delay: 0.0)
                    FeatureRow(icon: "music.note", text: "MIDI to Tablature", delay: 0.2)
                    FeatureRow(icon: "pencil", text: "Edit & Customize", delay: 0.4)
                    FeatureRow(icon: "folder", text: "Save & Share", delay: 0.6)
                }
                .padding(.horizontal, 40)
                
                Spacer()
            }
        }
        .onAppear {
            startAnimations()
        }
        .fullScreenCover(isPresented: $showMainScreen) {
            MainScreenView()
        }
    }
    
    private func startAnimations() {
        // Staggered entrance animations
        withAnimation(.easeOut(duration: 1.0)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        withAnimation(.easeOut(duration: 1.0).delay(0.3)) {
            textOpacity = 1.0
        }
        
        withAnimation(.easeOut(duration: 1.0).delay(0.6)) {
            buttonScale = 1.0
        }
        
        // Start continuous animations after entrance
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isAnimating = true
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    let delay: Double
    
    @State private var isVisible = false
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 30)
                .scaleEffect(isVisible ? 1.0 : 0.5)
                .opacity(isVisible ? 1.0 : 0.0)
            
            Text(text)
                .font(.body)
                .foregroundColor(.gray)
                .opacity(isVisible ? 1.0 : 0.0)
                .offset(x: isVisible ? 0 : -20)
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(delay)) {
                isVisible = true
            }
        }
    }
}

#Preview {
    StartScreenView()
} 