//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import Foundation

struct Contact: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var countryName: String
    var countryCode: String
    var cityName: String
    var phoneCode: String?
    var timeZoneIdentifier: String
    var note: String?
    var isFavorite: Bool
    var widgetOrder: Int?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        countryName: String,
        countryCode: String,
        cityName: String,
        phoneCode: String? = nil,
        timeZoneIdentifier: String,
        note: String? = nil,
        isFavorite: Bool,
        widgetOrder: Int? = nil,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.name = name
        self.countryName = countryName
        self.countryCode = countryCode
        self.cityName = cityName
        self.phoneCode = phoneCode
        self.timeZoneIdentifier = timeZoneIdentifier
        self.note = note
        self.isFavorite = isFavorite
        self.widgetOrder = widgetOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let createdAt = (try? container.decode(Date.self, forKey: .createdAt)) ?? Date()

        id = (try? container.decode(UUID.self, forKey: .id)) ?? UUID()
        name = (try? container.decode(String.self, forKey: .name)) ?? "Unknown"
        countryName = (try? container.decode(String.self, forKey: .countryName)) ?? "Unknown"
        countryCode = (try? container.decode(String.self, forKey: .countryCode)) ?? ""
        cityName = (try? container.decode(String.self, forKey: .cityName)) ?? ""
        phoneCode = try? container.decodeIfPresent(String.self, forKey: .phoneCode)
        timeZoneIdentifier = (try? container.decode(String.self, forKey: .timeZoneIdentifier)) ?? TimeZone.current.identifier
        note = try? container.decodeIfPresent(String.self, forKey: .note)
        isFavorite = (try? container.decode(Bool.self, forKey: .isFavorite)) ?? false
        widgetOrder = try? container.decodeIfPresent(Int.self, forKey: .widgetOrder)
        self.createdAt = createdAt
        updatedAt = (try? container.decode(Date.self, forKey: .updatedAt)) ?? createdAt
    }

    static let sample = Contact(
        id: UUID(uuidString: "A7C3C21E-D1C2-4F87-B986-AD74C7C1D04A") ?? UUID(),
        name: "Mr. Kurt",
        countryName: "Germany",
        countryCode: "DE",
        cityName: "Berlin",
        phoneCode: "+49",
        timeZoneIdentifier: "Europe/Berlin",
        note: "Sample contact for previews.",
        isFavorite: true,
        widgetOrder: 0,
        createdAt: Date(timeIntervalSince1970: 0),
        updatedAt: Date(timeIntervalSince1970: 0)
    )
}
