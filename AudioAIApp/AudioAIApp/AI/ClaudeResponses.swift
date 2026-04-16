//
//  ClaudeResponses.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 15/2/2026.
//

import Foundation

struct AIAnalysisResponse: Codable {
    let prompt_1: SunoPrompt
    let prompt_2: MixRecommendations
}

struct SunoPrompt: Codable {
    let suno_prompt: String
    let tags: [String]
    let title: String
}

struct MixRecommendations: Codable {
    let diagnosis: String
    let eq_suggestions: [EQSuggestion]
    let explanation: String
}

struct EQSuggestion: Codable {
    let frequency_hz: Double
    let adjustment_db: Double
    let q: Double
    let target: String
}
