import SwiftUI

struct ContentView: View {
    @State private var host: String = ""
    @State private var portText: String = "5000"
    @State private var bitrateMbps: Double = 6.0
    @State private var fps: Int = 60
    @State private var maxDimension: Int = 1280
    @State private var statusMessage: String = "Nhap IP may tinh, bam Luu, sau do bam nut Ghi man hinh."

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("KET NOI MAY TINH (PC)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.cyan)

                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("IP May tinh")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                TextField("192.168.1.10", text: $host)
                                    .keyboardType(.numbersAndPunctuation)
                                    .textFieldStyle(.roundedBorder)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Port")
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                                TextField("5000", text: $portText)
                                    .keyboardType(.numberPad)
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 85)
                            }
                        }
                    }
                    .padding()
                    .background(Color(white: 0.12))
                    .cornerRadius(14)

                    VStack(alignment: .leading, spacing: 14) {
                        Text("CAU HINH HINH ANH")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.cyan)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Do phan giai toi da")
                                .font(.subheadline)
                            Picker("Do phan giai", selection: $maxDimension) {
                                Text("720p (Nhe)").tag(1280)
                                Text("900p (Can bang)").tag(1600)
                                Text("1080p (Net)").tag(1920)
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Toc do khung hinh (FPS)")
                                .font(.subheadline)
                            Picker("FPS", selection: $fps) {
                                Text("30 FPS").tag(30)
                                Text("60 FPS").tag(60)
                            }
                            .pickerStyle(.segmented)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Bitrate")
                                    .font(.subheadline)
                                Spacer()
                                Text(String(format: "%.1f Mbps", bitrateMbps))
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.cyan)
                            }
                            Slider(value: $bitrateMbps, in: 2.0...12.0, step: 0.5)
                                .accentColor(.cyan)
                        }
                    }
                    .padding()
                    .background(Color(white: 0.12))
                    .cornerRadius(14)

                    Button(action: saveSettings) {
                        Text("Luu cau hinh")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(Color.cyan)
                            .foregroundColor(.black)
                            .cornerRadius(12)
                    }

                    VStack(spacing: 10) {
                        Text("BAM DE BAT / TAT CHIEU MAN HINH")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.gray)

                        ZStack {
                            Circle()
                                .fill(Color.red.opacity(0.22))
                                .frame(width: 82, height: 82)
                            Circle()
                                .stroke(Color.red, lineWidth: 2)
                                .frame(width: 82, height: 82)
                            BroadcastPickerView()
                                .frame(width: 60, height: 60)
                        }
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color(white: 0.12))
                    .cornerRadius(14)

                    Text(statusMessage)
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("MirrorX")
            .onAppear(perform: loadSettings)
        }
    }

    private func loadSettings() {
        let cfg = StreamConfig.load()
        host = cfg.host
        portText = String(cfg.port)
        bitrateMbps = cfg.bitrateMbps
        fps = cfg.fps
        maxDimension = cfg.maxDimension
    }

    private func saveSettings() {
        let port = Int(portText) ?? 5000
        let cfg = StreamConfig(
            host: host,
            port: port,
            bitrateMbps: bitrateMbps,
            fps: fps,
            maxDimension: maxDimension
        )
        cfg.save()
        statusMessage = "Da luu: \(cfg.host):\(cfg.port) | \(cfg.maxDimension)px | \(cfg.fps)fps | \(String(format: "%.1f", cfg.bitrateMbps)) Mbps"
    }
}
