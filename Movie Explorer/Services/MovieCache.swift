//
//  MovieCache.swift
//  Movie Explorer
//
//  Put in: Services/
//

import Foundation

enum MovieCache {

    private static var fileURL: URL {
        let folder = FileManager.default.urls(for: .applicationSupportDirectory,
                                              in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("popular_movies.json")
    }

    static func save(_ movies: [Movie]) {
        guard let data = try? JSONEncoder().encode(movies) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    static func load() -> [Movie] {
        guard let data = try? Data(contentsOf: fileURL),
              let movies = try? JSONDecoder().decode([Movie].self, from: data)
        else { return [] }
        return movies
    }
}
