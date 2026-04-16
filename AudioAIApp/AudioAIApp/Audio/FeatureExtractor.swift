//
//  FeatureExtractor.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import Foundation

struct FrequencyBands {
    var subBass: Float       // 20-60 Hz - Deep rumble, sub frequencies
    var bass: Float          // 60-120 Hz - Kick drum fundamental
    var lowMids: Float       // 120-250 Hz - Muddiness range, bass body
    var lowerMids: Float     // 250-500 Hz - Boxiness, warmth
    var mids: Float          // 500-1000 Hz - Body, fundamental vocals
    var upperMids: Float     // 1000-2000 Hz - Vocal clarity, definition
    var presence: Float      // 2000-4000 Hz - Vocal presence, attack
    var brightness: Float    // 4000-6000 Hz - Clarity, edge
    var brilliance: Float    // 6000-10000 Hz - Sibilance, cymbals
    var air: Float           // 10000-20000 Hz - Air, sparkle, openness
}

final class FeatureExtractor {
    
    // Extract from your 48 custom bands directly
    func extract(from spectrum: [Float]) -> FrequencyBands {
        guard spectrum.count == 48 else {
            return FrequencyBands(
                subBass: 0, bass: 0, lowMids: 0, lowerMids: 0, mids: 0,
                upperMids: 0, presence: 0, brightness: 0, brilliance: 0, air: 0
            )
        }
        
        
        let subBass = average(spectrum, from: 0, to: 2)      // 20-70 Hz
        let bass = average(spectrum, from: 3, to: 6)         // 100-175 Hz
        let lowMids = average(spectrum, from: 7, to: 9)      // 200-280 Hz
        let lowerMids = average(spectrum, from: 10, to: 14)  // 320-500 Hz
        let mids = average(spectrum, from: 15, to: 21)       // 550-900 Hz
        let upperMids = average(spectrum, from: 22, to: 26)  // 1000-1800 Hz
        let presence = average(spectrum, from: 27, to: 31)   // 2000-3600 Hz
        let brightness = average(spectrum, from: 32, to: 35) // 4000-5500 Hz
        let brilliance = average(spectrum, from: 36, to: 41) // 6000-9000 Hz
        let air = average(spectrum, from: 42, to: 47)        // 10000-20000 Hz
        
        return FrequencyBands(
            subBass: subBass,
            bass: bass,
            lowMids: lowMids,
            lowerMids: lowerMids,
            mids: mids,
            upperMids: upperMids,
            presence: presence,
            brightness: brightness,
            brilliance: brilliance,
            air: air
        )
    }
    
    private func average(_ spectrum: [Float], from start: Int, to end: Int) -> Float {
        let slice = spectrum[start...end]
        return slice.reduce(0, +) / Float(slice.count)
    }
}
