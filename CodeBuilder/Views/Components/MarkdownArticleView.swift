//
//  MarkdownArticleView.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 9/24/24.
//

import SwiftUI
import MarkdownUI
import os

/// Shows a bundled Markdown article (learning articles and resume tips).
struct MarkdownArticleView: View {
    let articleTitle: String

    var body: some View {
        ScrollView {
            // display the markdown content or a fallback message
            if let content = Self.loadMarkdown(for: articleTitle) {
                Markdown(content)
                    .textSelection(.enabled)
                    .padding()
                    .frame(maxWidth: 720, alignment: .leading)
                    .frame(maxWidth: .infinity)
            } else {
                ContentUnavailableView(
                    "Article Unavailable",
                    systemImage: "doc.questionmark",
                    description: Text("This article couldn't be loaded.")
                )
            }
        }
        .navigationTitle(articleTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Loads the bundled `.md` file whose name is the title without spaces.
    static func loadMarkdown(for title: String) -> String? {
        let fileName = title.replacingOccurrences(of: " ", with: "") + ".md"
        guard let fileURL = Bundle.main.url(forResource: fileName, withExtension: nil) else {
            Logger.app.error("Markdown file not found: \(fileName)")
            return nil
        }
        return try? String(contentsOf: fileURL, encoding: .utf8)
    }
}

#Preview {
    NavigationStack {
        MarkdownArticleView(articleTitle: "Hello World")
    }
}
