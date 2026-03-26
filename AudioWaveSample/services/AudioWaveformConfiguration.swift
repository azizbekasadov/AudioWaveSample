//
//  AudioWaveformConfiguration.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

struct AudioWaveformConfiguration {
    let sampleAmount: Int
    let downsampleFactor: Int
    let magnitudeLimit: Float
    let bufferSize: Int
    
    static let `default`: AudioWaveformConfiguration = AudioWaveformConfiguration(
        sampleAmount: 200,
        downsampleFactor: 8,
        magnitudeLimit: 100,
        bufferSize: 8192
    )
}
