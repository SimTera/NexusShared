import Testing
import Foundation
@testable import NexusShared

@Suite("Control de calidad de los DTOs de Autentificacion")
struct AuthDTOTest {
    // MARK: - Test infraestructure
    let encoder = JSONEncoder()
    let decoder = JSONDecoder()
    
    // MARK: - 1. LoginRequest Tests.
    @Test("LoginRequest: Validation rejects empty email")
    func loginValidationRejectsEmptyEmail() {
        let request = LoginRequest(email: "  ", password: "Password123!")
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("LoginRequest: Validation rejects empty password")
    func loginValidationRejectsEmptyPassword() {
        let request = LoginRequest(email: "victor@nexus.com", password: "")
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("LoginRequest: Validation passes with valid credentials")
    func loginValidationPassesWithValidData() throws {
        let request = LoginRequest(
            email: "victor@nexus.com",
            password: "Password123!"
        )
        
        try request.validate()
    }
    
    @Test("LoginRequest: Normalization trims whitespace from email")
    func loginNormalizationTrimsEmail() {
        let dirtyRequest = LoginRequest(
            email: "  victor@nexus.com  ",
            password: "MyPassword"
        )
        let normalized = dirtyRequest.normalized()
        
        #expect(normalized.email == "victor@nexus.com")
    }
    
    @Test("LoginRequest: Normalization converts email to lowercase")
    func loginNormalizationLowercasesEmail() {
        let dirtyRequest = LoginRequest(
            email: "VICTOR@NEXUS.COM",
            password: "MyPassword"
        )
        let normalized = dirtyRequest.normalized()
        
        #expect(normalized.email == "victor@nexus.com")
    }
    
    @Test("LoginRequest: Normalization does not modify password")
    func loginNormalizationPreservesPassword() {
        let request = LoginRequest(
            email: "TEST@NEXUS.COM",
            password: "MyPassword123"
        )
        let normalized = request.normalized()
        
        #expect(normalized.password == "MyPassword123")
    }
    
    @Test("LoginRequest: JSON serialization preserves data")
    func loginJSONRoundTrip() throws {
        let original = LoginRequest(
            email: "victor@nexus.com",
            password: "Password123!"
        )
        
        let data = try encoder.encode(original)
        let decoded = try decoder.decode(LoginRequest.self, from: data)
        
        #expect(decoded.email == original.email)
        #expect(decoded.password == original.password)
    }
    
    // MARK: - 2. RefreshRequest Tests
    @Test("RefreshRequest: Validation rejects empty token")
    func refreshValidationRejectsEmptyToken() {
        let request = RefreshRequest(refreshToken: "   ")
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("RefreshRequest: Validation passes with valid token")
    func refreshValidationPassesWithValidToken() throws {
        let request = RefreshRequest(refreshToken: "valid.jwt.token")
        
        try request.validate()
    }
    
    // MARK: - 3. Comprobacion de ChangePasswordRequest
    @Test("ChangePasswordRequest: Validation rejects identical passwords")
    func changePasswordRejectsIdenticalPasswords() {
        let request = ChangePasswordRequest(
            currentPassword: "Password123!",
            newPassword: "Password123!"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("ChangePasswordRequest: Validation passes with different valid passwords")
    func changePasswordPassesWithDifferentPasswords() throws {
        let request = ChangePasswordRequest(
            currentPassword: "OldPassword123!",
            newPassword: "NewPassword456!"
        )
        
        try request.validate()
    }
    
    @Test("ChangePasswordRequest: Validation rejects short new password")
    func changePasswordRejectsShortNewPassword() {
        let request = ChangePasswordRequest(
            currentPassword: "OldPassword123!",
            newPassword: "Short1"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
    
    @Test("ChangePasswordRequest: Validation rejects new password without numbers")
    func changePasswordRejectsPasswordWithoutNumbers() {
        let request = ChangePasswordRequest(
            currentPassword: "OldPassword123!",
            newPassword: "NoNumbersHere!"
        )
        
        #expect(throws: APIError.self) {
            try request.validate()
        }
    }
}




//func example() async throws {
//    // Write your test here and use APIs like `#expect(...)` to check expected conditions.
//    // Swift Testing Documentation
//    // https://developer.apple.com/documentation/testing
//}
