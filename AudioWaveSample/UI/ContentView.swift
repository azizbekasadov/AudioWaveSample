//
//  ContentView.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

import SwiftUI

struct ContentView: View {
    private var monitor: AudioWaveformMonitor
    private var configuration: AudioWaveformConfiguration
    
    init(
        monitor: AudioWaveformMonitor,
        configuration: AudioWaveformConfiguration
    ) {
        self.monitor = monitor
        self.configuration = configuration
    }
    
    var body: some View {
        VStack(spacing: 20) {
            titleView
            Spacer()
            chartsView
            controlButton
        }
        .padding(.bottom, 20)
        .padding()
    }
    
    private var titleView: some View {
        Text("Live Audio Waveform")
            .font(.title2.bold())
            .padding(.top, 20)
    }
    
    private var controlButton: some View {
        Button(action: {
            if monitor.isMonitoring {
                monitor.stopMonitoring()
            } else {
                Task { await monitor.startMonitoring() }
            }
        }) {
            Label(monitor.isMonitoring ? "Stop" : "Start", systemImage: monitor.isMonitoring ? "stop.fill" : "waveform")
                .font(.title2.bold())
                .frame(maxWidth: .infinity)
                .padding()
                .background(monitor.isMonitoring ? Color.red : Color.blue)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)
        }
    }
    
    private var chartsView: some View {
        WaveformView(
            downsampledMagnitudes: monitor.downsampledMagnitudes,
            fftMagnitudes: monitor.fftMagnitudes,
            downsampleFactor: configuration.downsampleFactor,
            magnitudeLimit: configuration.magnitudeLimit
        )
    }
}

