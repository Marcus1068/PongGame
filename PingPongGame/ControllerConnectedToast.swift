// ControllerConnectedToast.swift
//
// Capsule message that slides in from the top when a game controller
// connects, then disappears by itself.

import SwiftUI

/// Shows which controller was recognized.
struct ControllerConnectedToast: View {
    let notice: ControllerNotice

    var body: some View {
        Label {
            Text(.controllerConnected(notice.name))
        } icon: {
            Image(systemName: "gamecontroller.fill")
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                )
        }
        .font(.headline)
        .foregroundStyle(.white)
        .padding(.horizontal, 22)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: .capsule)
        .overlay {
            Capsule().strokeBorder(.white.opacity(0.2), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.35), radius: 16, y: 6)
    }
}

#Preview {
    ControllerConnectedToast(notice: ControllerNotice(id: 1, name: "DualSense Wireless Controller"))
        .padding()
        .background(.black)
}
