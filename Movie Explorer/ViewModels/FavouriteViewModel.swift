import SwiftUI

class FavoriteViewModel: ObservableObject {

    @Published var favoriteMovies: [Movie] = [] {
        didSet {
            saveFavorites()
        }
    }

    private var userID: UUID?

    /// Each user gets a separate storage key
    private var favoritesKey: String? {
        userID.map { "SavedFavoriteMovies_\($0.uuidString)" }
    }
    func switchUser(to id: UUID?) {
        userID = nil               // stops saving while the list is cleared
        favoriteMovies = []

        userID = id
        loadFavorites()
        favoriteMovies.forEach(keepPoster)
    }


    func toggleFavorite(movie: Movie) {

        if isFavorite(movie: movie) {

            favoriteMovies.removeAll {
                $0.id == movie.id
            }

        } else {

            favoriteMovies.append(movie)
            keepPoster(movie)
        }
    }



    func isFavorite(movie: Movie) -> Bool {

        favoriteMovies.contains {
            $0.id == movie.id
        }
    }



    private func keepPoster(_ movie: Movie) {
        guard let path = movie.posterPath else { return }
        Task { await ImageStore.shared.savePermanently(path) }
    }


    private func saveFavorites() {

        guard let favoritesKey else { return }

        do {

            let data = try JSONEncoder().encode(favoriteMovies)

            UserDefaults.standard.set(data, forKey: favoritesKey)

        } catch {

            print("Error saving favorites: \(error.localizedDescription)")
        }
    }


    private func loadFavorites() {

        guard let favoritesKey,
              let data = UserDefaults.standard.data(forKey: favoritesKey) else {
            return
        }

        do {

            favoriteMovies = try JSONDecoder().decode(
                [Movie].self,
                from: data
            )

        } catch {

            print("Error loading favorites: \(error.localizedDescription)")
        }
    }
}
