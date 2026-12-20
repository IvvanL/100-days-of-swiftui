//
//  Location.swift
//  Day70
//
//  Created by Ivan Lara on 12/19/26.
//

import Foundation

struct Location: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var description: String
    var latitude: Double
    var longitude: Double
}
