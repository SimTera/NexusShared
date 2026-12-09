//
//  UpdateOrganizationRequest.swift
//  NexusShared
//
//  Created by Victor Munera on 09/12/2026.
//

import Foundation

/// Request para actualizar los datos de la organización.
///
/// Requiere permiso: `organization.manage`
public struct UpdateOrganizationRequest: Sendable, Codable, Hashable {
    /// Nuevo nombre de la organización (opcional)
    public let name: String?
    
    public init(name: String? = nil) {
        self.name = name
    }
}

// MARK: - Validation

extension UpdateOrganizationRequest {
    public func validate() throws {
        if let name = name, !Validation.isValidOrganizationName(name) {
            throw APIError.validationFailed("Organization name must be between \(Validation.TextRequirements.minLength) and \(Validation.TextRequirements.maxLength) characters")
        }
    }
    
    public func normalized() -> UpdateOrganizationRequest {
        UpdateOrganizationRequest(
            name: name.map { Validation.normalizeText($0) }
        )
    }
    
    public var isEmpty: Bool {
        name == nil
    }
}
