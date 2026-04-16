//
//  ControlsView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var audio: AudioEngineManager
    @Binding var showFilePicker: Bool
    @Binding var showSettings: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            // Genre select
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Text("Genres:")
                        .font(.caption.bold())
                        .foregroundColor(.secondary)
                        .padding(.trailing, 4)
                    
                    ForEach(Genre.allCases) { genre in
                        let isSelected = audio.mixContext.selectedGenres.contains(genre)
                        
                        Button(action: {
                            toggleGenre(genre)
                        }) {
                            Text(genre.rawValue)
                                .font(.system(size: 10, weight: .medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(isSelected ? Color.pink : Color.secondary.opacity(0.1))
                                .foregroundColor(isSelected ? .white : .primary)
                                .cornerRadius(15)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(isSelected ? Color.clear : Color.secondary.opacity(0.2), lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            Divider().padding(.horizontal)
            
            HStack {
                // Audio source controls
                HStack(spacing: 12) {
                    Button(action: { audio.useMicrophone() }) {
                        Label("Mic", systemImage: "mic.fill").controlStyle(color: .blue)
                    }
                    
                    Button(action: { showFilePicker = true }) {
                        Label("File", systemImage: "folder.fill").controlStyle(color: .green)
                    }
                    
                    Button(action: { audio.togglePlayback() }) {
                        Label(audio.isPlaying ? "Pause" : "Play",
                              systemImage: audio.isPlaying ? "pause.fill" : "play.fill")
                            .controlStyle(color: .orange)
                    }
                }
                
                Button(action: { audio.isAIEnabled.toggle() }) {
                    HStack {
                        Image(systemName: "sparkles")
                        Text(audio.isAIEnabled ? "Insights On" : "Insights Off")
                    }
                    .font(.caption.bold())
                    .padding(8)
                    .background(audio.isAIEnabled ? Color.pink : Color.gray.opacity(0.5))
                    .foregroundColor(.white)
                    .cornerRadius(6)
                }
                
                Spacer()
                
                Button(action: { showSettings.toggle() }) {
                    Label("Setup", systemImage: "gearshape.fill")
                        .controlStyle(color: .purple)
                }
            }
            .padding(.horizontal)
        }
    }
    
    // Toggle Genre
    private func toggleGenre(_ genre: Genre) {
        if audio.mixContext.selectedGenres.contains(genre) {
            // Don't allow removing the last genre (must have at least one)
            if audio.mixContext.selectedGenres.count > 1 {
                audio.mixContext.selectedGenres.remove(genre)
            }
        } else {
            audio.mixContext.selectedGenres.insert(genre)
        }
    }
}

extension View {
    func controlStyle(color: Color) -> some View {
        self.font(.caption)
            .padding(8)
            .background(color)
            .foregroundColor(.white)
            .cornerRadius(6)
    }
}
