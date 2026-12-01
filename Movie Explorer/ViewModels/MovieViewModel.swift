//
//  HomeModelView.swift
//  Movie Explorer
//
//  Created by Gopal Kumar on 17/11/26.
//


import Foundation

@MainActor
class MovieViewModel: ObservableObject {

    @Published var movies: [Movie] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var isOffline = false
    @Published var searchResults: [Movie] = []
    @Published var isSearching = false
    @Published var isSearchingMore = false

    @Published var errorMessage: String?

    private var currentPage = 0
    private var totalPages = 1
    private var searchPage = 0
    private var searchTotalPages = 1
    private var activeSearchQuery = ""
    private let maxPage = 500


    func fetchMovies() async {
        guard currentPage == 0, !isLoading else { return }

       
        if movies.isEmpty {
            movies = MovieCache.load()
        }

        isLoading = movies.isEmpty
        await loadPopularPage(1)
        isLoading = false
    }

    func loadMoreIfNeeded(current movie: Movie) async {
        guard let last = movies.last, last.id == movie.id else { return }
        guard !isLoading, !isLoadingMore,
              currentPage > 0,
              currentPage < min(totalPages, maxPage) else { return }
        isLoadingMore = true
        await loadPopularPage(currentPage + 1)
        isLoadingMore = false
    }

    func retry() async {
        if currentPage == 0 {
            await fetchMovies()
        } else if !isLoadingMore {
            isLoadingMore = true
            await loadPopularPage(currentPage + 1)
            isLoadingMore = false
        }
    }

    private func loadPopularPage(_ page: Int) async {
        do {
            let response = try await APIService.shared.fetchPopularMovies(page: page)
            currentPage = response.page
            totalPages = response.totalPages
            isOffline = false
            let base = page == 1 ? [] : movies
            let existing = Set(base.map(\.id))
            movies = base + response.results.filter { !existing.contains($0.id) }
            MovieCache.save(movies)
        } catch {
            if isCancellation(error) { return }
            isOffline = isNetworkError(error)
            if isOffline && !movies.isEmpty { return }
            errorMessage = error.localizedDescription
        }
    }


    func search(query: String) async {
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        activeSearchQuery = text
        searchResults = []
        searchPage = 0
        searchTotalPages = 1
        isSearchingMore = false

        isSearching = true
        await loadSearchPage(1, for: text)
        if activeSearchQuery == text { isSearching = false }
    }

    func loadMoreSearchIfNeeded(current movie: Movie) async {
        guard let last = searchResults.last, last.id == movie.id else { return }
        guard !isSearching, !isSearchingMore,
              searchPage > 0,
              searchPage < min(searchTotalPages, maxPage) else { return }

        let text = activeSearchQuery
        isSearchingMore = true
        await loadSearchPage(searchPage + 1, for: text)
        if activeSearchQuery == text { isSearchingMore = false }
    }

    private func loadSearchPage(_ page: Int, for text: String) async {
        do {
            let response = try await APIService.shared.searchMovies(query: text, page: page)
            guard text == activeSearchQuery else { return }
            searchPage = response.page
            searchTotalPages = response.totalPages
            isOffline = false
            let existing = Set(searchResults.map(\.id))
            searchResults += response.results.filter { !existing.contains($0.id) }
        } catch {
            if isCancellation(error) { return }
            guard text == activeSearchQuery else { return }
            isOffline = isNetworkError(error)

    
            if isOffline && page == 1 {
                searchResults = MovieCache.load().filter {
                    $0.title.localizedCaseInsensitiveContains(text)
                }
                if !searchResults.isEmpty { return }
            }
            errorMessage = error.localizedDescription
        }
    }


    private func isCancellation(_ error: Error) -> Bool {
        error is CancellationError || (error as? URLError)?.code == .cancelled
    }

    private func isNetworkError(_ error: Error) -> Bool {
        guard let code = (error as? URLError)?.code else { return false }
        let offlineCodes: [URLError.Code] = [
            .notConnectedToInternet, .networkConnectionLost, .timedOut,
            .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed,
            .dataNotAllowed, .internationalRoamingOff
        ]
        return offlineCodes.contains(code)
    }
}
