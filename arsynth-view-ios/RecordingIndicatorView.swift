//
//  RecordingIndicatorView.swift
//  arsynth-view-ios
//
//  Recording indicator with blinking red dot and timer.
//

import SwiftUI

struct RecordingIndicatorView: View {
    let seconds: Int
    @State private var isBlinking = false

    var body: some View {
        HStack(spacing: 8) {
            // Blinking red dot
            Circle()
                .fill(SwiftUI.Color.red)
                .frame(width: 10, height: 10)
                .opacity(isBlinking ? 0.3 : 1.0)

            // Timer
            Text(formattedTime)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                isBlinking = true
            }
        }
    }

    private var formattedTime: String {
        let minutes = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}

#Preview {
    ZStack {
        Rectangle()
            .fill(SwiftUI.Color(UIColor.systemBackground))
            .ignoresSafeArea()

        RecordingIndicatorView(seconds: 125)
    }
}
