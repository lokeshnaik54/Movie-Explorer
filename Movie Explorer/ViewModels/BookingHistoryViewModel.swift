//
//  BookingHistoryViewModel.swift
//  Movie Explorer
//
//  Created by Gopal Kumar on 17/11/26.
//

import Foundation
class BookingHistoryViewModel: ObservableObject {

    @Published var bookings: [BookingRecord] = [] {
        didSet { save() }
    }

    private var userID: UUID?


    private var key: String? {
        userID.map { "SavedBookings_\($0.uuidString)" }
    }

   
    func switchUser(to id: UUID?) {
        userID = nil
        bookings = []

        userID = id
        load()
        bookings.forEach(keepPoster)
    }

    func add(_ booking: BookingRecord) {
        bookings.insert(booking, at: 0)   
        keepPoster(booking)
    }

    private func keepPoster(_ booking: BookingRecord) {
        guard let path = booking.posterPath else { return }
        Task { await ImageStore.shared.savePermanently(path) }
    }

    private func save() {
        guard let key,
              let data = try? JSONEncoder().encode(bookings) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    private func load() {
        guard let key,
              let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([BookingRecord].self, from: data)
        else { return }
        bookings = saved
    }
}
