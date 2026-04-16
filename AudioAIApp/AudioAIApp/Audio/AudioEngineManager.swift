//
//  AudioEngineManager.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import Foundation
import AVFoundation

enum AudioSource {
    case microphone
    case file(URL)
}

final class AudioEngineManager: ObservableObject {
    private let engine = AVAudioEngine()
    private let bus = 0
    
    @Published var spectrum: [Float] = []
    @Published var isPlaying: Bool = false
    @Published var detectedIssues: [MixIssue] = []
    @Published var mixContext: MixContext = .default
    
    @Published var currentAnalysis: AIAnalysisResponse?
    @Published var isAIEnabled: Bool = false
    
    private var isLLMRequestRunning = false
    private var lastLLMCallDate: Date?
    private let llmMinimumInterval: TimeInterval = 30.0
    private let fftProcessor = FFTProcessor()
    private let featureExtractor = FeatureExtractor()
    private let issueDetector = IssueDetector()
    
    private var playerNode: AVAudioPlayerNode?
    private var audioFile: AVAudioFile?
    private var currentSource: AudioSource = .microphone
    private var analysisTimer: Timer?
    private(set) var lastAnalyzedBands: FrequencyBands?
    
    
    
    private func buildLLMPrompt(
        bands: FrequencyBands,
        issuesString: String,
        context: MixContext
    ) -> String {
        let genreList = context.selectedGenres.map { $0.rawValue }.joined(separator: ", ")
        return """
        You are an expert live sound engineer and music production analyst.

        You MUST return valid JSON only.
        Do NOT include markdown.
        Do NOT include commentary.
        Do NOT include explanations outside the JSON.
        The output must strictly follow the schema defined below.

        ========================
        REQUIRED JSON SCHEMA
        ========================

        {
            "prompt_1": {
              "suno_prompt": "Deep melodic techno intermission track, 122 BPM, rich pads, driving kick...",
              "tags": ["techno", "intermission", "instrumental"],
              "title": "Intermission Track 1"
            },
          "prompt_2": {
            "diagnosis": string,
            "eq_suggestions": [
              {
                "frequency_hz": number,
                "adjustment_db": number,
                "q": number,
                "target": string
              }
            ],
            "explanation": string
          }
        }

        ========================
        INPUT DATA
        ========================

        Frequency Analysis:
        Sub-bass (20–60 Hz): \(bands.subBass)
        Bass (60–120 Hz): \(bands.bass)
        Low-mids (120–250 Hz): \(bands.lowMids)
        Lower-mids (250–500 Hz): \(bands.lowerMids)
        Mids (500–1k Hz): \(bands.mids)
        Upper-mids (1–2k Hz): \(bands.upperMids)
        Presence (2–4k Hz): \(bands.presence)
        Brightness (4–6k Hz): \(bands.brightness)
        Brilliance (6–10k Hz): \(bands.brilliance)
        Air (10–20k Hz): \(bands.air)

        Detected Issues:
        \(issuesString.isEmpty ? "None detected" : issuesString)

        Context:
        Setup Type: \(context.setupType.rawValue)
        Genre: \(genreList)
        Venue Size: \(context.venueSize.capacity)
        Sensitivity Level: \(context.sensitivity.rawValue)

        ========================
        TASKS
        ========================

        PROMPT 1 (Suno Generation Prompt):
        Generate a detailed musical style description under 200 characters.
        STRICT RULES:
        - Instrumental only.
        - Do NOT allow vocals.
        - Include: Genre, Rhythm, Key instruments, Textures, and Emotional tone.

        PROMPT 2 (Live Mix Recommendations):
        Based on the frequency profile and context, provide:
        1. Professional technical diagnosis.
        2. Max 3 precise EQ recommendations (Hz, dB, Q, Target).
        3. Technical explanation.

        Return strictly valid JSON following the schema.
        """
    }
    
    private func callLLMIfNeeded(bands: FrequencyBands) {
            guard !isLLMRequestRunning else { return }
            
            if let lastCall = lastLLMCallDate {
                let elapsed = Date().timeIntervalSince(lastCall)
                guard elapsed >= llmMinimumInterval else { return }
            }
            print("Bands analyzed. Requesting AI insight...")
            
            isLLMRequestRunning = true
            lastLLMCallDate = Date()
            
            let context = mixContext
            let issuesString = detectedIssues.map {
                "- \($0.title) (severity: \(String(format: "%.2f", $0.severity)))"
            }.joined(separator: "\n")
            
            let prompt = buildLLMPrompt(bands: bands, issuesString: issuesString, context: context)
            
            Task {
                do {
                    let rawResult = try await ClaudeService.shared.send(prompt: prompt)
                    
                    let cleaned = rawResult
                        .replacingOccurrences(of: "```json", with: "")
                        .replacingOccurrences(of: "```", with: "")
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    if let data = cleaned.data(using: .utf8) {
                        let decoded = try JSONDecoder().decode(AIAnalysisResponse.self, from: data)
                        
                        await MainActor.run {
                            self.currentAnalysis = decoded
                            print("✅ AI Analysis Updated: \(decoded.prompt_1.title)")
                            print(decoded.prompt_2.eq_suggestions)
                        }
                    }
                } catch {
                    print("❌ LLM Logic Error: \(error)")
                }
                
                await MainActor.run {
                    self.isLLMRequestRunning = false
                }
            }
        }
    init() {
        setupAudio()
        startPeriodicAnalysis()
    }
    
    
    func useMicrophone() {
        stopFilePlayback()
        currentSource = .microphone
        setupMicrophoneInput()
    }
    
