//
//  AppDelegate.swift
//  VizbeeDemo
//
//  Copyright © Vizbee Inc. All rights reserved.
//

import UIKit
import SwiftUI
import VizbeeKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    // Set by SceneDelegate: code that reads the app delegate's window (the Vizbee SDK does) keeps working
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        // Initialize Vizbee SDK
        VizbeeWrapper.shared.initVizbeeSDK()
        
        // start listening for connection state changes
        NotificationCenter.default.addObserver(self, selector: #selector(handleOnConnection(_:)), name: NSNotification.Name(VizbeeWrapper.kVZBCastConnected), object: nil)
        
        // listen for message
        listenForMessages()
        
        return true
    }
    
    /// handle tv connection state
    @objc func handleOnConnection(_ noitification: NSNotification) {
        
        print("Vizbee::AppDelegate: handleOnConnection - Mobile is now connected to the TV.")
        
        // send initial message on connection if needed
        let mobileToTVMessager = VizbeeWrapper.shared.mobileToTVMessager
        if let eventName = mobileToTVMessager?.kEventName, let message = mobileToTVMessager?.getMessage() {
            mobileToTVMessager?.send(eventName:eventName, data: message)
        }
    }
    
    /// Handle received messages from the connected TV
    func listenForMessages() {
        
        // Set up message listener
        let mobileToTVMessager = VizbeeWrapper.shared.mobileToTVMessager
        mobileToTVMessager?.setMessageListener { connectedTVInfo, messageName, message in
            // Message received from TV
            print("Vizbee::AppDelegate: listenForMessages - Received message from TV \(connectedTVInfo.friendlyName) MessageName: '\(messageName)', Message: \(message)")
            
            // Add your custom handling logic here
        }
    }
    
    // The app uses the scene lifecycle: UIKit on iOS 27 stops an app built with the iOS 27 SDK at launch without it.
    // The window is created in SceneDelegate.
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }

}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        let castingViewModel = CastingViewModel()
        let homeView = HomeView(castingViewModel: castingViewModel)
        window.rootViewController = CustomHostingController(rootView: homeView)
        self.window = window
        (UIApplication.shared.delegate as? AppDelegate)?.window = window
        window.makeKeyAndVisible()
    }

    // With the scene lifecycle UIKit calls this in place of applicationDidBecomeActive
    func sceneDidBecomeActive(_ scene: UIScene) {
        if let userInterfaceStyle = window?.traitCollection.userInterfaceStyle {
            Vizbee.setUIConfig(DemoAppVizbeeStyle.getUIStyle(style: userInterfaceStyle))
        }
    }

}
