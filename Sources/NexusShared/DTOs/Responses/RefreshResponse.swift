//
//  RefreshResponse.swift
//  NexusShared
//
//  Created by Victor Munera on 09/12/2026.
//

import Foundation

/// Respuesta al renovar el access token
public struct RefreshResponse: Sendable, Codable, Hashable {
    /// Nuevo access token JWT
    public let token: String
    
    /// Nuevo refresh token
    public let refreshToken: String
    
    public init(token: String, refreshToken: String) {
        self.token = token
        self.refreshToken = refreshToken
    }
}
