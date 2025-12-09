//
//  TokenResponse.swift
//  Example
//
//  Created by Yahia  El-Dow on 05/10/2025.
//

import Foundation

// MARK: - API Models
struct TokenResponse: Decodable {
    let data: TokenData
}

struct TokenData: Decodable {
    let accessToken: String
    let sessionId: String
}

// MARK: - API Call
func generateToken(completion: @escaping (Result<String, Error>) -> Void) {
    guard let url = URL(string: "https://shoppinggate.alm6ar.com/api/v1/tenant/auth/generate-token") else {
        return
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.addValue("application/json", forHTTPHeaderField: "Content-Type")
    request.addValue("mobile", forHTTPHeaderField: "platform")
    request.addValue("shoppingate", forHTTPHeaderField: "x-brand")
    request.addValue("PUB_X9pL3kA7dVf2bS8qRt6nW0hJm5Zy4cQe1oUu7iKp3wXv9sL", forHTTPHeaderField: "x-key")
    request.addValue("SEC_Gh7Qk9W2pVt8jLrX0zYd3BnFm4CwAs1Hv6Ru5XeTi2MoNyPb", forHTTPHeaderField: "x-secret")
    
    let body: [String: Any] = ["userId": "23333v3"]
    request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: [])
    
    let task = URLSession.shared.dataTask(with: request) { data, response, error in
        if let error = error {
            completion(.failure(error))
            return
        }
        
        guard let data = data else {
            completion(.failure(NSError(domain: "No data", code: -1)))
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode(TokenResponse.self, from: data)
            let token = decoded.data.accessToken
            completion(.success(token))
        } catch {
            completion(.failure(error))
        }
    }
    
    task.resume()
}
