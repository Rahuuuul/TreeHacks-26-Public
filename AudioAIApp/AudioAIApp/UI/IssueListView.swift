//
//  IssuesListView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

import SwiftUI

struct IssuesListView: View {
    let issues: [MixIssue]
    let analysis: AIAnalysisResponse?
    
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            // LOCALLY DETECTED ISSUES
            VStack(alignment: .leading, spacing: 12) {
                Text("Raw Analysis")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                
                ScrollView {
                    VStack(spacing: 8) {
                        if issues.isEmpty {
                            Text("No issues detected")
                                .font(.caption)
                                .padding()
                        } else {
                            ForEach(issues) { issue in
                                IssueCard(issue: issue)
                            }
                        }
                    }
                }
            }
            
            Divider()
            
            // AI INSIGHTS & EQ
            VStack(alignment: .leading, spacing: 12) {
                Text("Mix Insights")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.accentColor)
                    .textCase(.uppercase)
                
                if let recommendations = analysis?.prompt_2 {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            // Diagnosis & Reasoning
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Diagnosis")
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                Text(recommendations.diagnosis)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(10)
                            .background(Color.accentColor.opacity(0.1))
                            .cornerRadius(8)
                            
                            // Specific EQ Bands
                            ForEach(recommendations.eq_suggestions.indices, id: \.self) { index in
                                let eq = recommendations.eq_suggestions[index]
                                EQSuggestionCard(eq: eq)
                            }
                            
                            // Technical Explanation
                            Text("Reasoning")
                                .font(.caption)
                                .fontWeight(.bold)
                            Text(recommendations.explanation)
                                .font(.system(size: 10, weight: .regular, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                    }
                } else {
                    VStack {
                        Spacer()
                        ProgressView()
                        Text("Waiting for Claude...")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding()
        .frame(maxHeight: 300)
    }
}

struct EQSuggestionCard: View {
    let eq: EQSuggestion
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(eq.target)
                    .font(.caption2)
                    .fontWeight(.bold)
                Text("\(Int(eq.frequency_hz))Hz")
                    .font(.system(.subheadline, design: .monospaced))
            }
            
            Spacer()
            
            Text("\(eq.adjustment_db > 0 ? "+" : "")\(String(format: "%.1f", eq.adjustment_db)) dB")
                .font(.system(.subheadline, design: .monospaced))
                .fontWeight(.bold)
                .foregroundColor(eq.adjustment_db > 0 ? .green : .red)
        }
        .padding(8)
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(6)
    }
}

struct IssueCard: View {
    let issue: MixIssue
    
    var severityColor: Color {
        if issue.severity == 0 {
            return .green
        } else if issue.severity < 0.5 {
            return .yellow
        } else if issue.severity < 0.7 {
            return .orange
        } else {
            return .red
        }
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(severityColor)
                .frame(width: 12, height: 12)
                .padding(.top, 4)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(issue.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(issue.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color.secondary.opacity(0.1))
        .cornerRadius(8)
    }
}
