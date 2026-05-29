import XCTest
@testable import CodeSnap

final class CategoryUseCasesTests: XCTestCase {
    private var useCases: CategoryUseCases!
    private var mockRepository: MockCategoryRepository!

    override func setUp() {
        super.setUp()
        mockRepository = MockCategoryRepository()
        useCases = CategoryUseCases(repository: mockRepository)
    }

    override func tearDown() {
        useCases = nil
        mockRepository = nil
        super.tearDown()
    }

    func testCreateCategory() async throws {
        let category = try await useCases.createCategory(
            name: "iOS",
            colorHex: "#FF3B30",
            iconName: "iphone"
        )

        XCTAssertEqual(category.name, "iOS")
        XCTAssertEqual(category.colorHex, "#FF3B30")
        XCTAssertEqual(category.iconName, "iphone")
        XCTAssertEqual(mockRepository.savedCategories.count, 1)
    }

    func testGetAllCategories() async throws {
        mockRepository.savedCategories = [
            Category(name: "iOS", colorHex: "#007AFF", iconName: "iphone"),
            Category(name: "Backend", colorHex: "#34C759", iconName: "server.rack")
        ]

        let result = try await useCases.getAllCategories()
        XCTAssertEqual(result.count, 2)
    }

    func testGetCategoryByID() async throws {
        let category = Category(name: "Scripts", colorHex: "#FF9500", iconName: "terminal")
        mockRepository.savedCategories = [category]

        let found = try await useCases.getCategory(id: category.id)
        XCTAssertEqual(found?.name, "Scripts")
    }

    func testUpdateCategory() async throws {
        var category = Category(name: "Old Name", colorHex: "#007AFF", iconName: "folder")
        mockRepository.savedCategories = [category]

        category.name = "New Name"
        category.colorHex = "#FF3B30"
        try await useCases.updateCategory(category)

        XCTAssertEqual(mockRepository.updatedCategories.last?.name, "New Name")
        XCTAssertEqual(mockRepository.updatedCategories.last?.colorHex, "#FF3B30")
    }

    func testDeleteCategory() async throws {
        let category = Category(name: "Delete Me", colorHex: "#000000", iconName: "trash")
        mockRepository.savedCategories = [category]

        try await useCases.deleteCategory(id: category.id)
        XCTAssertEqual(mockRepository.deletedIDs.count, 1)
        XCTAssertEqual(mockRepository.deletedIDs.first, category.id)
    }
}

// MARK: - Mock Repository

final class MockCategoryRepository: CategoryRepository, @unchecked Sendable {
    var savedCategories: [Category] = []
    var updatedCategories: [Category] = []
    var deletedIDs: [UUID] = []

    func fetchAll() async throws -> [Category] {
        savedCategories
    }

    func fetch(id: UUID) async throws -> Category? {
        savedCategories.first { $0.id == id }
    }

    func save(_ category: Category) async throws {
        savedCategories.append(category)
    }

    func update(_ category: Category) async throws {
        updatedCategories.append(category)
        if let index = savedCategories.firstIndex(where: { $0.id == category.id }) {
            savedCategories[index] = category
        }
    }

    func delete(id: UUID) async throws {
        deletedIDs.append(id)
        savedCategories.removeAll { $0.id == id }
    }
}
