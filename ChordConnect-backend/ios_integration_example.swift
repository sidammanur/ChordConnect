import Foundation
import AVFoundation

// MARK: - Response Models
struct TablatureResponse: Codable {
    let success: Bool
    let message: String
    let tablature: TablatureData
    let metadata: Metadata
}

struct TablatureData: Codable {
    let format: String
    let rawTablature: String?
    let tracks: [Track]?
    
    enum CodingKeys: String, CodingKey {
        case format
        case rawTablature = "raw_tablature"
        case tracks
    }
}

struct Track: Codable {
    let name: String
    let notes: [Note]
}

struct Note: Codable {
    let pitch: Int
    let velocity: Int
    let time: Double
}

struct Metadata: Codable {
    let audio: AudioMetadata
    let processing: ProcessingMetadata
    let tablature: TablatureMetadata
}

struct AudioMetadata: Codable {
    let duration: Double
    let sampleRate: Int
    let format: String
    let fileSize: Int
    
    enum CodingKeys: String, CodingKey {
        case duration
        case sampleRate = "sample_rate"
        case format
        case fileSize = "file_size"
    }
}

struct ProcessingMetadata: Codable {
    let pipeline: String
    let basicPitchVersion: String
    let tuttutVersion: String
    
    enum CodingKeys: String, CodingKey {
        case pipeline
        case basicPitchVersion = "basic_pitch_version"
        case tuttutVersion = "tuttut_version"
    }
}

struct TablatureMetadata: Codable {
    let format: String
    let instrument: String
    let tuning: [String]
}

// MARK: - API Client
class ChordConnectAPI {
    private let baseURL = "http://localhost:8000" // Change for production
    
    func convertAudioToTablature(audioFileURL: URL) async throws -> TablatureResponse {
        let url = URL(string: "\(baseURL)/convert-audio-to-tablature")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add file data
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"audio_file\"; filename=\"\(audioFileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/mpeg\r\n\r\n".data(using: .utf8)!)
        body.append(try Data(contentsOf: audioFileURL))
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw APIError.serverError(httpResponse.statusCode)
        }
        
        return try JSONDecoder().decode(TablatureResponse.self, from: data)
    }
    
    func checkHealth() async throws -> Bool {
        let url = URL(string: "\(baseURL)/")!
        let (_, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            return false
        }
        
        return httpResponse.statusCode == 200
    }
}

// MARK: - Error Types
enum APIError: Error {
    case invalidResponse
    case serverError(Int)
    case decodingError
    case networkError
}

// MARK: - Usage Example
class AudioToTablatureConverter {
    private let api = ChordConnectAPI()
    
    func convertAudioFile(_ audioFileURL: URL) async throws -> TablatureResponse {
        // First check if the server is healthy
        let isHealthy = try await api.checkHealth()
        guard isHealthy else {
            throw APIError.serverError(503)
        }
        
        // Convert audio to tablature
        return try await api.convertAudioToTablature(audioFileURL: audioFileURL)
    }
    
    func displayTablature(_ response: TablatureResponse) {
        print("🎵 Tablature Generated Successfully!")
        print("📊 Duration: \(response.metadata.audio.duration)s")
        print("🎸 Instrument: \(response.metadata.tablature.instrument)")
        print("🎼 Tuning: \(response.metadata.tablature.tuning.joined(separator: ", "))")
        
        if let rawTablature = response.tablature.rawTablature {
            print("\n📜 Tablature:")
            print(rawTablature)
        }
        
        if let tracks = response.tablature.tracks {
            print("\n🎹 MIDI Tracks:")
            for (index, track) in tracks.enumerated() {
                print("Track \(index + 1): \(track.name) (\(track.notes.count) notes)")
            }
        }
    }
}

// MARK: - Example Usage
/*
// In your iOS app:
let converter = AudioToTablatureConverter()

// Assuming you have an audio file URL
let audioFileURL = // ... your audio file URL

do {
    let result = try await converter.convertAudioFile(audioFileURL)
    converter.displayTablature(result)
    
    // Use the tablature data in your app
    // result.tablature contains the tablature data
    // result.metadata contains additional information
    
} catch {
    print("Error converting audio: \(error)")
}
*/ 