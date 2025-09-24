import Foundation
import Combine

// MARK: - API Error Types
enum APIError: Error, LocalizedError {
    case networkError(Error)
    case serverError(Int, String?)
    case invalidResponse
    case fileUploadFailed
    case conversionFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message ?? "Unknown error")"
        case .invalidResponse:
            return "Invalid response from server"
        case .fileUploadFailed:
            return "Failed to upload file"
        case .conversionFailed(let message):
            return "Conversion failed: \(message)"
        }
    }
}

// MARK: - API Response Models
struct TablatureResponse: Codable {
    let success: Bool
    let instrument: String
    let customTuning: String?
    let tablature: TablatureData
    let processingId: String
    
    enum CodingKeys: String, CodingKey {
        case success, instrument, customTuning, tablature
        case processingId = "processing_id"
    }
}

struct TablatureData: Codable {
    let name: String
    let instrument: String
    let tempo: Double
    let timeSignature: String
    let notes: [TablatureNote]
    let totalNotes: Int
    let rawTablature: String
    
    enum CodingKeys: String, CodingKey {
        case name, instrument, tempo, notes, rawTablature
        case timeSignature = "time_signature"
        case totalNotes = "total_notes"
    }
}

struct TablatureNote: Codable, Identifiable {
    let id = UUID()
    let string: Int
    let fret: Int
    let startTime: Double
    let duration: Double
    let velocity: Int
    let note: String
    let octave: Int
    
    enum CodingKeys: String, CodingKey {
        case string, fret, velocity, note, octave
        case startTime = "start_time"
        case duration
    }
}

struct InstrumentInfo: Codable {
    let id: String
    let name: String
    let strings: Int
}

struct InstrumentsResponse: Codable {
    let instruments: [InstrumentInfo]
}

// MARK: - API Service
@MainActor
class APIService: ObservableObject {
    // MARK: - Published Properties
    @Published var isProcessing = false
    @Published var progress: Double = 0.0
    @Published var currentStep = ""
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private let baseURL = "http://localhost:8000" // Change to your deployed backend URL
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    init() {
        setupProgressSimulation()
    }
    
    // MARK: - Public Methods
    
    /// Convert audio file to tablature
    func convertAudioToTablature(audioURL: URL, instrument: Instrument, customTuning: [String] = []) async throws -> Tablature {
        await MainActor.run {
            isProcessing = true
            progress = 0.0
            currentStep = "Preparing audio file..."
            errorMessage = nil
        }
        
        do {
            // Step 1: Upload and convert
            await updateProgress(0.1, "Uploading audio file...")
            
            let response = try await uploadAudioFile(audioURL, instrument: instrument, customTuning: customTuning)
            
            await updateProgress(0.8, "Processing tablature...")
            
            // Step 2: Convert response to Tablature model
            let tablature = convertResponseToTablature(response, instrument: instrument, customTuning: customTuning)
            
            await updateProgress(1.0, "Conversion complete!")
            
            await MainActor.run {
                isProcessing = false
            }
            
            return tablature
            
        } catch {
            await MainActor.run {
                isProcessing = false
                errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    /// Convert MIDI file to tablature
    func convertMIDIToTablature(midiURL: URL, instrument: Instrument, customTuning: [String] = []) async throws -> Tablature {
        await MainActor.run {
            isProcessing = true
            progress = 0.0
            currentStep = "Preparing MIDI file..."
            errorMessage = nil
        }
        
        do {
            await updateProgress(0.1, "Uploading MIDI file...")
            
            let response = try await uploadMIDIFile(midiURL, instrument: instrument, customTuning: customTuning)
            
            await updateProgress(0.8, "Processing tablature...")
            
            let tablature = convertResponseToTablature(response, instrument: instrument, customTuning: customTuning)
            
            await updateProgress(1.0, "Conversion complete!")
            
            await MainActor.run {
                isProcessing = false
            }
            
            return tablature
            
        } catch {
            await MainActor.run {
                isProcessing = false
                errorMessage = error.localizedDescription
            }
            throw error
        }
    }
    
    /// Get supported instruments
    func getSupportedInstruments() async throws -> [InstrumentInfo] {
        let url = URL(string: "\(baseURL)/instruments")!
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError(httpResponse.statusCode, nil)
        }
        
        let instrumentsResponse = try JSONDecoder().decode(InstrumentsResponse.self, from: data)
        return instrumentsResponse.instruments
    }
    
    /// Health check
    func healthCheck() async throws -> Bool {
        let url = URL(string: "\(baseURL)/health")!
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            return false
        }
        
        // Parse health response if needed
        return true
    }
    
    // MARK: - Private Methods
    
    private func uploadAudioFile(_ audioURL: URL, instrument: Instrument, customTuning: [String]) async throws -> TablatureResponse {
        let url = URL(string: "\(baseURL)/convert-audio")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add file data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(audioURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/mpeg\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: audioURL))
        body.append("\r\n".data(using: .utf8)!)
        
        // Add instrument parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"instrument\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(instrument.rawValue)\r\n".data(using: .utf8)!)
        
        // Add custom tuning if provided
        if !customTuning.isEmpty {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"custom_tuning\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(customTuning.joined(separator: ","))\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8)
            throw APIError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        return try JSONDecoder().decode(TablatureResponse.self, from: data)
    }
    
    private func uploadMIDIFile(_ midiURL: URL, instrument: Instrument, customTuning: [String]) async throws -> TablatureResponse {
        let url = URL(string: "\(baseURL)/convert-midi")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add file data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(midiURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/midi\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: midiURL))
        body.append("\r\n".data(using: .utf8)!)
        
        // Add instrument parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"instrument\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(instrument.rawValue)\r\n".data(using: .utf8)!)
        
        // Add custom tuning if provided
        if !customTuning.isEmpty {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"custom_tuning\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(customTuning.joined(separator: ","))\r\n".data(using: .utf8)!)
        }
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            let errorMessage = String(data: data, encoding: .utf8)
            throw APIError.serverError(httpResponse.statusCode, errorMessage)
        }
        
        return try JSONDecoder().decode(TablatureResponse.self, from: data)
    }
    
    private func convertResponseToTablature(_ response: TablatureResponse, instrument: Instrument, customTuning: [String]) -> Tablature {
        let notes = response.tablature.notes.map { apiNote in
            TablatureNote(
                string: apiNote.string,
                fret: apiNote.fret,
                startTime: apiNote.startTime,
                duration: apiNote.duration,
                velocity: apiNote.velocity,
                note: apiNote.note,
                octave: apiNote.octave
            )
        }
        
        return Tablature(
            name: response.tablature.name,
            instrument: instrument,
            tempo: response.tablature.tempo,
            timeSignature: response.tablature.timeSignature,
            notes: notes,
            customTuning: customTuning.isEmpty ? nil : customTuning,
            rawTablature: response.tablature.rawTablature
        )
    }
    
    private func updateProgress(_ progress: Double, _ step: String) async {
        await MainActor.run {
            self.progress = progress
            self.currentStep = step
        }
    }
    
    private func setupProgressSimulation() {
        // Simulate progress updates during processing
        Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, self.isProcessing else { return }
                
                // Simulate progress if we're in the middle of processing
                if self.progress > 0.0 && self.progress < 0.8 {
                    self.progress += 0.01
                }
            }
            .store(in: &cancellables)
    }
} 