//
//  OfflineBanner.swift
//  Movie Explorer
//


import SwiftUI

struct OfflineBanner: View {

    let retry: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "wifi.slash")

            Text("You're offline. Showing saved movies.")
                .font(.footnote.weight(.semibold))

            Spacer()

            Button("Retry", action: retry)
                .font(.footnote.bold())
        }
        .foregroundStyle(.orange)
        .padding(12)
        .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
    }
}
