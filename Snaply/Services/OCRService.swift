import Foundation

protocol OCRServiceProtocol: Sendable {
    func extractText(from imageData: Data) async throws -> String
}

struct MockOCRService: OCRServiceProtocol {
    func extractText(from imageData: Data) async throws -> String {
        "Mock extracted text"
    }
}
