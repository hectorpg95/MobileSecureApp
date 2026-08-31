//
//  Models.swift
//  MobileSecureApp
//
//  Created by Héctor Pérez García on 30/08/26.
//
import Foundation

struct UserResponse: Codable, Sendable {
    let page: Int?
    let data: [User]?
}

struct User: Codable, Sendable {
    let id: Int
    let email: String
    let first_name: String
    let last_name: String
    let avatar: String
}

struct CreateUserResponse: Codable, Sendable {
    let id: String?
    let name: String?
    let job: String?
    let createdAt: String?
}

struct SecurityLog {
    let id: String
    let operatorID: String
    let deviceModel: String
    let osVersion: String
    let timestamp: String
    let latitude: Double
    let longitude: Double
}
