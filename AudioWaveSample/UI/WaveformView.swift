//
//  WaveformView.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

import SwiftUI
import Charts

struct WaveformView: View {
    let downsampledMagnitudes: [Float]
    let fftMagnitudes: [Float]
    let downsampleFactor: Int
    let magnitudeLimit: Float
    
    private let chartGradient = LinearGradient(
        gradient: Gradient(colors: [.blue, .purple, .red]),
        startPoint: .leading,
        endPoint: .trailing
    )
    
    var body: some View {
        Chart(downsampledMagnitudes.indices, id: \.self) { index in
            // 2. The LineMark
            LineMark(
                // a. frequency bins adjusted by Constants.downsampleFactor to spread points apart
                x: .value("Frequency", index * downsampleFactor),
                
                // b. the magnitude (intensity) of each frequency
                y: .value("Magnitude", downsampledMagnitudes[index])
            )
            
            // 3. Smoothing the curves
            .interpolationMethod(.catmullRom)
            
            // The line style
            .lineStyle(StrokeStyle(lineWidth: 3))
            // The color
            .foregroundStyle(chartGradient)
        }
        .chartYScale(domain: 0...max(fftMagnitudes.max() ?? 0, magnitudeLimit))
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .frame(height: 300)
        .padding()
        .animation(.easeOut, value: downsampledMagnitudes)
    }
}
