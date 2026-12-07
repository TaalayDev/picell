import Flutter
import UIKit

@objc(MainViewController)
class MainViewController: FlutterViewController {
  // `UIVerticalBarBehavior` exists only in the iOS 27.1+ SDK. `@available` only
  // gates the runtime, so also gate compilation: Xcode 26.x (Swift 6.2) can't
  // see the type at all. Xcode 27+ ships a newer Swift compiler.
  #if compiler(>=6.3)
  @available(iOS 27.1, *)
  override var preferredVerticalBarBehavior: UIVerticalBarBehavior {
    return .disabled
  }
  #endif
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
