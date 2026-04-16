//
//  SpectrumView.swift
//  AudioAIApp
//
//  Created by Rahul Kumar on 14/2/2026.
//

import SwiftUI
import Charts


struct SpectrumView: View {
    @EnvironmentObject var audio: AudioEngineManager


    func getFrequencyLabel(for index: Int) -> String? {
        let labeledBands: [Int: String] = [
            0: "20 Hz",
            3: "100 Hz",
            7: "200 Hz",
            12: "400 Hz",
            16: "600 Hz",
            20: "800 Hz",
            22: "1 kHz",
            27: "2 kHz",
            32: "4 kHz",
            36: "6 kHz",
            40: "8 kHz",
            42: "10 kHz",
            47: "20 kHz",
        ]
        return labeledBands[index]
    }

    var body: some View {
        Chart {
            ForEach(Array(audio.spectrum.enumerated()), id: \.offset) { index, value in
                BarMark(
                    x: .value("Band", index),
                    y: .value("Magnitude", value),
                    width: .fixed(10)
                )
                .foregroundStyle(.blue)
                .annotation(position: .bottom) {
                    if let label = getFrequencyLabel(for: index) {
                        Text(label)
                            .font(.caption2)
                    }
                }
            }
        }
        .chartXScale(
            domain: 0...(max(audio.spectrum.count - 1, 0))
        )
        .chartXAxis(.hidden)
        .chartYScale(domain: 0...1)
        .frame(height: 300)
        .padding()
    }
}
