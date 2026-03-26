//
//  FFTTransformer.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

import Foundation
import Accelerate

final class FFTTransformer {
    private let configuration: AudioWaveformConfiguration
    private var fftSetup: OpaquePointer?
    
    init(
        configuration: AudioWaveformConfiguration,
        fftSetup: OpaquePointer? = nil
    ) {
        self.configuration = configuration
        self.fftSetup = fftSetup
    }
    
    func setup() {
        fftSetup = vDSP_DFT_zop_CreateSetup(nil, UInt(configuration.bufferSize), .FORWARD)
    }
    
    func performFFT(data: [Float]) async -> [Float] {
        // Check the configuration
        guard let setup = fftSetup else {
            return [Float](repeating: 0, count: configuration.sampleAmount)
        }
        
        // 1. Copy of the audio samples as float
        var realIn = data
        // 2. The imaginary part
        var imagIn = [Float](repeating: 0, count: configuration.bufferSize)
        
        // 3. The transformed values of the real data
        var realOut = [Float](repeating: 0, count: configuration.bufferSize)
        // The transformed values of the imaginary data
        var imagOut = [Float](repeating: 0, count: configuration.bufferSize)
        
        // Property storing computed magnitudes
        var magnitudes = [Float](repeating: 0, count: configuration.sampleAmount)
        
        // 1. Nested loops to safely access all data
        realIn.withUnsafeMutableBufferPointer { realInPtr in
            imagIn.withUnsafeMutableBufferPointer { imagInPtr in
                realOut.withUnsafeMutableBufferPointer { realOutPtr in
                    imagOut.withUnsafeMutableBufferPointer { imagOutPtr in
                        // 2. Execute the Discrete Fourier Transform (DFT)
                        vDSP_DFT_Execute(setup, realInPtr.baseAddress!, imagInPtr.baseAddress!, realOutPtr.baseAddress!, imagOutPtr.baseAddress!)
                        
                        
                        // 3. Hold the DFT output
                        var complex = DSPSplitComplex(realp: realOutPtr.baseAddress!, imagp: imagOutPtr.baseAddress!)
                        // 4. Compute and save the magnitude of each frequency component
                        vDSP_zvabs(&complex, 1, &magnitudes, 1, UInt(configuration.sampleAmount))
                        
                    }
                }
            }
        }
        
        return magnitudes.map { min($0, configuration.magnitudeLimit) }
    }
    
    func release() {
        if let setup = fftSetup {
            vDSP_DFT_DestroySetup(setup)
            fftSetup = nil
        }
    }
}
