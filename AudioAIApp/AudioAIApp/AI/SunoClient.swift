//
//  SunoClient.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import Foundation

struct SunoClip: Codable, Identifiable {
    let id: String
    let requestId: String?
    let status: String
    let title: String
    let audioURL: String?
    let imageURL: String?
    let createdAt: String
    let metadata: SunoMetadata?
    
    enum CodingKeys: String, CodingKey {
        case id
        case requestId = "request_id"
        case status
        case title
        case audioURL = "audio_url"
        case imageURL = "image_url"
        case createdAt = "created_at"
        case metadata
    }
}

struct SunoMetadata: Codable {
    let duration: Double?
    let tags: String?
    let prompt: String?
    let gptDescriptionPrompt: String?
    let type: String?
    
    enum CodingKeys: String, CodingKey {
        case duration
        case tags
        case prompt
        case gptDescriptionPrompt = "gpt_description_prompt"
        case type
    }
}

struct SunoGenerationRequest: Codable {
    let topic: String?
    let tags: String?
    let prompt: String?
    let makeInstrumental: Bool
    
    enum CodingKeys: String, CodingKey {
        case topic
        case tags
        case prompt
        case makeInstrumental = "make_instrumental"
    }
}

final class SunoClient: ObservableObject {
    
    @Published var isGenerating: Bool = false
    @Published var generatedClip: SunoClip?
    @Published var error: String?
    
    private let apiKey: String
    private let baseURL = "https://studio-api.prod.suno.com/api/v2/external/hackathons"
    
    init(apiKey: String = "YOUR_SUNO_API_KEY") {
        self.apiKey = apiKey
    }
    
    func generateTrack(analysis: AIAnalysisResponse) async -> SunoClip? {
        await MainActor.run {
            self.isGenerating = true
            self.error = nil
        }
        
        guard let clipId = await submitGeneration(analysis: analysis) else {
            await MainActor.run { self.isGenerating = false }
            return nil
        }
        
        print("Suno Generation submitted. Clip ID: \(clipId)")
        
        let clip = await pollForCompletion(clipId: clipId)
        
        await MainActor.run {
            self.isGenerating = false
            if let clip = clip {
                self.generatedClip = clip
            }
        }
        
        return clip
    }
    
    
    private func submitGeneration(analysis: AIAnalysisResponse) async -> String? {
        guard let url = URL(string: "\(baseURL)/generate") else {
            await MainActor.run { self.error = "Invalid API URL" }
            return nil
        }
        
        let sunoData = analysis.prompt_1
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let generationRequest = SunoGenerationRequest(
            topic: sunoData.suno_prompt,
            tags: sunoData.tags.joined(separator: ", "),
            prompt: nil, // Simple mode uses topic
            makeInstrumental: true
        )
        
        do {
            request.httpBody = try JSONEncoder().encode(generationRequest)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                await MainActor.run { self.error = "No response from Suno" }
                return nil
            }
            
            if httpResponse.statusCode != 200 && httpResponse.statusCode != 201 {
                let errorText = String(data: data, encoding: .utf8) ?? "Unknown error"
                await MainActor.run { self.error = "Suno Error (\(httpResponse.statusCode)): \(errorText)" }
                return nil
            }
            
            let clip = try JSONDecoder().decode(SunoClip.self, from: data)
            return clip.id
            
        } catch {
            await MainActor.run { self.error = "Network error: \(error.localizedDescription)" }
            return nil
        }
    }
    
    private func pollForCompletion(clipId: String) async -> SunoClip? {
        guard let url = URL(string: "\(baseURL)/clips?ids=\(clipId)") else {
            return nil
        }
        
        var request = URLRequest(url: url)
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        for attempt in 1...60 {
            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                
                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    continue
                }
                
                // Response from /clips?ids= is an array
                if let clips = try? JSONDecoder().decode([SunoClip].self, from: data),
                   let clip = clips.first {
                    
                    print("Polling Attempt \(attempt): \(clip.status)")
                    
                    switch clip.status {
                    case "complete", "streaming":
                        if clip.audioURL != nil {
                            return clip
                        }
                    case "error":
                        await MainActor.run { self.error = "Suno generation failed." }
                        return nil
                    default:
                        break
                    }
                }
                
                try await Task.sleep(nanoseconds: 5_000_000_000)
                
            } catch {
                print("✗ Poll error: \(error)")
            }
        }
        
        await MainActor.run { self.error = "Timed out waiting for Suno." }
        return nil
    }
}
