# CodeSnap

A modern code snippet manager for developers, built with SwiftUI and SwiftData.

![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-5-purple)
![SwiftData](https://img.shields.io/badge/SwiftData-1.0-green)

## Screenshots

<!-- Add screenshots here -->
| Snippets List | Code Detail | Editor | Categories |
|:---:|:---:|:---:|:---:|
| *screenshot* | *screenshot* | *screenshot* | *screenshot* |

## Features

- **CRUD Snippet Management** — Create, read, update, and delete code snippets with titles, tags, categories, and notes
- **Syntax Highlighting** — Regex-based tokenizer with real patterns for Swift, Python, JavaScript, Go, HTML, CSS, JSON, and SQL
- **Two Code Themes** — Xcode (light) and Monokai (dark) syntax color schemes
- **Language Auto-Detection** — Keyword-based heuristic that identifies the programming language from code content
- **Code Editor** — TextEditor with monospace font, line numbers, and language selector
- **Organization** — User-created categories with custom colors and icons, tags with many-to-many support
- **Search & Filter** — Full-text search across title, code, and tags; filter by language, category, favorites
- **Sort Options** — By date, title, or language
- **List/Grid View** — Toggle between list and grid layouts
- **Export** — Export snippets as plain text, Markdown (with code fences), or JSON
- **Import** — Import snippets from JSON files
- **Share Extension** — Accept text from any app and save as a new snippet
- **Share Sheet** — Share exported snippets via iOS share sheet
- **Dark/Light Mode** — Full support with system, light, and dark appearance options
- **Copy to Clipboard** — One-tap copy with visual confirmation

## Architecture

Clean Architecture with MVVM pattern:

```
CodeSnap/
├── App/                    # App entry point, ContentView
├── Domain/                 # Business logic layer
│   ├── Models/             # Snippet, Category, ProgrammingLanguage, etc.
│   ├── Protocols/          # Repository & service protocols
│   └── UseCases/           # SnippetUseCases, CategoryUseCases, ExportUseCases
├── Data/                   # Data layer
│   ├── Models/             # SwiftData models (SDSnippet, SDCategory)
│   ├── Repositories/       # SwiftData repository implementations
│   └── Services/           # SyntaxHighlighter, ExportService
├── Presentation/           # UI layer
│   ├── Snippets/           # List, detail views and components
│   ├── Editor/             # Code editor view and components
│   ├── Categories/         # Category management views
│   ├── Settings/           # Settings view
│   └── Components/         # Shared UI components
├── Core/                   # Infrastructure
│   ├── DI/                 # DependencyContainer
│   ├── Extensions/         # Color+Hex, Date+Formatting, View+Extensions
│   ├── Theme/              # AppTheme constants
│   └── Constants/          # AppConstants
├── CodeSnapShare/          # Share Extension target
└── CodeSnapTests/          # Unit tests
```

## Tech Stack

- **UI:** SwiftUI 5 (iOS 17+)
- **Persistence:** SwiftData with @ModelActor for thread safety
- **Concurrency:** Swift async/await throughout
- **Architecture:** MVVM + Clean Architecture with use cases
- **DI:** Manual dependency injection via environment
- **Syntax Highlighting:** Custom regex-based tokenizer with AttributedString
- **Project Generation:** XcodeGen

## Build Instructions

### Prerequisites

- Xcode 15.0+
- macOS Sonoma or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

### Quick Start

```bash
# Clone and setup
cd CodeSnap
make setup

# Open in Xcode
make open
```

### Available Commands

```bash
make setup      # Install XcodeGen and generate project
make generate   # Regenerate Xcode project
make build      # Build the project
make test       # Run unit tests
make clean      # Clean build artifacts
make open       # Open in Xcode
```

### Manual Setup

```bash
# Install XcodeGen
brew install xcodegen

# Generate Xcode project
xcodegen generate

# Open project
open CodeSnap.xcodeproj
```

## Testing

Unit tests cover:
- **SyntaxHighlighter** — Highlighting for all 8 languages, comments, strings, themes
- **Language Detection** — Auto-detection for all supported languages
- **Export/Import** — All export formats, JSON round-trip, edge cases
- **Use Cases** — CRUD operations, search, favorites
- **ViewModels** — State management, validation, user interactions
- **Domain Models** — Initialization, equality, properties

Run tests:
```bash
make test
```

## License

MIT
