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
    // See lib/features/memories/services/video_shrinker.dart.
    FlutterMethodChannel(
      name: "anamarjorie/video_shrinker",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      guard call.method == "shrink",
        let arguments = call.arguments as? [String: Any],
        let from = arguments["from"] as? String,
        let to = arguments["to"] as? String,
        let bitrate = arguments["bitrate"] as? Int
      else {
        result(FlutterMethodNotImplemented)
        return
      }
      shrinkVideo(URL(fileURLWithPath: from), to: URL(fileURLWithPath: to), bitrate: bitrate) {
        worked in DispatchQueue.main.async { result(worked) }
      }
    }
    // See lib/features/memories/services/phone_screen.dart.
    FlutterMethodChannel(
      name: "anamarjorie/screen",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    ).setMethodCallHandler { call, result in
      UIApplication.shared.isIdleTimerDisabled = call.arguments as? Bool ?? false
      result(nil)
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

/// Writes a video as an MP4 that every phone can play: 1280 x 720 pixels, with normal
/// colours, about [bitrate] bits a second. Says if it worked.
private func shrinkVideo(
  _ from: URL, to: URL, bitrate: Int, done: @escaping (Bool) -> Void
) {
  let video = AVURLAsset(url: from)
  let seconds = video.duration.seconds
  guard seconds.isFinite, seconds > 0,
    let export = AVAssetExportSession(
      asset: video, presetName: AVAssetExportPreset1280x720)
  else { return done(false) }
  export.outputURL = to
  export.outputFileType = .mp4
  export.shouldOptimizeForNetworkUse = true
  // The preset alone makes files of three minutes too big to send.
  export.fileLengthLimit = Int64(seconds * Double(bitrate) / 8)
  export.exportAsynchronously { done(export.status == .completed) }
}
