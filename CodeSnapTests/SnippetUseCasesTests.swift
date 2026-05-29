import XCTest
@testable import CodeSnap

final class SnippetUseCasesTests: XCTestCase {
    private var useCases: SnippetUseCases!
    private var mockRepository: MockSnippetRepository!
    private var highlighter: SyntaxHighlighter!

    override func setUp() {
        super.setUp()
        mockRepository = MockSnippetRepository()
        highlighter = SyntaxHighlighter()
        useCases = SnippetUseCases(repository: mockRepository, highlighter: highlighter)
    }

    override func tearDown() {
        useCases = nil
        mockRepository = nil
        highlighter = nil
        super.tearDown()
    }

    // MARK: - Create

    func testCreateSnippet() async throws {
        let snippet = try await useCases.createSnippet(
            title: "Test",
            code: "let x = 1",
            language: .swift,
            tags: ["test"],
            categoryID: nil,
            notes: "A test snippet"
        )

        XCTAssertEqual(snippet.title, "Test")
        XCTAssertEqual(snippet.code, "let x = 1")
        XCTAssertEqual(snippet.language, .swift)
        XCTAssertEqual(snippet.tags, ["test"])
        XCTAssertEqual(mockRepository.savedSnippets.count, 1)
    }

    func testCreateSnippetAutoDetectsLanguage() async throws {
        let code = """
        import Foundation

        struct User {
            let name: String
        }
        """
        let snippet = try await useCases.createSnippet(
            title: "Auto Detect",
            code: code,
            language: nil,
            tags: [],
            categoryID: nil,
            notes: ""
        )

        XCTAssertEqual(snippet.language, .swift)
    }

    // MARK: - Read

    func testGetAllSnippets() async throws {
        mockRepository.savedSnippets = [
            Snippet(title: "A", code: "1", language: .swift),
            Snippet(title: "B", code: "2", language: .python)
        ]

        let result = try await useCases.getAllSnippets()
        XCTAssertEqual(result.count, 2)
    }

    func testGetSnippetByID() async throws {
        let snippet = Snippet(title: "Find Me", code: "here", language: .go)
        mockRepository.savedSnippets = [snippet]

        let found = try await useCases.getSnippet(id: snippet.id)
        XCTAssertEqual(found?.title, "Find Me")
    }

    // MARK: - Update

    func testUpdateSnippet() async throws {
        var snippet = Snippet(title: "Original", code: "old", language: .swift)
        mockRepository.savedSnippets = [snippet]

        snippet.title = "Updated"
        snippet.code = "new code"
        try await useCases.updateSnippet(snippet)

        XCTAssertEqual(mockRepository.updatedSnippets.last?.title, "Updated")
        XCTAssertEqual(mockRepository.updatedSnippets.last?.code, "new code")
    }

    // MARK: - Delete

    func testDeleteSnippet() async throws {
        let snippet = Snippet(title: "Delete Me", code: "bye", language: .plain)
        mockRepository.savedSnippets = [snippet]

        try await useCases.deleteSnippet(id: snippet.id)
        XCTAssertEqual(mockRepository.deletedIDs.count, 1)
        XCTAssertEqual(mockRepository.deletedIDs.first, snippet.id)
    }

    // MARK: - Favorite

    func testToggleFavorite() async throws {
        let snippet = Snippet(title: "Fav", code: "fav", language: .swift, isFavorite: false)
        mockRepository.savedSnippets = [snippet]

        let toggled = try await useCases.toggleFavorite(snippet)
        XCTAssertTrue(toggled.isFavorite)
    }

    func testToggleFavoriteOff() async throws {
        let snippet = Snippet(title: "Fav", code: "fav", language: .swift, isFavorite: true)
        mockRepository.savedSnippets = [snippet]

        let toggled = try await useCases.toggleFavorite(snippet)
        XCTAssertFalse(toggled.isFavorite)
    }

    // MARK: - Search

    func testSearchByText() async throws {
        mockRepository.savedSnippets = [
            Snippet(title: "Swift Snippet", code: "let x = 1", language: .swift),
            Snippet(title: "Python Snippet", code: "x = 1", language: .python)
        ]

        var filter = SnippetFilter()
        filter.searchText = "Swift"
        let results = try await useCases.searchSnippets(filter: filter)
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.title, "Swift Snippet")
    }

    // MARK: - Highlight

    func testHighlightCode() {
        let result = useCases.highlightCode("let x = 42", language: .swift, theme: .xcode)
        XCTAssertEqual(String(result.characters), "let x = 42")
    }

    func testDetectLanguage() {
        let result = useCases.detectLanguage(from: "def hello():\n    print('hi')\n\nimport os")
        XCTAssertEqual(result, .python)
    }
}

// MARK: - Mock Repository

final class MockSnippetRepository: SnippetRepository, @unchecked Sendable {
    var savedSnippets: [Snippet] = []
    var updatedSnippets: [Snippet] = []
    var deletedIDs: [UUID] = []

    func fetchAll() async throws -> [Snippet] {
        savedSnippets
    }

    func fetch(id: UUID) async throws -> Snippet? {
        savedSnippets.first { $0.id == id }
    }

    func save(_ snippet: Snippet) async throws {
        savedSnippets.append(snippet)
    }

    func update(_ snippet: Snippet) async throws {
        updatedSnippets.append(snippet)
        if let index = savedSnippets.firstIndex(where: { $0.id == snippet.id }) {
            savedSnippets[index] = snippet
        }
    }

    func delete(id: UUID) async throws {
        deletedIDs.append(id)
        savedSnippets.removeAll { $0.id == id }
    }

    func search(filter: SnippetFilter) async throws -> [Snippet] {
        var results = savedSnippets

        if !filter.searchText.isEmpty {
            let query = filter.searchText.lowercased()
            results = results.filter {
                $0.title.lowercased().contains(query)
                || $0.code.lowercased().contains(query)
                || $0.tags.contains { $0.lowercased().contains(query) }
            }
        }

        if let language = filter.language {
            results = results.filter { $0.language == language }
        }

        if filter.favoritesOnly {
            results = results.filter { $0.isFavorite }
        }

        return results
    }
}
