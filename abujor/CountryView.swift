//
//  CountryView.swift
//  JSONParsing
//

import SwiftUI

// MARK: - Country List View

struct CountryListView: View {
    private let countries: [Country] = Country.allCountries

    var body: some View {
        NavigationView {
            List(countries) { country in
                NavigationLink(destination: CountryDetailView(country: country)) {
                    CountryRowView(country: country)
                }
            }
            .listStyle(PlainListStyle())
            .navigationTitle("Countries")
        }
    }
}

// MARK: - Country Row View

struct CountryRowView: View {
    let country: Country

    var body: some View {
        HStack(spacing: 16) {
            Text(country.flag)
                .font(.largeTitle)

            Text(country.name)
                .font(.headline)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Country Detail View

struct CountryDetailView: View {
    let country: Country

    var body: some View {
        VStack(spacing: 24) {
            Text(country.flag)
                .font(.system(size: 120))
                .padding(.top, 40)

            Text(country.name)
                .font(.largeTitle)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
        .navigationTitle(country.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
