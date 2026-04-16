//
//  SunoGeneratorView.swift
//  AudioAIApp
//
//  Updated to use Claude-generated prompt
//

import SwiftUI

import SwiftUI

struct SunoGeneratorView: View {
    @EnvironmentObject var audio: AudioEngineManager
    @StateObject private var sunoClient = SunoClient(apiKey: "API KEY HERE")
    
    @State private var showPrompt = false
    
    private var activePrompt: String? {
        audio.currentAnalysis?.prompt_1.suno_prompt
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Intermission Music")
                .font(.headline)
                .padding(.horizontal)
            
            Button(action: {
                generateFromClaudePrompt()
            }) {
                Label("Generate from AI Prompt", systemImage: "music.note")
                    .font(.caption)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(audio.currentAnalysis == nil ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .disabled(audio.currentAnalysis == nil || sunoClient.isGenerating)
            .padding(.horizontal)
            
            if let prompt = activePrompt {
                VStack(alignment: .leading) {
                    Button(action: {
                        withAnimation { showPrompt.toggle() }
                    }) {
                        HStack {
                            Image(systemName: showPrompt ? "chevron.down" : "chevron.right")
                            Text("View Generated Prompt")
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
                    .padding(.horizontal)
                    
                    if showPrompt {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Claude's Musical Direction:")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            Text(prompt)
                                .font(.caption)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.secondary.opacity(0.1))
                                .cornerRadius(6)
                        }
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
            }
            
            if sunoClient.isGenerating {
                HStack {
                    ProgressView()
                    Text("Generating your track...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
            }
            
            if let error = sunoClient.error {
                Text("Error: \(error)")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            }
            
            if let clip = sunoClient.generatedClip {
                ResultCard(clip: clip)
            }
        }
        .padding(.vertical)
    }
    
    private func generateFromClaudePrompt() {
        guard let analysis = audio.currentAnalysis else { return }
        Task {
            await sunoClient.generateTrack(analysis: analysis)
        }
    }
}

struct ResultCard: View {
    let clip: SunoClip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(clip.title.isEmpty ? "AI Generated Track" : clip.title)
                .font(.subheadline)
                .fontWeight(.semibold)
            
            if let audioURL = clip.audioURL, let url = URL(string: audioURL) {
                Link(destination: url) {
                    Label("Listen to Track", systemImage: "play.circle.fill")
                        .font(.caption)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(6)
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(8)
        .padding(.horizontal)
    }
}