    func useFile(url: URL) {
        stopMicrophoneInput()
        currentSource = .file(url)
        setupFilePlayback(url: url)
    }
    
    func togglePlayback() {
        guard case .file = currentSource else { return }
        if isPlaying {
            playerNode?.pause()
            isPlaying = false
        } else {
            playerNode?.play()
            isPlaying = true
        }
    }
    

    private func setupAudio() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setPreferredSampleRate(48000)
            try session.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
            return
        }
        setupMicrophoneInput()
    }
    
    private func setupMicrophoneInput() {
        engine.inputNode.removeTap(onBus: 0)
        let inputNode = engine.inputNode
        let inputFormat = inputNode.inputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 2048, format: inputFormat) { [weak self] buffer, _ in
            guard let self = self else { return }
            let magnitudes = self.fftProcessor.process(buffer: buffer)
            DispatchQueue.main.async { self.spectrum = magnitudes }
        }
        
        if !engine.isRunning {
            try? engine.start()
        }
    }
    
    private func setupFilePlayback(url: URL) {
        if engine.isRunning { engine.stop() }
        if let playerNode = playerNode { engine.disconnectNodeOutput(playerNode) }
        
        if playerNode == nil {
            playerNode = AVAudioPlayerNode()
            engine.attach(playerNode!)
        }
        
        do {
            audioFile = try AVAudioFile(forReading: url)
            guard let audioFile = audioFile, let playerNode = playerNode else { return }
            
            let fileFormat = audioFile.processingFormat
            let outputFormat = engine.outputNode.outputFormat(forBus: 0)
            let mixerFormat = AVAudioFormat(standardFormatWithSampleRate: outputFormat.sampleRate, channels: outputFormat.channelCount)
            
            engine.connect(playerNode, to: engine.mainMixerNode, format: fileFormat)
            engine.connect(engine.mainMixerNode, to: engine.outputNode, format: mixerFormat)
            
            engine.mainMixerNode.installTap(onBus: 0, bufferSize: 2048, format: nil) { [weak self] buffer, _ in
                guard let self = self else { return }
                let magnitudes = self.fftProcessor.process(buffer: buffer)
                DispatchQueue.main.async { self.spectrum = magnitudes }
            }
            
            engine.prepare()
            try engine.start()
            scheduleFile()
            playerNode.play()
            isPlaying = true
        } catch {
            print("❌ File playback setup failed: \(error)")
        }
    }
    
    private func scheduleFile() {
        guard let playerNode = playerNode, let audioFile = audioFile else { return }
        playerNode.scheduleFile(audioFile, at: nil) { [weak self] in
            DispatchQueue.main.async { self?.scheduleFile() }
        }
    }
    
    private func stopMicrophoneInput() {
        engine.inputNode.removeTap(onBus: 0)
    }
    
    private func stopFilePlayback() {
        playerNode?.stop()
        engine.mainMixerNode.removeTap(onBus: 0)
        isPlaying = false
        if let playerNode = playerNode {
            engine.detach(playerNode)
            self.playerNode = nil
        }
        audioFile = nil
        if engine.isRunning { engine.stop() }
    }
    
    
    private func startPeriodicAnalysis() {
        analysisTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.analyzeSpectrum()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.analyzeSpectrum()
        }
    }
    
    private func analyzeSpectrum() {
        guard !spectrum.isEmpty else { return }
        
        let bands = featureExtractor.extract(from: spectrum)
        lastAnalyzedBands = bands
        
        let sensitivity = mixContext.sensitivity.multiplier
        let issues = issueDetector.detect(from: bands, sensitivity: sensitivity)
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.detectedIssues = issues
            
            
            print("\n=== Mix Analysis Update ===")
            
            if self.isAIEnabled {
                self.callLLMIfNeeded(bands: bands)
            }
            else {
                print("AI is disabled: Skipping Claude request.")
            }
        }
    }
    
    deinit {
        analysisTimer?.invalidate()
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        engine.mainMixerNode.removeTap(onBus: 0)
    }
}
