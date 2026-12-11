//
//  ResumeView.swift
//  CodeBuilder
//
//  Created by Miro Gohacki on 9/24/24.
//

import SwiftUI

struct ResumeView: View {
    // list of articles to display
    let articles = [
        "Resume Topics",
        "How to Write a Cover Letter",
        "STAR Bullet Point Method",
        "Cover Letter Header Example",
        "Questions for the Interviewer",
        "Resume Header",
        "Common Behavioral Interview Questions",
        "Common Technical Interview Questions"
    ]

    var body: some View {
        List(articles, id: \.self) { article in
            NavigationLink {
                MarkdownArticleView(articleTitle: article)
            } label: {
                Text(article)
                    .font(.headline)
            }
        }
        .scrollContentBackground(.hidden) // hides the default list background
        .navigationTitle("Resume Tips")
        .applyBackgroundGradient()
    }
}
