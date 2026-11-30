import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var bgmPlayer: AVAudioPlayer?
  private var sfxPlayers: [AVAudioPlayer] = []

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
    try? AVAudioSession.sharedInstance().setActive(true)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "katana_slash_samurai/native",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      switch call.method {
      case "playSfx":
        if let args = call.arguments as? [String: Any],
           let typedData = args["bytes"] as? FlutterStandardTypedData {
          self.playSfx(data: typedData.data)
        }
        result(true)
      case "playBgm":
        if let args = call.arguments as? [String: Any],
           let typedData = args["bytes"] as? FlutterStandardTypedData {
          self.playBgm(data: typedData.data)
        }
        result(true)
      case "stopBgm":
        self.bgmPlayer?.stop()
        self.bgmPlayer = nil
        result(true)
      case "getSaveDir":
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?.path
        result(docs)
      case "toggleFullscreen":
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func playSfx(data: Data) {
    sfxPlayers.removeAll { !$0.isPlaying }
    do {
      let player = try AVAudioPlayer(data: data)
      player.prepareToPlay()
      player.play()
      sfxPlayers.append(player)
    } catch {}
  }

  private func playBgm(data: Data) {
    do {
      bgmPlayer?.stop()
      bgmPlayer = try AVAudioPlayer(data: data)
      bgmPlayer?.numberOfLoops = -1
      bgmPlayer?.volume = 0.55
      bgmPlayer?.prepareToPlay()
      bgmPlayer?.play()
    } catch {}
  }
}
