import AVFoundation
import Flutter
import UIKit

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
    // See lib/features/memories/services/video_still.dart.
    let channel = FlutterMethodChannel(
      name: "anamarjorie/video_still",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "read",
        let arguments = call.arguments as? [String: Any],
        let address = arguments["url"] as? String,
        let url = URL(string: address),
        let pixels = arguments["pixels"] as? Int
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      DispatchQueue.global(qos: .userInitiated).async {
        let still = readVideoStill(url, pixels: pixels)
        DispatchQueue.main.async { result(still) }
      }
    }
  }
}

/// The first picture of a video as a JPEG, and its length in milliseconds.
private func readVideoStill(_ url: URL, pixels: Int) -> [String: Any]? {
  let video = AVURLAsset(url: url)
  let pictures = AVAssetImageGenerator(asset: video)
  pictures.appliesPreferredTrackTransform = true
  pictures.maximumSize = CGSize(width: pixels, height: pixels)
  guard let frame = try? pictures.copyCGImage(at: .zero, actualTime: nil),
    let picture = UIImage(cgImage: frame).jpegData(compressionQuality: 0.82)
  else { return nil }
  let seconds = video.duration.seconds
  guard seconds.isFinite else { return nil }
  return [
    "picture": FlutterStandardTypedData(bytes: picture),
    "length": Int(seconds * 1000),
  ]
}
