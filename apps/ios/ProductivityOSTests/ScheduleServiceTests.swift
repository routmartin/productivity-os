import Foundation
import XCTest
@testable import ProductivityOS

final class ScheduleServiceTests: XCTestCase {
    private var mockAPIClient: MockAPIClient!
    private var scheduleService: ScheduleService!

    override func setUp() {
        super.setUp()
        mockAPIClient = MockAPIClient()
        scheduleService = ScheduleService(
            apiClient: mockAPIClient,
            cache: APICache(),
            localStore: ScheduleLocalStore(container: try! ScheduleLocalStore.makeInMemoryContainer()),
            userIdProvider: { "test-user" }
        )
    }

    private var sampleDate: Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 11
        components.day = 12
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    // MARK: - AC-C06: Load Schedule Tests

    func testLoadScheduleSuccess() async throws {
        let scheduleJSON = """
        {
            "date": "2026-11-12",
            "wakeTime": "06:30",
            "targetBedtime": "22:30",
            "projectedBedtime": "22:30",
            "overflowMinutes": 0,
            "phases": [
                {
                    "id": "morning",
                    "title": "Morning Activation",
                    "subtitle": "Rise, hydrate, move",
                    "timeRange": "06:30 – 09:00",
                    "colorTone": "warning"
                }
            ],
            "nodes": [
                {
                    "id": "anchor-wake",
                    "type": "anchor",
                    "phase": "morning",
                    "title": "Wake Up",
                    "order": 1
                }
            ],
            "edges": []
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(scheduleJSON.utf8), 200))
        ]

        let graph = try await scheduleService.loadSchedule(for: sampleDate)

        XCTAssertEqual(graph.date, "2026-11-12")
        XCTAssertEqual(graph.wakeTime, "06:30")
        XCTAssertEqual(graph.targetBedtime, "22:30")
        XCTAssertEqual(graph.phases.count, 1)
        XCTAssertEqual(graph.nodes.count, 1)
        XCTAssertEqual(graph.nodes.first?.id, "anchor-wake")

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.method, "GET")
        XCTAssertEqual(request.path, "/api/v1/schedule/2026-11-12")
    }

    func testLoadScheduleFallsBackToDefaultBlueprintOnNetworkError() async throws {
        mockAPIClient.scriptedResponses = [
            .failure(APIError.networkError("The Internet connection appears to be offline."))
        ]

        let graph = try await scheduleService.loadSchedule(for: sampleDate)

        // Fallback returns empty baseline blueprint
        XCTAssertEqual(graph.date, "2026-11-12")
        XCTAssertEqual(graph.phases.count, 4)
        XCTAssertEqual(graph.nodes.count, 0)
        XCTAssertEqual(graph.edges.count, 0)
        XCTAssertEqual(graph.wakeTime, "06:30")
        XCTAssertEqual(graph.targetBedtime, "22:30")

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.path, "/api/v1/schedule/2026-11-12")
    }

    // MARK: - Schedule Caching

    func testLoadScheduleCachesResponseAndSkipsNetworkOnSecondLoad() async throws {
        let scheduleJSON = """
        {
            "date": "2026-11-12",
            "wakeTime": "06:30",
            "targetBedtime": "22:30",
            "projectedBedtime": "22:30",
            "overflowMinutes": 0,
            "phases": [],
            "nodes": [
                {
                    "id": "cached-node",
                    "type": "habit",
                    "phase": "morning",
                    "title": "Cached Habit",
                    "order": 1
                }
            ],
            "edges": []
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(scheduleJSON.utf8), 200)),
            .failure(APIError.networkError("Should not be called"))
        ]

        let first = try await scheduleService.loadSchedule(for: sampleDate)
        let second = try await scheduleService.loadSchedule(for: sampleDate)

        XCTAssertEqual(first.nodes.first?.id, "cached-node")
        XCTAssertEqual(second.nodes.first?.id, "cached-node")
        // A second load for the same date must not hit the network.
        XCTAssertEqual(mockAPIClient.recordedRequests.count, 1)
    }

    func testToggleHabitEvictsCachedSchedule() async throws {
        let scheduleJSON = """
        {
            "date": "2026-11-12",
            "wakeTime": "06:30",
            "targetBedtime": "22:30",
            "projectedBedtime": "22:30",
            "overflowMinutes": 0,
            "phases": [],
            "nodes": [
                {
                    "id": "cached-node",
                    "type": "habit",
                    "phase": "morning",
                    "title": "Cached Habit",
                    "order": 1
                }
            ],
            "edges": []
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(scheduleJSON.utf8), 200))
        ]
        _ = try await scheduleService.loadSchedule(for: sampleDate)
        XCTAssertEqual(mockAPIClient.recordedRequests.count, 1)

        let habitUUID = UUID()
        let responseJSON = """
        {
            "habitId": "\(habitUUID.uuidString)",
            "completed": true,
            "streak": 1,
            "history": [],
            "updatedEdges": [],
            "projectedBedtime": "22:30",
            "overflowMinutes": 0
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(responseJSON.utf8), 200)),
            .success((Data(scheduleJSON.utf8), 200))
        ]
        _ = try await scheduleService.toggleHabit(habitId: habitUUID, for: sampleDate)

        // Mutation evicted the cache, so reload must fetch again.
        _ = try await scheduleService.loadSchedule(for: sampleDate)

        let getRequests = mockAPIClient.recordedRequests.filter { $0.method == "GET" }
        XCTAssertEqual(getRequests.count, 2)
    }

    func testLoadSchedulePersistsToLocalStoreAndSurvivesServiceRecreation() async throws {
        let container = try ScheduleLocalStore.makeInMemoryContainer()
        let store = ScheduleLocalStore(container: container)
        let userId = "persist-user"
        let scheduleJSON = """
        {
            "date": "2026-11-12",
            "wakeTime": "06:30",
            "targetBedtime": "22:30",
            "projectedBedtime": "22:30",
            "overflowMinutes": 0,
            "phases": [],
            "nodes": [
                {
                    "id": "persisted-node",
                    "type": "habit",
                    "phase": "morning",
                    "title": "Persisted Habit",
                    "order": 1
                }
            ],
            "edges": []
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(scheduleJSON.utf8), 200)),
            .failure(APIError.networkError("Should not refetch from network"))
        ]

        let firstService = ScheduleService(
            apiClient: mockAPIClient,
            cache: APICache(),
            localStore: store,
            userIdProvider: { userId }
        )
        let first = try await firstService.loadSchedule(for: sampleDate)
        XCTAssertEqual(first.nodes.first?.id, "persisted-node")
        XCTAssertEqual(mockAPIClient.recordedRequests.count, 1)

        // Simulate an app relaunch: brand-new service + fresh in-memory cache,
        // same persistent store. Data must come from disk, not the network.
        let relaunchedService = ScheduleService(
            apiClient: mockAPIClient,
            cache: APICache(),
            localStore: store,
            userIdProvider: { userId }
        )
        let second = try await relaunchedService.loadSchedule(for: sampleDate)
        XCTAssertEqual(second.nodes.first?.id, "persisted-node")
        XCTAssertEqual(mockAPIClient.recordedRequests.count, 1)
    }

    func testLocalStoreIsScopedPerUser() async throws {
        let store = ScheduleLocalStore(container: try ScheduleLocalStore.makeInMemoryContainer())
        let payload = Data("schedule".utf8)

        await store.save(payload, userId: "user-a", date: "2026-11-12")

        let userA = await store.load(userId: "user-a", date: "2026-11-12")
        let userB = await store.load(userId: "user-b", date: "2026-11-12")
        XCTAssertNotNil(userA)
        XCTAssertNil(userB)
    }

    func testCreateSampleBlueprintContainsFixtureData() {
        let graph = ScheduleService.createSampleBlueprint(for: "2026-11-12")
        XCTAssertEqual(graph.phases.count, 4)
        XCTAssertEqual(graph.nodes.count, 16)
        XCTAssertEqual(graph.edges.count, 15)
        XCTAssertEqual(graph.wakeTime, "06:30")
        XCTAssertEqual(graph.targetBedtime, "22:30")
    }

    func testLoadScheduleThrowsOnUnauthorized() async throws {
        mockAPIClient.scriptedResponses = [
            .failure(APIError.unauthorized(code: "token_expired", message: nil))
        ]

        do {
            _ = try await scheduleService.loadSchedule(for: sampleDate)
            XCTFail("Expected unauthorized error to be rethrown")
        } catch let error as APIError {
            if case .unauthorized = error {
                // expected
            } else {
                XCTFail("Expected .unauthorized, got \(error)")
            }
        }
    }

    // MARK: - AC-C07: Toggle Habit Tests

    func testToggleHabitSendsCorrectEndpointAndPayload() async throws {
        let habitUUID = UUID()
        let responseJSON = """
        {
            "habitId": "\(habitUUID.uuidString)",
            "completed": true,
            "streak": 13,
            "history": [
                { "date": "2026-11-12", "completed": true }
            ],
            "updatedEdges": [
                {
                    "id": "e-test",
                    "fromNodeId": "\(habitUUID.uuidString)",
                    "toNodeId": "next-node",
                    "type": "sequential",
                    "active": true
                }
            ],
            "projectedBedtime": "22:30",
            "overflowMinutes": 0
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(responseJSON.utf8), 200))
        ]

        let response = try await scheduleService.toggleHabit(habitId: habitUUID, for: sampleDate)

        XCTAssertEqual(response.habitId, habitUUID)
        XCTAssertTrue(response.completed)
        XCTAssertEqual(response.streak, 13)
        XCTAssertEqual(response.history.count, 1)
        XCTAssertEqual(response.updatedEdges.count, 1)

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.method, "POST")
        XCTAssertEqual(request.path, "/api/v1/schedule/habits/\(habitUUID.uuidString.lowercased())/toggle")

        // Body must carry date
        let body = try XCTUnwrap(request.body)
        let decodedBody = try JSONDecoder().decode(ToggleHabitRequestBody.self, from: body)
        XCTAssertEqual(decodedBody.date, "2026-11-12")
    }

    // MARK: - AC-C08: Add Step & Delete Step Tests

    func testAddStepCorrectlySerializesPayloadAndReturnsNode() async throws {
        let nodeUUID = UUID()
        let responseJSON = """
        {
            "id": "\(nodeUUID.uuidString)",
            "type": "habit",
            "phase": "morning",
            "title": "Cold Brew & Sunlight",
            "subtitle": "Morning stack",
            "durationMinutes": 20,
            "streak": 1,
            "completed": false,
            "order": 5
        }
        """
        mockAPIClient.scriptedResponses = [
            .success((Data(responseJSON.utf8), 201))
        ]

        let payload = AddStepPayload(
            phaseId: .morning,
            type: .habit,
            title: "Cold Brew & Sunlight",
            subtitle: "Morning stack",
            totalMinutes: 20,
            iconName: "cup.and.saucer.fill"
        )

        let createdNode = try await scheduleService.addStep(payload, for: sampleDate)

        XCTAssertEqual(createdNode.id, nodeUUID.uuidString)
        XCTAssertEqual(createdNode.title, "Cold Brew & Sunlight")
        XCTAssertEqual(createdNode.durationMinutes, 20)

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.method, "POST")
        XCTAssertEqual(request.path, "/api/v1/schedule/steps")

        let body = try XCTUnwrap(request.body)
        let decodedBody = try JSONDecoder().decode(AddScheduleStepRequestBody.self, from: body)
        XCTAssertEqual(decodedBody.date, "2026-11-12")
        XCTAssertEqual(decodedBody.phase, "morning")
        XCTAssertEqual(decodedBody.type, "habit")
        XCTAssertEqual(decodedBody.title, "Cold Brew & Sunlight")
        XCTAssertEqual(decodedBody.durationMinutes, 20)
        XCTAssertEqual(decodedBody.iconName, "cup.and.saucer.fill")
    }

    func testDeleteStepSendsDeleteRequest() async throws {
        mockAPIClient.scriptedResponses = [
            .success((Data(), 204))
        ]

        let stepId = "custom-node-1234"
        try await scheduleService.deleteStep(id: stepId)

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.method, "DELETE")
        XCTAssertEqual(request.path, "/api/v1/schedule/steps/custom-node-1234")
    }

    // MARK: - AC-010 & AC-011: Update Schedule Step Tests

    func testUpdateStepSuccessEncodesPayloadAndSendsPutRequest() async throws {
        let stepId = "e2a1b9c3-4d5e-6f7a-8b9c-0d1e2f3a4b5c"
        let updatedNodeJSON = """
        {
            "id": "\(stepId)",
            "type": "task",
            "phase": "deep-focus",
            "title": "Deep Focus Architecture & System Design",
            "subtitle": "High cognitive load · Core DB schema",
            "time": "09:30",
            "durationMinutes": 90,
            "totalMinutes": 90,
            "notes": "Ensure all FK constraints and indexes are covered.",
            "order": 6
        }
        """

        mockAPIClient.scriptedResponses = [
            .success((Data(updatedNodeJSON.utf8), 200))
        ]

        let payload = UpdateStepPayload(
            title: "Deep Focus Architecture & System Design",
            subtitle: "High cognitive load · Core DB schema",
            phaseId: .deepFocus,
            timeSlot: "09:30",
            durationMinutes: 90,
            notes: "Ensure all FK constraints and indexes are covered.",
            iconName: "brain.head.profile"
        )

        let result = try await scheduleService.updateStep(id: stepId, payload: payload, for: sampleDate)

        XCTAssertEqual(result.id, stepId)
        XCTAssertEqual(result.title, "Deep Focus Architecture & System Design")
        XCTAssertEqual(result.phase, .deepFocus)
        XCTAssertEqual(result.durationMinutes, 90)
        XCTAssertEqual(result.notes, "Ensure all FK constraints and indexes are covered.")

        let request = try XCTUnwrap(mockAPIClient.recordedRequests.first)
        XCTAssertEqual(request.method, "PUT")
        XCTAssertEqual(request.path, "/api/v1/schedule/steps/\(stepId)")

        let body = try XCTUnwrap(request.body)
        let decodedBody = try JSONDecoder().decode(UpdateScheduleStepRequestBody.self, from: body)
        XCTAssertEqual(decodedBody.title, "Deep Focus Architecture & System Design")
        XCTAssertEqual(decodedBody.subtitle, "High cognitive load · Core DB schema")
        XCTAssertEqual(decodedBody.phase, "deep-focus")
        XCTAssertEqual(decodedBody.timeSlot, "09:30")
        XCTAssertEqual(decodedBody.durationMinutes, 90)
        XCTAssertEqual(decodedBody.notes, "Ensure all FK constraints and indexes are covered.")
        XCTAssertEqual(decodedBody.iconName, "brain.head.profile")
        XCTAssertEqual(decodedBody.date, "2026-11-12")
    }

    func testUpdateStepPropagatesAnchorRejectionError() async throws {
        let errorJSON = """
        {
            "code": "ANCHOR_UPDATE_NOT_ALLOWED",
            "message": "Anchor node update is not allowed",
            "traceId": "7f8a9b0c"
        }
        """

        mockAPIClient.scriptedResponses = [
            .failure(APIError(statusCode: 400, data: Data(errorJSON.utf8)))
        ]

        let payload = UpdateStepPayload(
            title: "Modified Wake Anchor",
            durationMinutes: 30
        )

        do {
            _ = try await scheduleService.updateStep(id: "anchor-wake", payload: payload, for: sampleDate)
            XCTFail("Expected anchor update rejection error")
        } catch let error as APIError {
            XCTAssertEqual(error.errorCode, "ANCHOR_UPDATE_NOT_ALLOWED")
        }
    }
}
