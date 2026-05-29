import SwiftUI

/// Defines a color theme for syntax highlighting.
struct CodeTheme: Identifiable, Equatable {
    let id: String
    let name: String
    let backgroundColor: Color
    let textColor: Color
    let keywordColor: Color
    let stringColor: Color
    let commentColor: Color
    let numberColor: Color
    let typeColor: Color
    let functionColor: Color
    let operatorColor: Color
    let attributeColor: Color
    let tagColor: Color
    let propertyColor: Color
    let lineNumberColor: Color
    let lineNumberBackground: Color
    let selectionColor: Color

    /// Xcode-inspired light theme.
    static let xcode = CodeTheme(
        id: "xcode",
        name: "Xcode",
        backgroundColor: Color(hex: "#FFFFFF"),
        textColor: Color(hex: "#000000"),
        keywordColor: Color(hex: "#AD3DA4"),
        stringColor: Color(hex: "#D12F1B"),
        commentColor: Color(hex: "#707F8C"),
        numberColor: Color(hex: "#272AD8"),
        typeColor: Color(hex: "#3900A0"),
        functionColor: Color(hex: "#326D74"),
        operatorColor: Color(hex: "#000000"),
        attributeColor: Color(hex: "#947100"),
        tagColor: Color(hex: "#AD3DA4"),
        propertyColor: Color(hex: "#326D74"),
        lineNumberColor: Color(hex: "#A0A0A0"),
        lineNumberBackground: Color(hex: "#F5F5F5"),
        selectionColor: Color(hex: "#B4D8FD")
    )

    /// Monokai-inspired dark theme.
    static let monokai = CodeTheme(
        id: "monokai",
        name: "Monokai",
        backgroundColor: Color(hex: "#272822"),
        textColor: Color(hex: "#F8F8F2"),
        keywordColor: Color(hex: "#F92672"),
        stringColor: Color(hex: "#E6DB74"),
        commentColor: Color(hex: "#75715E"),
        numberColor: Color(hex: "#AE81FF"),
        typeColor: Color(hex: "#66D9EF"),
        functionColor: Color(hex: "#A6E22E"),
        operatorColor: Color(hex: "#F92672"),
        attributeColor: Color(hex: "#A6E22E"),
        tagColor: Color(hex: "#F92672"),
        propertyColor: Color(hex: "#A6E22E"),
        lineNumberColor: Color(hex: "#90908A"),
        lineNumberBackground: Color(hex: "#2D2E27"),
        selectionColor: Color(hex: "#49483E")
    )

    static let allThemes: [CodeTheme] = [.xcode, .monokai]
}
