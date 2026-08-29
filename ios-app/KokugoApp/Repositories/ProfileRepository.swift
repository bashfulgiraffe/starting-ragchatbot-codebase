import Foundation
import SwiftData

protocol ProfileRepositoryProtocol {
    func fetchTeacher() throws -> TeacherProfile?
    func createTeacher(name: String, pin: String) throws -> TeacherProfile
    func fetchStudents() throws -> [StudentProfile]
    func createStudent(name: String, avatarSystemImageName: String, startingLevelCode: String, pin: String?) throws -> StudentProfile
    func verifyTeacherPIN(_ pin: String) throws -> Bool
    func verifyStudentPIN(_ pin: String, studentID: UUID) throws -> Bool
}

final class SwiftDataProfileRepository: ProfileRepositoryProtocol {
    private let context: ModelContext
    private let authService: PINAuthService

    init(context: ModelContext, authService: PINAuthService = PINAuthService()) {
        self.context = context
        self.authService = authService
    }

    func fetchTeacher() throws -> TeacherProfile? {
        try context.fetch(FetchDescriptor<TeacherProfile>()).first
    }

    func createTeacher(name: String, pin: String) throws -> TeacherProfile {
        let credentials = authService.hash(pin: pin)
        let teacher = TeacherProfile(name: name, pinHash: credentials.hash, pinSalt: credentials.salt)
        context.insert(teacher)
        try context.save()
        return teacher
    }

    func fetchStudents() throws -> [StudentProfile] {
        try context.fetch(FetchDescriptor<StudentProfile>(sortBy: [SortDescriptor(\.createdAt)]))
    }

    func createStudent(name: String, avatarSystemImageName: String, startingLevelCode: String, pin: String?) throws -> StudentProfile {
        var hash: String?
        var salt: String?
        if let pin {
            let credentials = authService.hash(pin: pin)
            hash = credentials.hash
            salt = credentials.salt
        }
        let student = StudentProfile(
            name: name,
            avatarSystemImageName: avatarSystemImageName,
            pinHash: hash,
            pinSalt: salt,
            currentLevelCode: startingLevelCode
        )
        context.insert(student)
        try context.save()
        return student
    }

    func verifyTeacherPIN(_ pin: String) throws -> Bool {
        guard let teacher = try fetchTeacher() else { return false }
        return authService.verify(pin: pin, hash: teacher.pinHash, salt: teacher.pinSalt)
    }

    func verifyStudentPIN(_ pin: String, studentID: UUID) throws -> Bool {
        let descriptor = FetchDescriptor<StudentProfile>(predicate: #Predicate { $0.id == studentID })
        guard let student = try context.fetch(descriptor).first,
              let hash = student.pinHash, let salt = student.pinSalt else {
            return false
        }
        return authService.verify(pin: pin, hash: hash, salt: salt)
    }
}
