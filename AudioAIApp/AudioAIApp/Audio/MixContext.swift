//
//  MixContext.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import Foundation

enum SetupType: String, CaseIterable, Identifiable {
    case singleMaleVocal = "Single Male Vocal"
    case singleFemaleVocal = "Single Female Vocal"
    case duoVocals = "Duo Vocals"
    case band4Piece = "4-Piece Band"
    case band5Piece = "5-Piece Band"
    case metalBand = "Metal Band"
    case orchestra = "Orchestra"
    case choir = "Choir"
    case djSet = "DJ Set"
    case acousticSolo = "Acoustic Solo"
    case jazzCombo = "Jazz Combo"
    case hiphopLive = "Hip-Hop Live"
    
    var id: String { self.rawValue }
}

enum Genre: String, CaseIterable, Identifiable {
    case rock = "Rock"
    case indieRock = "Indie Rock"
    case metal = "Metal"
    case pop = "Pop"
    case country = "Country"
    case jazz = "Jazz"
    case blues = "Blues"
    case classical = "Classical"
    case electronic = "Electronic"
    case hiphop = "Hip-Hop"
    case rnb = "R&B"
    case folk = "Folk"
    case gospel = "Gospel"
    case reggae = "Reggae"
    case punk = "Punk"
    case soul = "Soul"
    
    var id: String { self.rawValue }
}

enum VenueSize: String, CaseIterable, Identifiable {
    case intimate = "50-100 cap (Intimate)"
    case small = "100-200 cap (Small Club)"
    case medium = "200-500 cap (Medium Venue)"
    case large = "500-1000 cap (Large Club)"
    case theater = "1000-2000 cap (Theater)"
    case arena = "2000+ cap (Arena)"
    
    var id: String { self.rawValue }
    
    var capacity: String {
        switch self {
        case .intimate: return "50-100 cap"
        case .small: return "100-200 cap"
        case .medium: return "200-500 cap"
        case .large: return "500-1000 cap"
        case .theater: return "1000-2000 cap"
        case .arena: return "2000+ cap"
        }
    }
}

enum AnalysisSensitivity: String, CaseIterable, Identifiable {
    case relaxed = "Relaxed (Fewer Warnings)"
    case moderate = "Moderate (Balanced)"
    case strict = "Strict (More Critical)"
    case veryStrict = "Very Strict (Studio Quality)"
    
    var id: String { self.rawValue }
    
    var multiplier: Float {
        switch self {
        case .relaxed: return 1.3      // 30% more tolerant
        case .moderate: return 1.0     // Default
        case .strict: return 0.8       // 20% more strict
        case .veryStrict: return 0.6   // 40% more strict
        }
    }
    
    var description: String {
        switch self {
        case .relaxed: return "Good for live venues with acoustic challenges"
        case .moderate: return "Balanced for most live situations"
        case .strict: return "Higher standards for quality venues"
        case .veryStrict: return "Studio-level precision"
        }
    }
}

struct MixContext {
    var setupType: SetupType
    var selectedGenres: Set<Genre>
    var venueSize: VenueSize
    var sensitivity: AnalysisSensitivity
    
    static let `default` = MixContext(
        setupType: .singleFemaleVocal,
        selectedGenres: [.soul],
        venueSize: .large,
        sensitivity: .moderate
    )
}
