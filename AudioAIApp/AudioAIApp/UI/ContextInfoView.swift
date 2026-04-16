//
//  ContextInfoView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

struct ContextInfoView: View {
    let context: MixContext
    
    // MARK: Computed Properties for Genres
    private var genreDisplay: String {
        if context.selectedGenres.isEmpty {
            return "No Genre"
        }
        return context.selectedGenres
            .map { $0.rawValue }
            .sorted()
            .joined(separator: "/")
    }
    
    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "info.circle")
                    .font(.system(size: 10))
                
                Text("\(context.setupType.rawValue) • \(genreDisplay) • \(context.venueSize.capacity)")
                    .font(.caption)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .foregroundColor(.secondary)
            
            Spacer()
            
            HStack(spacing: 4) {
                Image(systemName: sensitivityIcon)
                    .font(.caption2)
                Text(sensitivityLabel)
                    .font(.caption2)
                    .fontWeight(.bold)
            }
            .foregroundColor(sensitivityColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(sensitivityColor.opacity(0.1))
            .cornerRadius(4)
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
    }
    
    // MARK: Sensitivity Helpers
    
    private var sensitivityIcon: String {
        switch context.sensitivity {
        case .relaxed: return "gauge.with.needle.low"
        case .moderate: return "gauge.with.needle.medium"
        case .strict: return "gauge.with.needle.high"
        case .veryStrict: return "exclamationmark.shield.fill"
        }
    }
    
    private var sensitivityLabel: String {
        switch context.sensitivity {
        case .relaxed: return "Relaxed"
        case .moderate: return "Moderate"
        case .strict: return "Strict"
        case .veryStrict: return "Very Strict"
        }
    }
    
    private var sensitivityColor: Color {
        switch context.sensitivity {
        case .relaxed: return .green
        case .moderate: return .blue
        case .strict: return .orange
        case .veryStrict: return .red
        }
    }
}
