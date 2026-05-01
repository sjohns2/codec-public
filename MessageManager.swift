import Combine
import ConvexMobile
import Foundation

final class MessageManager: ObservableObject {
    @Published var messages: [Message] = []

    private let client = ConvexService.shared.client
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Subscriptions

    func subscribe(to frequency: String) {
        cancellables.removeAll()

        client.subscribe(
            to: "messages:getByFrequency",
            with: ["frequency": frequency],
            yielding: [Message].self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    print("[MessageManager] Subscription error: \(error)")
                }
            },
            receiveValue: { [weak self] messages in
                self?.messages = messages
            }
        )
        .store(in: &cancellables)
    }

    func unsubscribe() {
        cancellables.removeAll()
    }

    // MARK: - Mutations

    func sendMessage(
        transcript: String,
        textContent: String? = nil,
        audioFileId: String?,
        duration: Double,
        frequency: String,
        senderId: String,
        isAiResponse: Bool = false
    ) async throws {
        var args: [String: ConvexEncodable?] = [
            "senderId": senderId,
            "frequency": frequency,
            "transcript": transcript,
            "duration": duration,
            "isAiResponse": isAiResponse,
        ]
        if let audioFileId {
            args["audioFileId"] = audioFileId
        }
        if let textContent {
            args["textContent"] = textContent
        }
        try await client.mutation("messages:send", with: args)
    }

    /// Sends a message to an AI frequency via the openClaw:sendMessage mutation.
    /// This mutation saves the user message AND schedules the AI relay in one call.
    func relayToOpenClaw(
        message: String,
        frequency: String,
        senderId: String
    ) async throws {
        try await client.mutation("openClaw:sendMessage", with: [
            "message": message,
            "frequency": frequency,
            "senderId": senderId,
        ])
    }

    // MARK: - Queries

    /// Fetches the download URL for an audio file stored in Convex storage.
    /// Uses subscribe+first pattern since the SDK has no one-shot query method.
    func getAudioUrl(storageId: String) async throws -> URL {
        let urlString: String? = try await withCheckedThrowingContinuation { continuation in
            var cancellable: AnyCancellable?
            cancellable = client.subscribe(
                to: "messages:getAudioUrl",
                with: ["storageId": storageId],
                yielding: String?.self
            )
            .first()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        continuation.resume(throwing: error)
                    }
                    _ = cancellable
                },
                receiveValue: { value in
                    continuation.resume(returning: value)
                }
            )
        }
        guard let urlString, let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        return url
    }
}
