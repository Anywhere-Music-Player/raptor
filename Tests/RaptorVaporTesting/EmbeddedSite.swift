//
// EmbeddedSite.swift
// RaptorVapor
// https://raptor.build
// See LICENSE for license information.
//

import Foundation
import Testing
@testable import RaptorVapor

@Suite("Embedded Site Tests")
struct EmbeddedSiteTests {
    @Test("Configures rendering without registering routes")
    func configuresRenderingWithoutRoutes() async throws {
        let application = try await Application.make(.testing, .singleton)

        do {
            let routeCount = application.routes.all.count
            let middlewareCount = application.middleware.resolve().count
            application.configureEmbeddedRaptorSite(EmbeddedTestSite())

            #expect(application.routes.all.count == routeCount)
            #expect(application.middleware.resolve().count == middlewareCount)
            #expect(application.site.posts.isEmpty)

            let request = Request(
                application: application,
                method: .GET,
                url: URI(path: "/embedded"),
                on: application.eventLoopGroup.next()
            )
            let response = try request.render(EmbeddedTestPage())
            let html = try #require(response.body.string)

            #expect(response.status == .ok)
            #expect(html.contains("Embedded content"))

            try await application.asyncShutdown()
        } catch {
            try? await application.asyncShutdown()
            throw error
        }
    }
}

private struct EmbeddedTestSite: Site {
    let name = "Embedded"
    let url = URL(string: "https://example.com")!
    let homePage = EmbeddedTestPage()
    let layout = EmbeddedTestLayout()
    let prettifyHTML = false
}

private struct EmbeddedTestPage: Page {
    let title = "Embedded"

    var body: some HTML {
        Text("Embedded content")
    }
}

private struct EmbeddedTestLayout: Layout {
    var body: some Document {
        EmbeddedTestDocument(content: content)
    }
}

private struct EmbeddedTestDocument<Content: HTML>: Document {
    let content: Content

    func render() -> Markup {
        content.render()
    }
}
