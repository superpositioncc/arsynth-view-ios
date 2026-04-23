//
//  RecordButton.swift
//  arsynth-view-ios
//
//  Simple tap-to-record button styled like iOS Camera app.
//

import SwiftUI

struct RecordButton: View {
    var onTap: () -> Void

    @State private var isPressed = false

    private let buttonSize: CGFloat = 72
    private let innerCircleSize: CGFloat = 54

    var body: some View {
        Button(action: {
            onTap()
        }) {
            ZStack {
                // Outer white ring
                Circle()
                    .stroke(SwiftUI.Color.white, lineWidth: 4)
                    .frame(width: buttonSize, height: buttonSize)
                    .shadow(color: SwiftUI.Color.black.opacity(0.3), radius: 4, y: 2)

                // Inner red circle
                Circle()
                    .fill(SwiftUI.Color.red)
                    .frame(width: innerCircleSize, height: innerCircleSize)
            }
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
        }
        .buttonStyle(RecordButtonStyle(isPressed: $isPressed))
    }
}

struct RecordButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { newValue in
                isPressed = newValue
            }
    }
}

#Preview {
    ZStack {
        Rectangle()
            .fill(SwiftUI.Color(UIColor.systemBackground))
            .ignoresSafeArea()

        VStack {
            Spacer()
            RecordButton(onTap: { print("Tapped") })
                .padding(.bottom, 40)
        }
    }
}
