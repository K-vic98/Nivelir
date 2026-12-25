import UIKit
import Nivelir

struct ChatListScreen: IdentifiedScreen {

    let roomID: Int
    let screens: Screens

    var id: Int {
        roomID
    }

    func build(navigator: ScreenNavigator) -> UIViewController {
        ChatListViewController(
            roomID: roomID,
            screens: screens,
            screenKey: key,
            screenNavigator: navigator
        )
    }
}
