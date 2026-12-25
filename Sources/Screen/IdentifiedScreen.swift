/// A screen that uses its `id` as the only screen trait by default.
///
/// Choose a stable ID so that a new instance can find the same screen.
/// An array ID preserves order and duplicates. A set ID compares by membership.
/// A chat can use an array to distinguish the room ID from the chat ID.
///
/// ```swift
/// var id: [Int] {
///     [roomID, chatID]
/// }
/// ```
///
/// For class-based screens, provide an explicit ID to match across instances.
/// If you implement `traits` yourself, the screen key uses those traits instead.
///
/// - SeeAlso: `ScreenKey`
public protocol IdentifiedScreen: Screen, Identifiable { }

extension IdentifiedScreen {

    public var traits: Set<AnyHashable> {
        [id]
    }
}
