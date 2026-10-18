//
//  UserRoleRequestTest.swift
//  NexusShared
//
//  Created by Victor Munera on 13/10/2026.
//

import Foundation
import Testing
@testable import NexusShared

// Añadir tanto test que sean el camino correcto como test de si se equivoca que ha de hacer, como los que tengo.

@Suite("Tests de Requests para Roles y Usuarios")
struct UserRoleRequestsTests {
    
    // MARK: - 1. CreateRoleRequest Tests
    
    @Test("CreateRoleRequest: Validation rejects empty name")
    func createRoleRejectsEmptyName() {
        let request = CreateRoleRequest(
            name: "",
            permissions: Permissions()
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("CreateRoleRequest: Validation passes with valid name")
    func createRolePassesWithValidName() throws {
        let request = CreateRoleRequest(
            name: "Senior Technician",
            permissions: Permissions([.usersView])
        )
        
        try request.validate()
    }
    
    // MARK: - 2. UpdateRoleRequest Tests
    
    @Test("UpdateRoleRequest: isEmpty returns true when all fields are nil")
    func updateRoleDetectsEmptyState() {
        let emptyRequest = UpdateRoleRequest()
        let requestWithData = UpdateRoleRequest(name: "Updated Role")
        
        #expect(emptyRequest.isEmpty == true)
        #expect(requestWithData.isEmpty == false)
    }
    
    @Test("UpdateRoleRequest: Validation passes when empty")
    func updateRoleValidatesWhenEmpty() throws {
        let emptyRequest = UpdateRoleRequest()
        
        try emptyRequest.validate()
    }
    
    // MARK: - 3. CreateUserRequest Tests
    
    @Test("CreateUserRequest: Validation rejects invalid email format")
    func createUserRejectsInvalidEmail() {
        let request = CreateUserRequest(
            name: "Víctor",
            email: "email-sin-arroba",
            roleID: UUID(),
            temporaryPassword: "Password123!"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("CreateUserRequest: Validation rejects short password")
    func createUserRejectsShortPassword() {
        let request = CreateUserRequest(
            name: "Víctor",
            email: "victor@nexus.com",
            roleID: UUID(),
            temporaryPassword: "123"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("CreateUserRequest: Validation rejects empty name")
    func createUserRejectsEmptyName() {
        let request = CreateUserRequest(
            name: "",
            email: "victor@nexus.com",
            roleID: UUID(),
            temporaryPassword: "Password123!"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("CreateUserRequest: Validation passes with valid data")
    func createUserPassesWithValidData() throws {
        let request = CreateUserRequest(
            name: "Ana García",
            email: "ana@nexus.com",
            roleID: UUID(),
            temporaryPassword: "SecurePass123!"
        )
        
        try request.validate()
    }
    
    @Test("CreateUserRequest: Normalization trims whitespace from name")
    func createUserNormalizesName() {
        let dirtyRequest = CreateUserRequest(
            name: "  Víctor Múnera  ",
            email: "victor@nexus.com",
            roleID: UUID(),
            temporaryPassword: "Password123!"
        )
        let normalized = dirtyRequest.normalized()
        
        #expect(normalized.name == "Víctor Múnera")
    }
    
    @Test("CreateUserRequest: Normalization trims and lowercases email")
    func createUserNormalizesEmail() {
        let dirtyRequest = CreateUserRequest(
            name: "Víctor",
            email: "  VICTOR@Nexus.COM  ",
            roleID: UUID(),
            temporaryPassword: "Password123!"
        )
        let normalized = dirtyRequest.normalized()
        
        #expect(normalized.email == "victor@nexus.com")
    }
    
    @Test("CreateUserRequest: Normalization preserves password exactly")
    func createUserNormalizationPreservesPassword() {
        let request = CreateUserRequest(
            name: "Test User",
            email: "test@nexus.com",
            roleID: UUID(),
            temporaryPassword: "  Password123!  "
        )
        let normalized = request.normalized()
        
        // Las contraseñas NO deben normalizarse (espacios pueden ser intencionales)
        #expect(normalized.temporaryPassword == "  Password123!  ")
    }
    
    // MARK: - 4. UpdateUserRequest Tests
    
    @Test("UpdateUserRequest: isEmpty returns true when all fields are nil")
    func updateUserDetectsEmptyState() {
        let emptyRequest = UpdateUserRequest()
        let requestWithData = UpdateUserRequest(isActive: false)
        
        #expect(emptyRequest.isEmpty == true)
        #expect(requestWithData.isEmpty == false)
    }
    
    @Test("UpdateUserRequest: Validation passes when empty")
    func updateUserValidatesWhenEmpty() throws {
        let emptyRequest = UpdateUserRequest()
        
        // Los updates opcionales deben ser válidos incluso vacíos
        try emptyRequest.validate()
    }
    
    @Test("UpdateUserRequest: Validation passes with partial data")
    func updateUserValidatesWithPartialData() throws {
        let request = UpdateUserRequest(
            roleID: UUID(), isActive: false
        )
        
        try request.validate()
    }
}
