//
//  ResponseDTOTest.swift
//  NexusShared
//
//  Created by Victor Munera on 12/10/2026.
//

import Testing
import Foundation
@testable import NexusShared

@Suite("Tests de DTOs de Responses (User, Organization, Role)")
struct ResponseDTOTest {
    
    // MARK: - Test Infrastructure
    
    var isoDecoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
    
    var isoEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
    
    //MARK: - OrganizationDTO test
    @Test("OrganizationDTO: Decodes from backend JSON with ISO 8601 dates")
    func organizationDecodesFromBackendJSON() throws {
        // Simula respuesta real del backend Vapor
        let backendJSON = """
            {
                "id": "E621E1F8-C36C-495A-93FC-0C247A3E6E5F",
                "name": "Mantenimiento Industrial S.L.",
                "createdAt": "2026-10-12T10:30:00Z"
            }
            """.data(using: .utf8)!
        
        let organization = try isoDecoder.decode(OrganizationDTO.self, from: backendJSON)
        
        #expect(organization.name == "Mantenimiento Industrial S.L.")
        #expect(organization.id == UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F"))
    }
    
    @Test("OrganizationDTO: Round-trips to JSON without data loss")
    func organizationRoundTripsToJSON() throws {
        let original = OrganizationDTO(
            id: UUID(),
            name: "Acme Industries",
            createdAt: Date(timeIntervalSince1970: 1700000000)
        )
        
        let encoded = try isoEncoder.encode(original)
        let decoded = try isoDecoder.decode(OrganizationDTO.self, from: encoded)
        
        #expect(decoded.id == original.id)
        #expect(decoded.name == original.name)
        
        // Fechas a nivel de segundos
        let originalSeconds = Int(original.createdAt.timeIntervalSince1970)
        let decodedSeconds = Int(decoded.createdAt.timeIntervalSince1970)
        #expect(decodedSeconds == originalSeconds)
    }
    
    //MARK: - UserDTO Tests
    
    @Test("UserDTO: Decodes from backend JSON with all fields")
    func userDecodesFromBackendJSON() throws {
        let backendJSON = """
            {
                "id": "11111111-2222-3333-4444-555555555555",
                "name": "Víctor Múnera",
                "email": "victor@nexus.com",
                "roleID": "99999999-8888-7777-6666-555555555555",
                "isActive": true,
                "mustChangePassword": true,
                "createdAt": "2026-10-12T08:00:00Z"
            }
            """.data(using: .utf8)!
        
        let user = try isoDecoder.decode(UserDTO.self, from: backendJSON)
        
        #expect(user.email == "victor@nexus.com")
        #expect(user.name == "Víctor Múnera")
        #expect(user.isActive == true)
        #expect(user.mustChangePassword == true)
        #expect(user.id == UUID(uuidString: "11111111-2222-3333-4444-555555555555"))
        #expect(user.roleID == UUID(uuidString: "99999999-8888-7777-6666-555555555555"))
    }
    
    @Test("UserDTO: Decodes inactive users correctly")
    func userDecodesInactiveStatus() throws {
        let inactiveUserJSON = """
            {
                "id": "11111111-2222-3333-4444-555555555555",
                "name": "Inactive User",
                "email": "inactive@nexus.com",
                "roleID": "99999999-8888-7777-6666-555555555555",
                "isActive": false,
                "mustChangePassword": false,
                "createdAt": "2026-10-12T08:00:00Z"
            }
            """.data(using: .utf8)!
        
        let user = try isoDecoder.decode(UserDTO.self, from: inactiveUserJSON)
        
        #expect(user.isActive == false)
        #expect(user.mustChangePassword == false)
    }
    
    @Test("UserDTO: Round-trips to JSON without data loss")
    func userRoundTripsToJSON() throws {
        let original = UserDTO(
            id: UUID(),
            name: "Test User",
            email: "test@nexus.com",
            roleID: UUID(),
            isActive: true,
            mustChangePassword: true,
            createdAt: Date(timeIntervalSince1970: 1700000000)
        )
        
        let encoded = try isoEncoder.encode(original)
        let decoded = try isoDecoder.decode(UserDTO.self, from: encoded)
        
        #expect(decoded.id == original.id)
        #expect(decoded.name == original.name)
        #expect(decoded.email == original.email)
        #expect(decoded.roleID == original.roleID)
        #expect(decoded.isActive == original.isActive)
        #expect(decoded.mustChangePassword == original.mustChangePassword)
    }
    
    // MARK: - RoleDTO Tests
    
    @Test("RoleDTO: Decodes from backend JSON with permissions")
    func roleDecodesFromBackendJSON() throws {
        let backendJSON = """
            {
                "id": "11111111-2222-3333-4444-555555555555",
                "name": "Administrador",
                "permissions": ["organization.manage", "users.view", "users.manage", "roles.manage"],
                "isSystemRole": true,
                "createdAt": "2026-10-12T08:00:00Z"
            }
            """.data(using: .utf8)!
        
        let role = try isoDecoder.decode(RoleDTO.self, from: backendJSON)
        
        #expect(role.name == "Administrador")
        #expect(role.isSystem == true)
        #expect(role.permissions.contains(.organizationManage) == true)
    }
}
