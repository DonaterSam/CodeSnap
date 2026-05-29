import SwiftUI

/// A TextEditor-based code editor with monospace font and line numbers.
struct CodeEditorView: View {
    @Binding var code: String
    let language: ProgrammingLanguage
    var onCodeChanged: (() -> Void)?

    @State private var lineCount = 1

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Line numbers
            lineNumbersColumn

            // Code editor
            TextEditor(text: $code)
                .font(.system(.body, design: .monospaced))
                .scrollContentBackground(.hidden)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .onChange(of: code) { _, _ in
                    updateLineCount()
                    onCodeChanged?()
                }
                .onAppear {
                    updateLineCount()
                }
        }
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .stroke(Color(.separator), lineWidth: 0.5)
        )
    }

    private var lineNumbersColumn: some View {
        VStack(alignment: .trailing, spacing: 0) {
            ForEach(1...max(lineCount, 1), id: \.self) { number in
                Text("\(number)")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.tertiary)
                    .frame(minWidth: 30, alignment: .trailing)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .padding(.horizontal, 4)
        .background(Color(.quaternarySystemFill))
    }

    private func updateLineCount() {
        lineCount = max(code.components(separatedBy: "\n").count, 1)
    }
}

#Preview {
    CodeEditorView(
        code: .constant("func hello() {\n    print(\"Hello, World!\")\n}\n"),
        language: .swift
    )
    .frame(height: 200)
    .padding()
}
