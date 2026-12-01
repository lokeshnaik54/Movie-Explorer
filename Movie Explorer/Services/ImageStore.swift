//
//  ImageStore.swift
//  Movie Explorer
//
//  Put in: Services/
//

import UIKit
actor ImageStore {

    static let shared = ImageStore()

    private let memory = NSCache<NSString, UIImage>()
    private var downloads: [String: Task<Data?, Never>] = [:]
    private let cacheFolder = ImageStore.makeFolder(in: .cachesDirectory, name: "Posters")
    private let savedFolder = ImageStore.makeFolder(in: .applicationSupportDirectory, name: "SavedPosters")

    private init() { }

    func image(for posterPath: String) async -> UIImage? {
        if let image = memory.object(forKey: posterPath as NSString) {
            return image
        }

        guard let data = await data(for: posterPath),
              let image = UIImage(data: data)
        else { return nil }

        memory.setObject(image, forKey: posterPath as NSString)
        return image
    }
    func savePermanently(_ posterPath: String) async {
        let destination = fileURL(for: posterPath, in: savedFolder)
        guard !FileManager.default.fileExists(atPath: destination.path) else { return }

        guard let data = await data(for: posterPath) else { return }
        try? data.write(to: destination, options: .atomic)
    }

    private func data(for posterPath: String) async -> Data? {
   
        for folder in [savedFolder, cacheFolder] {
            if let data = try? Data(contentsOf: fileURL(for: posterPath, in: folder)) {
                return data
            }
        }
        if let running = downloads[posterPath] {
            return await running.value
        }
        let task = Task<Data?, Never> {
            guard let url = URL(string: Networking.imageBaseURL + posterPath),
                  let (data, response) = try? await URLSession.shared.data(from: url),
                  (response as? HTTPURLResponse)?.statusCode == 200,
                  UIImage(data: data) != nil
            else { return nil }
            return data
        }

        downloads[posterPath] = task
        let data = await task.value
        downloads[posterPath] = nil

        if let data {
            try? data.write(to: fileURL(for: posterPath, in: cacheFolder), options: .atomic)
        }
        return data
    }

    private func fileURL(for posterPath: String, in folder: URL) -> URL {
 
        folder.appendingPathComponent((posterPath as NSString).lastPathComponent)
    }

    private static func makeFolder(in directory: FileManager.SearchPathDirectory,
                                   name: String) -> URL {
        let base = FileManager.default.urls(for: directory, in: .userDomainMask)[0]
        let folder = base.appendingPathComponent(name, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }
}
