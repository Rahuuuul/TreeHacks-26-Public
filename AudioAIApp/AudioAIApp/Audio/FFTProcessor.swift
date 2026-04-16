//
//  FFTProcessor.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import Foundation
import AVFoundation
import Accelerate

final class FFTProcessor {

    private let fftSize: Int = 2048
    private let log2n: vDSP_Length
    private let fftSetup: FFTSetup
    
    private var previousSmoothed: [Float] = []
    
    var bandFrequencies: [Float] {
        return bands
    }

    

    private let customBands: [Float] = [
        20, 45, 70,
        
        100, 125, 150, 175,
        200, 240, 280, 320, 360,
        400, 450, 500, 550,
        600, 650, 700, 750,
        800, 900,
        
        1000, 1200, 1400, 1600, 1800,
        2000, 2400, 2800, 3200, 3600,
        4000, 4500, 5000, 5500,
        6000, 6500, 7000, 7500,
        8000, 9000,
        
        10000, 12000, 14000, 16000, 18000,
        20000
    ]
    
    private var bands: [Float] {
        return customBands
    }

    init() {
        log2n = vDSP_Length(log2(Float(fftSize)))
        fftSetup = vDSP_create_fftsetup(log2n, Int32(kFFTRadix2))!
    }

    func process(buffer: AVAudioPCMBuffer) -> [Float] {
        guard let channelData = buffer.floatChannelData?[0] else {
            return []
        }

        var samples = Array(UnsafeBufferPointer(start: channelData, count: fftSize))

        var window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))
        vDSP_vmul(samples, 1, window, 1, &samples, 1, vDSP_Length(fftSize))

        var real = [Float](repeating: 0, count: fftSize/2)
        var imag = [Float](repeating: 0, count: fftSize/2)

        real.withUnsafeMutableBufferPointer { realPtr in
            imag.withUnsafeMutableBufferPointer { imagPtr in
                var split = DSPSplitComplex(realp: realPtr.baseAddress!, imagp: imagPtr.baseAddress!)
                samples.withUnsafeBufferPointer { ptr in
                    ptr.baseAddress!.withMemoryRebound(to: DSPComplex.self, capacity: fftSize) {
                        vDSP_ctoz($0, 2, &split, 1, vDSP_Length(fftSize/2))
                    }
                }
                vDSP_fft_zrip(fftSetup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
            }
        }

        var magnitudes = [Float](repeating: 0, count: fftSize/2)
        real.withUnsafeMutableBufferPointer { realPtr in
            imag.withUnsafeMutableBufferPointer { imagPtr in
                var split = DSPSplitComplex(realp: realPtr.baseAddress!, imagp: imagPtr.baseAddress!)
                vDSP_zvmags(&split, 1, &magnitudes, 1, vDSP_Length(fftSize/2))
            }
        }

        let sampleRate = Float(buffer.format.sampleRate)
        let numBands = bands.count
        
        var bandBoundaries: [(lower: Float, upper: Float)] = []
        
        for i in 0..<numBands {
            let centerFreq = bands[i]
            
            let lowerBound: Float
            let upperBound: Float
            
            if i == 0 {
                lowerBound = centerFreq * 0.7  // Extend lower
            } else {
                lowerBound = (bands[i-1] + centerFreq) / 2
            }
            
            if i == numBands - 1 {
                upperBound = centerFreq * 1.3  // Extend upper
            } else {
                upperBound = (centerFreq + bands[i+1]) / 2
            }
            
            bandBoundaries.append((lowerBound, upperBound))
        }
        
        var frequencyBands = [Float](repeating: 0, count: numBands)
        var counts = [Int](repeating: 0, count: numBands)
        
        for (i, magnitude) in magnitudes.enumerated() {
            let freq = Float(i) * sampleRate / Float(fftSize)
            
            for (bandIndex, boundary) in bandBoundaries.enumerated() {
                if freq >= boundary.lower && freq < boundary.upper {
                    frequencyBands[bandIndex] += magnitude
                    counts[bandIndex] += 1
                    break
                }
            }
        }
        
        for i in 0..<numBands {
            if counts[i] > 0 {
                frequencyBands[i] /= Float(counts[i])
            }
        }

        let amplitudes = frequencyBands.map { sqrt($0) }

        let maxVal = amplitudes.max() ?? 1
        let normalized = amplitudes.map { min($0 / max(maxVal, 0.01), 1.0) }

        if previousSmoothed.isEmpty || previousSmoothed.count != numBands {
            previousSmoothed = Array(repeating: 0, count: numBands)
        }

        let smoothing: Float = 0.7
        var smoothed = [Float](repeating: 0, count: numBands)
        for i in 0..<numBands {
            smoothed[i] = (normalized[i] * smoothing) + (previousSmoothed[i] * (1 - smoothing))
        }
        
        previousSmoothed = smoothed

        return smoothed
    }
    
    func getFrequencyForBand(_ band: Int) -> Float {
        guard band < bands.count else { return 0 }
        return bands[band]
    }
    
    private func generateLogBands(from minFreq: Float, to maxFreq: Float, count: Int) -> [Float] {
        let logMin = log10(minFreq)
        let logMax = log10(maxFreq)
        let logStep = (logMax - logMin) / Float(count - 1)
        
        return (0..<count).map { i in
            pow(10, logMin + Float(i) * logStep)
        }
    }
}
