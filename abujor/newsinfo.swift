import Combine
import Foundation

//
//  newsinfo.swift
//  JSONParsing
//
//  Created by kaniz fatema on 28/11/24.
//

// Represents a single article
struct Article: Codable, Identifiable {
    var id: String { url }
    let source: Source
    let author: String?
    let title: String
    let description: String?
    let url: String
    let urlToImage: String?
    let publishedAt: String
}

// Represents the article's source
struct Source: Codable {
    let id: String?
    let name: String
}

// Represents the API response
struct NewsResponse: Codable {
    let totalResults: Int
    let status: String
    var articles: [Article]
}

struct NewsAPIError: Codable { let status: String; let code: String?; let message: String }

import Foundation

class ArticleViewModel: ObservableObject {
    @Published var articles: [Article] = [] // Observable array of articles
    @Published var isLoading: Bool = false // Loading indicator
    @Published var errorMessage: String? = nil // Error messages

    private let apiKey = "ac8291b468a847d2baeb7c3a99530ac7" // Replace with your News API key

    private func buildURL() -> URL? {
        var components = URLComponents(string: "https://newsapi.org/v2/everything")

        // Compute a 7-day window up to today in UTC
        let calendar = Calendar(identifier: .iso8601)
        let now = Date()
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: now) ?? now
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime]

        let queryItems: [URLQueryItem] = [
            URLQueryItem(name: "q", value: "tesla"),
            URLQueryItem(name: "from", value: isoFormatter.string(from: sevenDaysAgo)),
            URLQueryItem(name: "to", value: isoFormatter.string(from: now)),
            URLQueryItem(name: "sortBy", value: "publishedAt"),
            URLQueryItem(name: "language", value: "en"),
            URLQueryItem(name: "pageSize", value: "50"),
            URLQueryItem(name: "apiKey", value: apiKey)
        ]
        components?.queryItems = queryItems
        return components?.url
    }

    /// Fetch articles from News API
    func fetchArticles() {
        guard let url = buildURL() else {
            self.errorMessage = "Failed to build API URL."
            return
        }

        self.isLoading = true
        self.errorMessage = nil

        URLSession.shared.dataTask(with: url) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false

                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    // Try to decode NewsAPI error body for a helpful message
                    if let data = data, let apiError = try? JSONDecoder().decode(NewsAPIError.self, from: data) {
                        self.errorMessage = "API error (\(http.statusCode)): \(apiError.message)"
                    } else {
                        self.errorMessage = "HTTP error: \(http.statusCode)"
                    }
                    return
                }

                if let error = error {
                    self.errorMessage = "Failed to fetch articles: \(error.localizedDescription)"
                    return
                }

                guard let data = data else {
                    self.errorMessage = "No data received from the server."
                    return
                }

                do {
                    // Decode the JSON response into NewsResponse
                    let decodedResponse = try JSONDecoder().decode(NewsResponse.self, from: data)
                    if decodedResponse.status.lowercased() == "ok" {
                        self.articles = decodedResponse.articles
                    } else if let apiError = try? JSONDecoder().decode(NewsAPIError.self, from: data) {
                        self.errorMessage = apiError.message
                    } else {
                        self.errorMessage = "Unexpected API response."
                    }
                } catch {
                    print("Failed to Decode articles: \(error)")
                    if let jsonString = String(data: data, encoding: .utf8) {
                        print("received JSON: \(jsonString)")
                    }
                    self.errorMessage = "Failed to decode articles: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
}
