import SwiftUI
import MapKit
import HealthKit

enum ExploreExamples {
    static let berlin = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 52.516, longitude: 13.387),
        span: MKCoordinateSpan(latitudeDelta: 0.036, longitudeDelta: 0.047)
    )

    // Illustrative loops around central Berlin, independent of anyone's GPS history.
    static func routes(now: Date = Date()) -> [Route] {
        let loops: [[(Double, Double)]] = [
            [(52.5163,13.3777),(52.5174,13.3891),(52.5122,13.3899),(52.5116,13.3815),(52.5113,13.3763),(52.5163,13.3777)],
            [(52.5174,13.3891),(52.5189,13.3993),(52.5197,13.4021),(52.5161,13.4054),(52.5144,13.4009),(52.5139,13.3953),(52.5136,13.3898),(52.5174,13.3891)],
            [(52.5163,13.3777),(52.5158,13.3684),(52.5182,13.3678),(52.5214,13.3697),(52.5221,13.3752),(52.5187,13.3763),(52.5163,13.3777)],
            [(52.5174,13.3891),(52.5213,13.3883),(52.5234,13.3878),(52.5238,13.3942),(52.5217,13.3965),(52.5189,13.3993),(52.5174,13.3891)],
            [(52.5116,13.3815),(52.5076,13.3811),(52.5084,13.3906),(52.5091,13.3975),(52.5128,13.3968),(52.5122,13.3899),(52.5116,13.3815)]
        ]
        return loops.enumerated().map { index, loop in
            Route(coordinates: loop.map { CLLocationCoordinate2D(latitude: $0.0, longitude: $0.1) },
                  date: now.addingTimeInterval(-Double(index) * 86400),
                  workoutType: index.isMultiple(of: 2) ? .walking : .running,
                  durationSec: index.isMultiple(of: 2) ? 1800 : 960)
        }
    }
}

struct ExplorePrivacyLink: View {
    var body: some View {
        Link(destination: URL(string: "https://github.com/chris-kremer/mapping_app/blob/main/PRIVACY.md")!) {
            Label("Privacy Policy", systemImage: "hand.raised")
        }
    }
}

struct OnboardingView: View {
    enum Choice { case planner, samples, health }
    let choose: (Choice) -> Void

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Image(systemName: "map.fill")
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundStyle(.teal, .blue)
                        .accessibilityHidden(true)
                    Text("Run Map").font(.largeTitle.bold())
                    Text("Plan a walk or run, see where you’ve been and discover new streets.")
                        .font(.title3)
                    VStack(spacing: 12) {
                        option("Plan a route", "Tap points on the map, check the distance and save your plan.", "point.topleft.down.curvedto.point.bottomright.up.fill", .planner)
                        option("Try sample routes", "Explore five Berlin routes and compare walking and running stats.", "map", .samples)
                        option("Connect Apple Health", "See your own runs and walks with recorded routes on one map.", "heart", .health)
                    }
                    Text("Health and location are optional. Tap + on the map for tools, statistics and settings.")
                        .font(.footnote).foregroundStyle(.secondary)
                    ExplorePrivacyLink().font(.footnote)
                }
                .frame(maxWidth: 480)
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
    }

    private func option(_ title: String, _ detail: String, _ icon: String, _ choice: Choice) -> some View {
        Button { choose(choice) } label: {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.title2).frame(width: 30).foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 5) {
                    Text(title).font(.headline)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(.secondary)
            }
            .padding(16)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(detail)
    }
}

struct NoWorkoutsView: View {
    var title: String
    var message: String
    var planRoute: () -> Void
    var importWorkouts: () -> Void
    var connectDevice: () -> Void
    var loadDemoAndDismiss: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Image(systemName: "figure.walk.motion")
                        .font(.system(size: 64)).foregroundStyle(.blue)
                    Text(title).font(.title.bold())
                    Text(message)
                    Button("Plan a route", action: planRoute).buttonStyle(.borderedProminent)
                    Button("Try sample routes", action: loadDemoAndDismiss).buttonStyle(.bordered)
                    Button("Import Routes or Backup", action: importWorkouts)
                    Button("Device Sync", action: connectDevice)
                    ExplorePrivacyLink().font(.footnote)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: 480)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
    }
}
