//
//  ContentView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var audio: AudioEngineManager
    
    @State private var showFilePicker = false
    @State private var showSettings = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header controls
                ControlsView(
                    showFilePicker: $showFilePicker,
                    showSettings: $showSettings
                )
                .environmentObject(audio)
                
                // Context info display
                if !showSettings {
                    ContextInfoView(context: audio.mixContext)
                }
                
                // Settings panel
                if showSettings {
                    SettingsView(context: $audio.mixContext)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Spectrum analyzer
                SpectrumView()
                    .environmentObject(audio)
                
                // Issue display
                if !audio.detectedIssues.isEmpty {
                    IssuesListView(
                        issues: audio.detectedIssues,
                        analysis: audio.currentAnalysis
                    )                }
                
                SunoGeneratorView()
                

            }
            .padding()
            .animation(.easeInOut, value: showSettings)
            .fileImporter(
                isPresented: $showFilePicker,
                allowedContentTypes: [.mp3, .audio],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
    }
    
    // MARK: Helper Methods
    
    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            if let url = urls.first {
                _ = url.startAccessingSecurityScopedResource()
                audio.useFile(url: url)
            }
        case .failure(let error):
            print("File picker error: \(error)")
        }
    }
}
