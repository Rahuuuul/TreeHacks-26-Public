//
//  AudioAIAppApp.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI

@main
struct AudioAIAppApp: App {
    @StateObject private var audioManager = AudioEngineManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioManager)
        }
    }
}
