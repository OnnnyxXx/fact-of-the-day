import Foundation

final class NetworkManager {
    private let urlString = "https://gateway.pipeworx.io/v1/tools/onthisday_get_events"

    func request(body: FactRequest) async throws -> FactResponse {
        guard let url = URL(string: urlString) else { throw URLError(.badURL) }
        
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: req)
        print("RAW:", String(data: data, encoding: .utf8) ?? "nil")
        return try JSONDecoder().decode(FactResponse.self, from: data)
    }
    
    func fetchWikiEvents(month: Int, day: Int) async throws -> [FactEvent] {
        let formattedMonth = String(format: "%02d", month)
        let formattedDay = String(format: "%02d", day)
        // TODO: add more lang
        let urlString = "https://api.wikimedia.org/feed/v1/wikipedia/ru/onthisday/events/\(formattedMonth)/\(formattedDay)"
        
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        // Wikimedia требует этот заголовок
        request.setValue("HistoryApp/1.0 (contact@example.com)", forHTTPHeaderField: "Api-User-Agent")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }
        
        let wikiResponse = try JSONDecoder().decode(WikiOnThisDayResponse.self, from: data)
        
        let mappedEvents = (wikiResponse.events ?? []).map { wikiEvent in
            FactEvent(
                year: wikiEvent.year.map { String($0) }, // Int -> String
                description: wikiEvent.text,              // text -> description
                wikipedia: nil                            // У Вики ссылки приходят иначе, пока оставим nil
            )
        }
        
        return mappedEvents
    }
}
