import SwiftUI
import ReplayKit

struct BroadcastPickerView: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 64, height: 64))
        if let bundleID = Bundle.main.bundleIdentifier {
            picker.preferredExtension = "\(bundleID).broadcast"
        }
        picker.showsMicrophoneButton = false

        for subview in picker.subviews {
            if let button = subview as? UIButton {
                button.imageView?.tintColor = .white
            }
        }
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}
