import Foundation

/// Zentrale Hashable-Werte für `NavigationLink(value:)` im Pläne-Tab.
/// Alle `.navigationDestination(for:)`-Modifier landen am Root von PlansHubView,
/// damit verschachtelte Detail-Views zuverlässig pushen.

enum PlansHub: Hashable {
    case exercises
    case templates
    case plans
}

/// "Training starten"-Sprung aus WorkoutDetailView in den WorkoutPlayer.
struct NavigateToPlayer: Hashable {
    let workout: Workout
}
