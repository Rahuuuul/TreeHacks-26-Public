//
//  IssueDetector.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//


import Foundation

struct MixIssue: Identifiable {
    let id = UUID()
    let title: String
    let severity: Float
    let description: String
}

final class IssueDetector {
    
    func detect(from bands: FrequencyBands, sensitivity: Float = 1.0) -> [MixIssue] {
        var issues: [MixIssue] = []
        
        
        // 1. Excessive Sub-Bass Rumble
        if bands.subBass > 0.7 / sensitivity {
            issues.append(MixIssue(
                title: "Excessive Sub-Bass",
                severity: 0.75,
                description: "Too much energy below 60 Hz. Use high-pass filter to clean up low end."
            ))
        }
        
        // 2. Boomy Kick
        if bands.bass > 0.7 / sensitivity && bands.bass > bands.subBass * 2 {
            issues.append(MixIssue(
                title: "Boomy Kick",
                severity: 0.75,
                description: "Excessive 60-120 Hz. Cut around 80-100 Hz to tighten kick drum."
            ))
        }
        
        // 3. Muddy Low-Mids
        if bands.lowMids > 0.65 / sensitivity {
            issues.append(MixIssue(
                title: "Muddy Low-Mids",
                severity: 0.8,
                description: "Too much 120-250 Hz. Cut around 150-200 Hz for clarity."
            ))
        }
        
        // 4. Boxy Sound (250-500 Hz)
        if bands.lowerMids > 0.7 / sensitivity {
            issues.append(MixIssue(
                title: "Boxy Sound",
                severity: 0.75,
                description: "Excessive 250-500 Hz. Cut around 300-400 Hz to reduce boxiness."
            ))
        }
        
        // 5. Thin Mix
        if (bands.bass + bands.lowMids + bands.lowerMids) / 3 < 0.25 * sensitivity {
            issues.append(MixIssue(
                title: "Thin Mix",
                severity: 0.65,
                description: "Lacking low-end body. Boost 80-200 Hz for warmth and weight."
            ))
        }
        
        // 6. Hollow Mids
        if bands.mids < 0.25 * sensitivity && (bands.bass > 0.4 || bands.presence > 0.4) {
            issues.append(MixIssue(
                title: "Hollow Mids",
                severity: 0.7,
                description: "Scooped 500-1000 Hz range. Boost for body and fullness."
            ))
        }
        
        // 7. Lack of Vocal Clarity
        if bands.upperMids < 0.3 * sensitivity && bands.presence < 0.35 * sensitivity {
            issues.append(MixIssue(
                title: "Lacks Vocal Clarity",
                severity: 0.7,
                description: "Not enough 1-4 kHz. Boost 1.5-3 kHz for vocal definition."
            ))
        }
        
        // 8. Nasal/Honky
        if bands.upperMids > 0.75 / sensitivity || (bands.lowerMids > 0.6 / sensitivity && bands.upperMids > 0.6 / sensitivity) {
            issues.append(MixIssue(
                title: "Nasal/Honky Sound",
                severity: 0.65,
                description: "Too much 1-2 kHz or 400 Hz. Cut to reduce nasality."
            ))
        }
        
        // 9. Harsh/Aggressive
        if bands.brightness > 0.7 / sensitivity || bands.presence > 0.75 / sensitivity {
            issues.append(MixIssue(
                title: "Harsh High-Mids",
                severity: 0.7,
                description: "Too much 2-6 kHz. Cut around 3-4 kHz to reduce harshness."
            ))
        }
        
        // 10. Excessive Sibilance
        if bands.brilliance > 0.75 / sensitivity {
            issues.append(MixIssue(
                title: "Excessive Sibilance",
                severity: 0.65,
                description: "Too much 6-10 kHz. Use de-esser or cut around 7-8 kHz."
            ))
        }
        
        // 11. Lacks Air/Sparkle
        if bands.air < 0.15 * sensitivity && (bands.presence > 0.3 || bands.brightness > 0.3) {
            issues.append(MixIssue(
                title: "Lacks Air/Sparkle",
                severity: 0.5,
                description: "Not enough 10-20 kHz. Add high shelf boost for openness."
            ))
        }
        
        // 12. Overly Bright
        if bands.air > 0.8 / sensitivity || (bands.brilliance > 0.7 / sensitivity && bands.air > 0.6 / sensitivity) {
            issues.append(MixIssue(
                title: "Overly Bright",
                severity: 0.6,
                description: "Too much high-frequency energy. May cause ear fatigue."
            ))
        }
        
        // 13. Dark/Dull Mix
        if (bands.presence + bands.brightness + bands.brilliance + bands.air) / 4 < 0.25 * sensitivity {
            issues.append(MixIssue(
                title: "Dark/Dull Mix",
                severity: 0.65,
                description: "Lacking high frequencies. Boost 3-10 kHz for brightness."
            ))
        }
        
        // 14. V-Shaped (Scooped)
        if bands.mids < 0.25 * sensitivity && bands.upperMids < 0.3 * sensitivity &&
           (bands.bass > 0.5 || bands.presence > 0.5) {
            issues.append(MixIssue(
                title: "V-Shaped Response",
                severity: 0.7,
                description: "Scooped midrange. Boost 500-2000 Hz for natural sound."
            ))
        }
        
        // POSITIVE FEEDBACK
        let avgLevel = (bands.bass + bands.lowMids + bands.lowerMids + bands.mids +
                       bands.upperMids + bands.presence + bands.brightness) / 7
        
        // Adjust balance thresholds based on sensitivity
        let minThreshold = 0.25 * sensitivity
        let maxThreshold = 0.7 / sensitivity
        
        let isBalanced =
            bands.bass > minThreshold && bands.bass < maxThreshold &&
            bands.lowMids > 0.2 * sensitivity && bands.lowMids < 0.6 / sensitivity &&
            bands.lowerMids > minThreshold && bands.lowerMids < 0.65 / sensitivity &&
            bands.mids > 0.3 * sensitivity && bands.mids < maxThreshold &&
            bands.upperMids > 0.3 * sensitivity && bands.upperMids < maxThreshold &&
            bands.presence > minThreshold && bands.presence < maxThreshold &&
            avgLevel > 0.3 * sensitivity && avgLevel < 0.6 / sensitivity
        
        if isBalanced && issues.isEmpty {
            issues.append(MixIssue(
                title: "✓ Well-Balanced Mix",
                severity: 0.0,
                description: "Good frequency distribution across the spectrum."
            ))
        }
        
        return issues
    }
}
