import Capacitor
import AudioToolbox
import AVFoundation

/// `play`: plays an iOS system sound by its SystemSoundID. System sounds follow the
/// silent switch and never interrupt the user's music (used for the ruler tick).
///
/// `playEvent`: the app's signal sounds (set saved, rest over, record, warning).
/// They are rendered here as a short PCM clip and played through an audio session
/// in the `.playback` category with `.mixWithOthers`: the sound is heard even with
/// the silent switch on, and the user's music keeps playing under it. Haptics are
/// handled by the Haptics plugin and do not depend on the silent switch.
@objc(MekkioSoundPlugin)
public class MekkioSoundPlugin: CAPPlugin, CAPBridgedPlugin, AVAudioPlayerDelegate {
    public let identifier = "MekkioSoundPlugin"
    public let jsName = "MekkioSound"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "play", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "playEvent", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setPlayback", returnType: CAPPluginReturnPromise)
    ]

    private var players: [AVAudioPlayer] = []
    /// true while Mekkio Wrap plays its music: the web view's audio is heard with the
    /// silent switch on (like a video) and the user's own music pauses; back to ambient on close.
    private var longPlayback = false

    @objc public func setPlayback(_ call: CAPPluginCall) {
        let on = call.getBool("on") ?? false
        DispatchQueue.main.async {
            let session = AVAudioSession.sharedInstance()
            self.longPlayback = on
            do {
                if on {
                    try session.setCategory(.playback, mode: .default, options: [])
                    try session.setActive(true)
                } else if self.players.isEmpty {
                    try? session.setActive(false, options: .notifyOthersOnDeactivation)
                    try session.setCategory(.ambient, mode: .default, options: [])
                }
                call.resolve()
            } catch {
                call.reject("audio session: \(error.localizedDescription)")
            }
        }
    }

    /// Signals that use an iOS system sound file instead of the app's own clip.
    /// health_notification = Health app alert, New/Fanfare = Fanfare, warsaw = Warsaw.
    private static let systemFiles: [String: String] = ["rest": "health_notification", "record": "New/Fanfare", "warning": "warsaw", "set": "payment_success"]

    @objc public func play(_ call: CAPPluginCall) {
        guard let id = call.getInt("id"), id > 0 else {
            call.reject("id required")
            return
        }
        AudioServicesPlaySystemSound(SystemSoundID(id))
        call.resolve()
    }

    @objc public func playEvent(_ call: CAPPluginCall) {
        guard let kind = call.getString("kind") else {
            call.reject("kind required")
            return
        }
        // Some signals use an iOS system sound file (read from the system folder); if the file
        // can't be read, the app's own synthesized clip below is played instead.
        let systemFile = MekkioSoundPlugin.systemFiles[kind].map { URL(fileURLWithPath: "/System/Library/Audio/UISounds/\($0).caf") }
        let systemOK = systemFile.map { FileManager.default.isReadableFile(atPath: $0.path) } ?? false
        guard systemOK || MekkioSoundPlugin.clip(kind) != nil else {
            call.reject("unknown kind")
            return
        }
        DispatchQueue.main.async {
            let session = AVAudioSession.sharedInstance()
            do {
                if !self.longPlayback {
                    try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
                    try session.setActive(true)
                }
                let player: AVAudioPlayer
                if systemOK, let url = systemFile {
                    player = try AVAudioPlayer(contentsOf: url)
                } else if let data = MekkioSoundPlugin.clip(kind) {
                    player = try AVAudioPlayer(data: data, fileTypeHint: AVFileType.wav.rawValue)
                } else {
                    call.reject("no sound")
                    return
                }
                player.delegate = self
                player.volume = 1.0
                self.players.append(player)
                if player.play() {
                    call.resolve()
                } else {
                    self.players.removeAll { $0 === player }
                    call.reject("play failed")
                }
            } catch {
                call.reject("audio session: \(error.localizedDescription)")
            }
        }
    }

    public func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        players.removeAll { $0 === player }
        if players.isEmpty && !longPlayback {
            // back to the plain ambient session so the rest of the app behaves as before
            let session = AVAudioSession.sharedInstance()
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            try? session.setCategory(.ambient, mode: .default, options: [])
        }
    }

    // MARK: - Clips (same notes as the Web Audio versions in index.html)

    private struct Note {
        let freq: Double
        let start: Double
        let dur: Double
        let vol: Double
        let triangle: Bool
    }

    private static func notes(for kind: String) -> [Note]? {
        func bell(_ f: Double, _ t: Double, _ v: Double) -> [Note] {
            [Note(freq: f, start: t, dur: 0.7, vol: v, triangle: false),
             Note(freq: f * 2.76, start: t, dur: 0.35, vol: v * 0.25, triangle: false)]
        }
        switch kind {
        case "done":
            return [Note(freq: 880, start: 0, dur: 0.16, vol: 0.10, triangle: false),
                    Note(freq: 1318.5, start: 0.09, dur: 0.26, vol: 0.10, triangle: false)]
        case "rest":
            return bell(784, 0, 0.10) + bell(1046.5, 0.22, 0.10)
        case "record":
            return [Note(freq: 659.3, start: 0, dur: 0.14, vol: 0.10, triangle: false),
                    Note(freq: 880, start: 0.09, dur: 0.14, vol: 0.10, triangle: false),
                    Note(freq: 1318.5, start: 0.18, dur: 0.4, vol: 0.11, triangle: false)]
        case "warning":
            return [Note(freq: 330, start: 0, dur: 0.2, vol: 0.10, triangle: true)]
        default:
            return nil
        }
    }

    /// Renders the notes into a 16-bit mono WAV in memory. Envelope as in the web
    /// version: 6 ms exponential attack to `vol`, exponential decay to silence.
    /// The overall gain is raised so the clip is clearly audible on a silent phone.
    private static func clip(_ kind: String) -> Data? {
        guard let list = notes(for: kind) else { return nil }
        let rate = 44100.0
        let gain = 3.0
        let total = list.map { $0.start + $0.dur + 0.02 }.max() ?? 0.3
        let count = Int(total * rate)
        var mix = [Double](repeating: 0, count: count)
        for n in list {
            let from = Int(n.start * rate)
            let len = Int(n.dur * rate)
            for i in 0..<len where from + i < count {
                let t = Double(i) / rate
                let env: Double
                if t < 0.006 {
                    env = 0.0001 * pow(n.vol / 0.0001, t / 0.006)
                } else {
                    env = n.vol * pow(0.0001 / n.vol, (t - 0.006) / max(n.dur - 0.006, 0.001))
                }
                let phase = 2 * Double.pi * n.freq * t
                let wave = n.triangle ? (2 / Double.pi) * asin(sin(phase)) : sin(phase)
                mix[from + i] += wave * env * gain
            }
        }
        var pcm = Data(capacity: count * 2)
        for v in mix {
            let s = Int16(max(-1, min(1, v)) * Double(Int16.max))
            withUnsafeBytes(of: s.littleEndian) { pcm.append(contentsOf: $0) }
        }
        func le32(_ x: UInt32) -> [UInt8] { withUnsafeBytes(of: x.littleEndian) { Array($0) } }
        func le16(_ x: UInt16) -> [UInt8] { withUnsafeBytes(of: x.littleEndian) { Array($0) } }
        var wav = Data()
        wav.append(contentsOf: Array("RIFF".utf8)); wav.append(contentsOf: le32(UInt32(36 + pcm.count)))
        wav.append(contentsOf: Array("WAVEfmt ".utf8)); wav.append(contentsOf: le32(16))
        wav.append(contentsOf: le16(1)); wav.append(contentsOf: le16(1))
        wav.append(contentsOf: le32(UInt32(rate))); wav.append(contentsOf: le32(UInt32(rate) * 2))
        wav.append(contentsOf: le16(2)); wav.append(contentsOf: le16(16))
        wav.append(contentsOf: Array("data".utf8)); wav.append(contentsOf: le32(UInt32(pcm.count)))
        wav.append(pcm)
        return wav
    }
}
