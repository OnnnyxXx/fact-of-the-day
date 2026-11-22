//
//  WikiOnThisDayResponse.swift
//  factOfTheDay
//
//  Created by ivan on 22.11.2026.
//

import Foundation

struct WikiOnThisDayResponse: Decodable {
    let events: [WikiEvent]?
}

struct WikiEvent: Decodable {
    let year: Int?
    let text: String?
}
