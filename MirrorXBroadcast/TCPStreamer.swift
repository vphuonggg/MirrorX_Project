import Foundation
import Network

final class TCPStreamer {
    private var connection: NWConnection?
    private let queue = DispatchQueue(label: "com.mirrorx.tcp", qos: .userInteractive)
    private let lock = NSLock()
    private var pendingSends = 0
    private var isReady = false

    func start(host: String, port: Int) {
        guard let nwPort = NWEndpoint.Port(rawValue: UInt16(max(1, min(65535, port)))) else { return }

        let tcpOptions = NWProtocolTCP.Options()
        tcpOptions.noDelay = true
        tcpOptions.connectionTimeout = 5

        let params = NWParameters(tls: nil, tcp: tcpOptions)
        let conn = NWConnection(host: NWEndpoint.Host(host), port: nwPort, using: params)

        conn.stateUpdateHandler = { [weak self] state in
            guard let self = self else { return }
            self.lock.lock()
            switch state {
            case .ready:
                self.isReady = true
            case .failed, .cancelled:
                self.isReady = false
            default:
                break
            }
            self.lock.unlock()
        }

        self.connection = conn
        conn.start(queue: queue)
    }

    func send(_ data: Data) {
        lock.lock()
        guard isReady, let conn = connection else {
            lock.unlock()
            return
        }
        if pendingSends >= 4 {
            // Drop frame under congestion to protect 50MB extension RAM limit
            lock.unlock()
            return
        }
        pendingSends += 1
        lock.unlock()

        conn.send(content: data, completion: .contentProcessed { [weak self] _ in
            guard let self = self else { return }
            self.lock.lock()
            self.pendingSends = max(0, self.pendingSends - 1)
            self.lock.unlock()
        })
    }

    func stop() {
        lock.lock()
        isReady = false
        pendingSends = 0
        let conn = connection
        connection = nil
        lock.unlock()
        conn?.cancel()
    }
}
