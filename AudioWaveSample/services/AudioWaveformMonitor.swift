//
//  AudioWaveformMonitor.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

import Accelerate
import AVFoundation

/// `AudioWaveformMonitor` handles real-time audio input;
/// It is the responsible for converting it from time-based samples into frequency-based
/// magnitudes using a function that performs a Fast Fourier Transform (FFT).
@MainActor
@Observable
final class AudioWaveformMonitor {
    private var audioEngine = AVAudioEngine()
    private let configuration: AudioWaveformConfiguration
    private let transformer: FFTTransformer
    
    init(configuration: AudioWaveformConfiguration) {
        self.configuration = configuration
        self.transformer = FFTTransformer(configuration: configuration)
        
        self.fftMagnitudes = [Float](repeating: 0, count: configuration.sampleAmount)
    }
    
    var fftMagnitudes = [Float]()

    var downsampledMagnitudes: [Float] {
        fftMagnitudes
            .lazy
            .enumerated()
            .compactMap { index, value in
                index.isMultiple(of: configuration.downsampleFactor) ? value : nil
            }
    }
    
    var isMonitoring = false
    
    // The methods to be implemented
    func startMonitoring() async {
        // 1. Set up the input node from the audio engine
        let inputNode = audioEngine.inputNode
        // 2. Set up the input format from the audio engine
        let inputFormat = inputNode.inputFormat(forBus: 0)
        
        // 3. Set the FFT configuration
        transformer.setup()
        
        // Listen to microphone input
        // The audioStream instance bridges callback-based audio input into Swift 6’s
        // more structured concurrency: marking the closure @Sendableensures it’s
        // thread-safe and complies with the most up to date stricter concurrency rules.
        let audioStream = AsyncStream<[Float]> { continuation in
            inputNode.installTap(onBus: 0, bufferSize: UInt32(configuration.bufferSize), format: inputFormat) { @Sendable buffer, _ in
                // 1. Access the first audio channel
                let channelData = buffer.floatChannelData?[0]
                let frameCount = Int(buffer.frameLength)
                
                // 2. Convert it into a Float array
                let floatData = Array(UnsafeBufferPointer(start: channelData, count: frameCount))
                
                // 3. Yield into the stream
                continuation.yield(floatData)
            }
        }
        
        do {
            // 1. Start the audioEngine
            try audioEngine.start()
            // 2. Update the property to monitor the state of the audioEngine
            isMonitoring = true
        } catch {
            return print("Error starting audio engine: \(error.localizedDescription)")
        }
        
        // 3. Retrieving the data from the audioStream
        for await floatData in audioStream {
            // 4. For each buffer, compute the FFT and store the results
            self.fftMagnitudes = await transformer.performFFT(data: floatData)
        }
    }
    
    func stopMonitoring() {
        // 1. Stop the audioEngine
        audioEngine.stop()
        
        // 2. Remove the tap from the microphone input
        audioEngine.inputNode.removeTap(onBus: 0)
        
        // 3. Reset the fftMagnitudes array to all zeros, to clear the visualization
        fftMagnitudes = [Float](repeating: 0, count: configuration.sampleAmount)
        
        // 4. Release the FFT setup free system memory
        transformer.release()
        
        // 5. Update the audioEngine state property
        isMonitoring = false
    }
}
