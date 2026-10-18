//
//  CoreInfraEstructureTest.swift
//  NexusShared
//
//  Created by Victor Munera on 15/10/2026.
//

import Foundation
import Testing
@testable import NexusShared

@Suite("Tests de Infraestructura Base: Validación, Permisos, JSON y Errores")
struct CoreInfrastructureTests {

    // MARK: - 1. Email Validation Tests

    @Test("Email Validation: Accepts standard valid formats")
    func emailValidationAcceptsStandardFormats() {
        #expect(Validation.isValidEmail("admin@nexus.com") == true)
        #expect(Validation.isValidEmail("tecnico.123@empresa.es") == true)
        #expect(Validation.isValidEmail("operario+planta1@fabrica.cat") == true)
    }
    
    @Test("Email Validation: Accepts subdomains")
    func emailValidationAcceptsSubdomains() {
        #expect(Validation.isValidEmail("user@mail.example.com") == true)
        #expect(Validation.isValidEmail("admin@mx1.server.nexus.io") == true)
    }

    @Test("Email Validation: Rejects empty or whitespace strings")
    func emailValidationRejectsEmptyStrings() {
        #expect(Validation.isValidEmail("") == false)
        #expect(Validation.isValidEmail("   ") == false)
    }
    
    @Test("Email Validation: Rejects malformed formats")
    func emailValidationRejectsMalformed() {
        #expect(Validation.isValidEmail("sin_arroba.com") == false)
        #expect(Validation.isValidEmail("admin@") == false)
        #expect(Validation.isValidEmail("@dominio.com") == false)
    }
    
    @Test("Email Normalization: Trims whitespace and lowercases")
    func emailNormalizationTransformsCorrectly() {
        #expect(Validation.normalizeEmail("  ADMIN@NEXUS.COM  ") == "admin@nexus.com")
        #expect(Validation.normalizeEmail("User@Example.ORG") == "user@example.org")
    }

    // MARK: - 2. Password Validation Tests (Boundary Testing)
    
    @Test("Password Validation: Accepts passwords meeting minimum requirements")
    func passwordValidationAcceptsValidPasswords() {
        #expect(Validation.isValidPassword("NexusPass1") == true)
        #expect(Validation.isValidPassword("SecurePassword123!") == true)
    }

    @Test("Password Validation: Rejects passwords shorter than 10 characters")
    func passwordValidationRejectsShortPasswords() {
        #expect(Validation.isValidPassword("Short1") == false)
        #expect(Validation.isValidPassword("Pass123!") == false)
    }
    
    @Test("Password Validation: Enforces exactly 10 character minimum (boundary)")
    func passwordValidationEnforcesMinimumBoundary() {
        // Boundary testing: min-1, min, min+1
        #expect(Validation.isValidPassword("Password1") == false)  // 9 chars ❌
        #expect(Validation.isValidPassword("Password12") == true)  // 10 chars ✅
        #expect(Validation.isValidPassword("Password123") == true) // 11 chars ✅
    }
    
    @Test("Password Validation: Rejects passwords without letters")
    func passwordValidationRequiresLetters() {
        #expect(Validation.isValidPassword("123456789012") == false)
    }
    
    @Test("Password Validation: Rejects passwords without numbers")
    func passwordValidationRequiresNumbers() {
        #expect(Validation.isValidPassword("OnlyLettersHere!") == false)
    }

    // MARK: - 3. Permissions Tests (Forward Compatibility)
    
    @Test("Permissions: Ignores unknown future permissions during decoding")
    func permissionsIgnoresUnknownPermissions() throws {
        // Simula JSON del backend con permisos de una versión futura
        let jsonWithFuturePermission = """
        [
            "organization.manage",
            "future.permission.ai_insights",
            "users.view"
        ]
        """.data(using: .utf8)!

        let permissions = try NexusJSON.decode(Permissions.self, from: jsonWithFuturePermission)

        // Solo conserva permisos conocidos en esta versión
        #expect(permissions.contains(.organizationManage) == true)
        #expect(permissions.contains(.usersView) == true)
        #expect(permissions.rawElements.count == 2)
    }
    
    @Test("Permissions: Decodes all known permissions correctly")
    func permissionsDecodesKnownPermissions() throws {
        let jsonWithAllPermissions = """
        [
            "organization.manage",
            "users.view",
            "users.manage",
            "roles.manage"
        ]
        """.data(using: .utf8)!
        
        let permissions = try NexusJSON.decode(Permissions.self, from: jsonWithAllPermissions)
        
        #expect(permissions.rawElements.count == 4)
        #expect(permissions.contains(.organizationManage) == true)
        #expect(permissions.contains(.usersView) == true)
        #expect(permissions.contains(.usersManage) == true)
        #expect(permissions.contains(.rolesManage) == true)
    }

