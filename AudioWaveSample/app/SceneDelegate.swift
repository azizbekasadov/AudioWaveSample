//
//  SceneDelegate.swift
//  AudioWaveSample
//
//  Created by Azizbek Asadov on 26.03.2026.
//

import UIKit
import SwiftUI

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    private let configuration = AudioWaveformConfiguration.default
    
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else {
            return
        }
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = UIHostingController(
            rootView: ContentView(
                monitor: AudioWaveformMonitor(
                    configuration: configuration
                ),
                configuration: configuration
            )
        )
        window?.makeKeyAndVisible()
    }

    private func makeAudioWaveformView() -> UIViewController {
        UIHostingController(
            rootView: ContentView(
                monitor: makeAudioWaveformMonitor(),
                configuration: configuration
            )
        )
    }
    
    private func makeAudioWaveformMonitor() -> AudioWaveformMonitor {
        AudioWaveformMonitor(
            configuration: configuration
        )
    }
}

