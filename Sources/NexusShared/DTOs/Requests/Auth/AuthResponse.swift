//
//  AuthResponse.swift
//  NexusShared
//
//  Created by Victor Munera on 08/12/2026.
//

import Foundation

/// Respuesta al iniciar sesión o registrarse
public struct AuthResponse: Sendable, Codable, Hashable {
    /// Token JWT de acceso
    public let token: String
    
    /// Refresh token para renovar el access token
    public let refreshToken: String
    
    /// Información del usuario autenticado
    public let user: UserDTO
    
    public init(token: String, refreshToken: String, user: UserDTO) {
        self.token = token
        self.refreshToken = refreshToken
        self.user = user
    }
}
