//
//  User.swift
//  Renewly
//

import Foundation

struct User: Codable, Equatable {
    let id: String
    let email: String
    let token: String
}
