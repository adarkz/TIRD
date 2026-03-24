//
//  CompleteStepView.swift
//  TIRD
//
//  Completion screen for onboarding.
//

import SwiftUI

struct CompleteStepView: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()

            // Success animation
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.2))
                    .frame(width: 120, height: 120)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.green)
            }

            // Title
            Text("You're All Set!")
                .font(.largeTitle)
                .fontWeight(.bold)

            // Message
            VStack(spacing: 12) {
                Text("TIRD is now protecting your attention.")
                    .font(.body)
                    .multilineTextAlignment(.center)

                Text("Next time you open a blocked app, you'll see your alternatives list.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)

            Spacer()

            // Footer
            Text("Take control of your time")
                .font(.callout)
                .foregroundStyle(.secondary)
                .padding(.bottom)
        }
    }
}

#Preview {
    CompleteStepView()
}