    @Test("Permissions: Administrator role contains all permissions")
    func permissionsAdminRoleContainsAll() {
        let adminPermissions = Permissions.adminRole
        
        #expect(adminPermissions.contains(.rolesManage) == true)
        #expect(adminPermissions.contains(.usersManage) == true)
        #expect(adminPermissions.contains(.usersView) == true)
        #expect(adminPermissions.contains(.organizationManage) == true)
    }
    
    @Test("Permissions: Technician role has limited permissions")
    func permissionsTechnicianRoleIsLimited() {
        let techPermissions = Permissions.technicianRole
        
        #expect(techPermissions.contains(.usersView) == true)
        #expect(techPermissions.contains(.rolesManage) == false)
        #expect(techPermissions.contains(.usersManage) == false)
    }
    
    @Test("Permissions: Operator role is empty")
    func permissionsOperatorRoleIsEmpty() {
        let operatorPermissions = Permissions.operatorRole
        
        #expect(operatorPermissions.rawElements.isEmpty == true)
    }
    
    @Test("Permissions: Encodes to sorted JSON array")
    func permissionsEncodesToSortedArray() throws {
        let permissions = Permissions([.usersView, .organizationManage, .rolesManage])
        
        let encoded = try NexusJSON.encodeToString(permissions)
        let decoded = try NexusJSON.decode([String].self, from: encoded)
        
        // Verifica orden alfabético (importante para diffing de JSON)
        #expect(decoded == decoded.sorted())
    }

    // MARK: - 4. APIErrorCode Tests (HTTP Mapping)
    
    @Test("APIErrorCode: Maps to correct HTTP status codes")
    func errorCodeMapsToHTTPStatusCorrectly() {
        #expect(APIErrorCode.validationFailed.httpStatusCode == 400)
        #expect(APIErrorCode.invalidCredentials.httpStatusCode == 401)
        #expect(APIErrorCode.tokenExpired.httpStatusCode == 401)
        #expect(APIErrorCode.forbidden.httpStatusCode == 403)
        #expect(APIErrorCode.notFound.httpStatusCode == 404)
        #expect(APIErrorCode.emailAlreadyInUse.httpStatusCode == 409)
        #expect(APIErrorCode.internal.httpStatusCode == 500)
    }
    
    @Test("APIErrorCode: All cases have valid HTTP status codes")
    func errorCodeAllCasesAreValid() {
        for errorCode in APIErrorCode.allCases {
            let statusCode = errorCode.httpStatusCode
            
            // HTTP status codes válidos: 100-599
            #expect(statusCode >= 100)
            #expect(statusCode < 600)
        }
    }

    // MARK: - 5. NexusJSON Tests (Date Serialization)
    
    @Test("NexusJSON: Handles dates in ISO 8601 format")
    func nexusJSONHandlesDatesCorrectly() throws {
        struct TestModel: Codable, Equatable {
            let id: UUID
            let timestamp: Date
        }

        let originalDate = Date(timeIntervalSince1970: 1700000000)
        let original = TestModel(id: UUID(), timestamp: originalDate)
        
        let jsonString = try NexusJSON.encodeToString(original)
        let decoded = try NexusJSON.decode(TestModel.self, from: jsonString)

        #expect(decoded.id == original.id)
        
        // Compara a nivel de segundos (ISO 8601 tiene precisión de milisegundos)
        let originalSeconds = Int(original.timestamp.timeIntervalSince1970)
        let decodedSeconds = Int(decoded.timestamp.timeIntervalSince1970)
        #expect(decodedSeconds == originalSeconds)
    }
    
    @Test("NexusJSON: Encodes to valid JSON string")
    func nexusJSONEncodesToValidString() throws {
        struct SimpleModel: Codable {
            let name: String
            let count: Int
        }
        
        let model = SimpleModel(name: "Test", count: 42)
        let jsonString = try NexusJSON.encodeToString(model)
        
        #expect(jsonString.contains("\"name\""))
        #expect(jsonString.contains("\"Test\""))
        #expect(jsonString.contains("\"count\""))
        #expect(jsonString.contains("42"))
    }
    
    @Test("NexusJSON: Decodes from JSON string")
    func nexusJSONDecodesFromString() throws {
        let jsonString = """
        {
            "name": "Victor",
            "age": 30
        }
        """
        
        struct Person: Codable {
            let name: String
            let age: Int
        }
        
        let person = try NexusJSON.decode(Person.self, from: jsonString)
        
        #expect(person.name == "Victor")
        #expect(person.age == 30)
    }
}
