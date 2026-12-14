import Foundation
import HealthKit
import Testing
@testable import Run_Map

struct ExploreExamplesTests {
    @Test func samplesAreUsefulWithoutHealthData() {
        let now = Date()
        let routes = ExploreExamples.routes(now: now)
        #expect(routes.count == 5)
        #expect(Set(routes.map(\.date)).count == routes.count)
        #expect(routes.contains { $0.workoutType == .running })
        #expect(routes.contains { $0.workoutType == .walking })
        for route in routes {
            #expect(route.sourceWorkoutID == nil)
            #expect(route.date <= now)
            #expect(route.durationSec > 0)
            #expect(route.distanceKm > 1)
            #expect(route.averageSpeedKmH.isFinite)
        }
    }
}
