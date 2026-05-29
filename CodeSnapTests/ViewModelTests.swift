import XCTest
@testable import CodeSnap

@MainActor
final class ViewModelTests: XCTestCase {
    private var snippetRepository: MockSnippetRepository!
    private var categoryRepository: MockCategoryRepository!
    private var highlighter: SyntaxHighlighter!
    private var snippetUseCases: SnippetUseCases!
    private var categoryUseCases: CategoryUseCases!
    private var exportService: ExportService!
    private var exportUseCases: ExportUseCases!

    override func setUp() {
        super.setUp()
        snippetRepository = MockSnippetRepository()
        categoryRepository = MockCategoryRepository()
        highlighter = SyntaxHighlighter()
        exportService = ExportService()
        snippetUseCases = SnippetUseCases(repository: snippetRepository, highlighter: highlighter)
        categoryUseCases = CategoryUseCases(repository: categoryRepository)
        exportUseCases = ExportUseCases(exportService: exportService)
    }

    override func tearDown() {
        snippetRepository = nil
        categoryRepository = nil
        highlighter = nil
        snippetUseCases = nil
        categoryUseCases = nil
        exportService = nil
        exportUseCases = nil
        super.tearDown()
    }

    // MARK: - SnippetListViewModel

    func testSnippetListViewModelLoadsSnippets() async {
        snippetRepository.savedSnippets = [
            Snippet(title: "A", code: "1", language: .swift),
            Snippet(title: "B", code: "2", language: .python)
        ]

        let vm = SnippetListViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases
        )
        await vm.loadSnippets()

        XCTAssertEqual(vm.snippets.count, 2)
        XCTAssertFalse(vm.isLoading)
        XCTAssertNil(vm.errorMessage)
    }

    func testSnippetListViewModelDeletesSnippet() async {
        let snippet = Snippet(title: "Delete", code: "bye", language: .plain)
        snippetRepository.savedSnippets = [snippet]

        let vm = SnippetListViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases
        )
        await vm.loadSnippets()
        XCTAssertEqual(vm.snippets.count, 1)

        await vm.deleteSnippet(snippet)
        XCTAssertTrue(vm.snippets.isEmpty)
    }

    func testSnippetListViewModelTogglesFavorite() async {
        let snippet = Snippet(title: "Fav", code: "test", language: .swift, isFavorite: false)
        snippetRepository.savedSnippets = [snippet]

        let vm = SnippetListViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases
        )
        await vm.loadSnippets()

        await vm.toggleFavorite(snippet)
        XCTAssertTrue(vm.snippets.first?.isFavorite ?? false)
    }

    func testSnippetListViewModelToggleViewMode() {
        let vm = SnippetListViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases
        )
        let initial = vm.isGridView
        vm.toggleViewMode()
        XCTAssertNotEqual(vm.isGridView, initial)
    }

    func testSnippetListViewModelClearFilters() {
        let vm = SnippetListViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases
        )
        vm.filter.searchText = "test"
        vm.filter.language = .swift
        vm.filter.favoritesOnly = true

        vm.clearFilters()

        XCTAssertTrue(vm.filter.searchText.isEmpty)
        XCTAssertNil(vm.filter.language)
        XCTAssertFalse(vm.filter.favoritesOnly)
    }

    // MARK: - EditorViewModel

    func testEditorViewModelCreatesNewSnippet() async {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        vm.title = "New Snippet"
        vm.code = "print(\"hello\")"
        vm.language = .swift
        vm.tagsText = "test, demo"

        let success = await vm.save()
        XCTAssertTrue(success)
        XCTAssertTrue(vm.didSave)
        XCTAssertEqual(snippetRepository.savedSnippets.count, 1)
        XCTAssertEqual(snippetRepository.savedSnippets.first?.title, "New Snippet")
    }

    func testEditorViewModelValidatesEmptyTitle() async {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        vm.title = ""
        vm.code = "some code"

        let success = await vm.save()
        XCTAssertFalse(success)
        XCTAssertTrue(vm.showValidationError)
    }

    func testEditorViewModelValidatesEmptyCode() async {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        vm.title = "Test"
        vm.code = "  "

        let success = await vm.save()
        XCTAssertFalse(success)
        XCTAssertTrue(vm.showValidationError)
    }

    func testEditorViewModelParsedTags() {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        vm.tagsText = "swift, ios, , clean-arch"
        XCTAssertEqual(vm.parsedTags, ["swift", "ios", "clean-arch"])
    }

    func testEditorViewModelHasUnsavedChanges() {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        XCTAssertFalse(vm.hasUnsavedChanges)

        vm.title = "Something"
        XCTAssertTrue(vm.hasUnsavedChanges)
    }

    func testEditorViewModelAutoDetect() {
        let vm = EditorViewModel(
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        vm.code = """
        import Foundation

        struct MyStruct {
            let name: String
        }
        """
        vm.autoDetectLanguage()
        XCTAssertEqual(vm.language, .swift)
    }

    func testEditorViewModelEditMode() {
        let snippet = Snippet(
            title: "Existing",
            code: "let x = 1",
            language: .swift,
            tags: ["swift"],
            notes: "A note"
        )

        let vm = EditorViewModel(
            snippet: snippet,
            snippetUseCases: snippetUseCases,
            categoryUseCases: categoryUseCases,
            codeTheme: .xcode
        )

        XCTAssertTrue(vm.isEditing)
        XCTAssertEqual(vm.title, "Existing")
        XCTAssertEqual(vm.code, "let x = 1")
        XCTAssertEqual(vm.language, .swift)
        XCTAssertEqual(vm.tagsText, "swift")
        XCTAssertEqual(vm.notes, "A note")
    }

    // MARK: - CategoriesViewModel

    func testCategoriesViewModelLoads() async {
        categoryRepository.savedCategories = [
            Category(name: "iOS"),
            Category(name: "Backend")
        ]

        let vm = CategoriesViewModel(
            categoryUseCases: categoryUseCases,
            snippetUseCases: snippetUseCases
        )
        await vm.loadCategories()

        XCTAssertEqual(vm.categories.count, 2)
        XCTAssertFalse(vm.isLoading)
    }

    func testCategoriesViewModelPrepareAdd() {
        let vm = CategoriesViewModel(
            categoryUseCases: categoryUseCases,
            snippetUseCases: snippetUseCases
        )

        vm.prepareAdd()
        XCTAssertTrue(vm.showingAddSheet)
        XCTAssertTrue(vm.formName.isEmpty)
    }

    func testCategoriesViewModelPrepareEdit() {
        let category = Category(name: "Test", colorHex: "#FF0000", iconName: "star")
        let vm = CategoriesViewModel(
            categoryUseCases: categoryUseCases,
            snippetUseCases: snippetUseCases
        )

        vm.prepareEdit(category)
        XCTAssertTrue(vm.showingEditSheet)
        XCTAssertEqual(vm.formName, "Test")
        XCTAssertEqual(vm.formColorHex, "#FF0000")
        XCTAssertEqual(vm.formIconName, "star")
    }
}
