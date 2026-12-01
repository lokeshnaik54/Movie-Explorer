//
//  CachedPosterImage.swift
//  Movie Explorer
//

import SwiftUI
struct CachedPosterImage: View {

    let posterPath: String?
    var contentMode: ContentMode = .fill

    @State private var image: UIImage?
    @State private var isLoading = true

    var body: some View {
        Color.clear
            .overlay {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                } else {
                    ZStack {
                        Color.gray.opacity(0.2)

                        if isLoading {
                            ProgressView()
                        } else {
                            Image(systemName: "film")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .clipped()
            .contentShape(Rectangle())
        .task(id: posterPath) {
            image = nil
            isLoading = true

            if let posterPath {
                image = await ImageStore.shared.image(for: posterPath)
            }
            isLoading = false
        }
    }
}
