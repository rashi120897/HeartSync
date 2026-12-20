import Core
import Foundation
import Testing

@testable import Networking

@Suite(.serialized)
struct NetworkingAPITests {
    @Test func sendDecodesSuccessfulJSON() async throws {
        MockURLProtocol.setStub(
            .init(
                statusCode: 200,
                data: Data(#"{"title":"Desk","id":"AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE"}"#.utf8)
            )
        )
        defer { MockURLProtocol.setStub(nil) }

        let dto: ItemDTO = try await makeClient().send(Endpoint(path: "items/1"))

        #expect(dto.title == "Desk")
        #expect(dto.id == UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE"))
    }

    @Test func sendMapsHTTPError() async throws {
        MockURLProtocol.setStub(.init(statusCode: 503, data: Data()))
        defer { MockURLProtocol.setStub(nil) }

        let client = try makeClient()
        await #expect(throws: AppError.httpStatus(503)) {
            let _: ItemDTO = try await client.send(Endpoint(path: "items"))
        }
    }

    @Test func sendMapsDecodingFailure() async throws {
        MockURLProtocol.setStub(.init(statusCode: 200, data: Data(#"{"unexpected":true}"#.utf8)))
        defer { MockURLProtocol.setStub(nil) }

        let client = try makeClient()
        await #expect(throws: AppError.decodingFailed) {
            let _: ItemDTO = try await client.send(Endpoint(path: "items/1"))
        }
    }

    @Test func fetchItemsMapsDTOToDomain() async throws {
        MockURLProtocol.setStub(
            .init(
                statusCode: 200,
                data: Data(
                    #"[{"id":"AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE","title":"Desk"}]"#.utf8
                )
            )
        )
        defer { MockURLProtocol.setStub(nil) }

        let repository = RemoteItemRepository(client: try makeClient())
        let items = try await repository.fetchItems()

        #expect(items.count == 1)
        #expect(items[0].title == "Desk")
        #expect(items[0].id == UUID(uuidString: "AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE"))
    }

    private func makeClient() throws -> URLSessionAPIClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        guard let baseURL = URL(string: "https://api.debug.example.com") else {
            throw AppError.invalidConfiguration("Invalid test base URL.")
        }
        return URLSessionAPIClient(
            baseURL: baseURL,
            session: URLSession(configuration: configuration)
        )
    }
}
