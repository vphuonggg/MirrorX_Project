import Foundation

struct StreamConfig {
    static let appGroupID = "group.com.mirrorx.app"

    private static let hostKey = "mirrorx_host"
    private static let portKey = "mirrorx_port"
    private static let bitrateKey = "mirrorx_bitrate_mbps"
    private static let fpsKey = "mirrorx_fps"
    private static let maxDimKey = "mirrorx_max_dim"

    var host: String
    var port: Int
    var bitrateMbps: Double
    var fps: Int
    var maxDimension: Int

    static var sharedDefaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? UserDefaults.standard
    }

    static func load() -> StreamConfig {
        let defaults = sharedDefaults
        let host = defaults.string(forKey: hostKey) ?? "192.168.1.10"
        let port = defaults.integer(forKey: portKey)
        let bitrate = defaults.double(forKey: bitrateKey)
        let fps = defaults.integer(forKey: fpsKey)
        let maxDim = defaults.integer(forKey: maxDimKey)

        return StreamConfig(
            host: host.isEmpty ? "192.168.1.10" : host,
            port: port > 0 ? port : 5000,
            bitrateMbps: bitrate > 0 ? bitrate : 6.0,
            fps: (fps == 30 || fps == 60) ? fps : 60,
            maxDimension: maxDim >= 480 ? maxDim : 1280
        )
    }

    func save() {
        let defaults = Self.sharedDefaults
        defaults.set(host.trimmingCharacters(in: .whitespacesAndNewlines), forKey: Self.hostKey)
        defaults.set(port, forKey: Self.portKey)
        defaults.set(bitrateMbps, forKey: Self.bitrateKey)
        defaults.set(fps, forKey: Self.fpsKey)
        defaults.set(maxDimension, forKey: Self.maxDimKey)
        defaults.synchronize()
    }
}
