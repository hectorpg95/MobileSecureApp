//
//  APIService.swift
//  MobileSecureApp
//
//  Created by Héctor Pérez García on 30/08/26.
//

import Foundation

class APIService {
    static let shared = APIService()
    
    nonisolated func fetchUsers(completion: @escaping (Result<[User], Error>) -> Void) {
        guard let url = URL(string: "https://reqres.in/api/users?page=1") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else { return }
            do {
                let decodedResponse = try JSONDecoder().decode(UserResponse.self, from: data)
                completion(.success(decodedResponse.data ?? []))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    nonisolated func registerLog(name: String, job: String, completion: @escaping (Result<CreateUserResponse, Error>) -> Void) {
        guard let url = URL(string: "https://reqres.in/api/users") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["name": name, "job": job]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else { return }
            do {
                let decodedResponse = try JSONDecoder().decode(CreateUserResponse.self, from: data)
                completion(.success(decodedResponse))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
