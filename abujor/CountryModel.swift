//
//  CountryModel.swift
//  JSONParsing
//

import Foundation

struct Country: Codable, Identifiable {
    var id: String { name }
    let name: String
    let flag: String

    /// Load all countries from the bundled JSON file
    static let allCountries: [Country] = Bundle.main.decode(file: "countries.json")
}
