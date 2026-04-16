//
//  ClaudeService.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 15/2/2026.
//


import Foundation

final class ClaudeService {
    
    static let shared = ClaudeService()
    private init() {}
    
    private let apiKey = "Claude API Key"
    
    private let endpointURLString = "https://api.anthropic.com/v1/messages"
    
    struct ClaudeRequest: Codable {
        let model: String
        let max_tokens: Int
        let messages: [Message]
    }
    
    struct Message: Codable {
        let role: String
        let content: String
    }
    
    struct ClaudeResponse: Codable {
        struct ContentBlock: Codable {
            let type: String
            let text: String?
        }
        let content: [ContentBlock]
    }
    
    func send(prompt: String) async throws -> String {
        
        guard let url = URL(string: endpointURLString) else {
            throw NSError(domain: "ClaudeService", code: 0, userInfo: [NSLocalizedDescriptionKey: "Malformed URL"])
        }
        
        // Build request body
        let body = ClaudeRequest(
            model: "claude-opus-4-6",
            max_tokens: 1200,
            messages: [
                Message(role: "user", content: prompt)
            ]
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NSError(domain: "ClaudeService", code: 1, userInfo: [NSLocalizedDescriptionKey: "Network error"])
        }
        
        if !(200...299).contains(httpResponse.statusCode) {
            let errorJson = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            let errorMessage = (errorJson?["error"] as? [String: Any])?["message"] as? String ?? "Unknown API Error"
            throw NSError(domain: "ClaudeAPI", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: errorMessage])
        }
        
        let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        let textResult = decoded.content.compactMap { $0.text }.joined(separator: "\n")
        
        return textResult
    }
}
