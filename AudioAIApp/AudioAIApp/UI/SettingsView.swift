//
//  SettingsView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

struct SettingsView: View {
    @Binding var context: MixContext
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Mix Context")
                .font(.headline)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    
                    contextSection(title: "Setup Type") {
                        Picker("Setup", selection: $context.setupType) {
                            ForEach(SetupType.allCases) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    
                    contextSection(title: "Venue Size") {
                        Picker("Venue", selection: $context.venueSize) {
                            ForEach(VenueSize.allCases) { venue in
                                Text(venue.rawValue).tag(venue)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    contextSection(title: "Analysis Sensitivity") {
                        Picker("Sensitivity", selection: $context.sensitivity) {
                            ForEach(AnalysisSensitivity.allCases) { sensitivity in
                                Text(sensitivity.rawValue).tag(sensitivity)
                            }
                        }
                        .pickerStyle(.menu)
                        
                        Text(context.sensitivity.description)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                            .italic()
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
        .padding(.horizontal)
    }
    
    
    
    private func contextSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            content()
        }
    }
}

