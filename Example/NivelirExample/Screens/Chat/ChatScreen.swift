import UIKit
import Nivelir

struct ChatScreen: IdentifiedScreen {

    let roomID: Int
    let chatID: Int

    var id: [Int] {
        [roomID, chatID]
    }

    func build(navigator: ScreenNavigator) -> UIViewController {
        ChatViewController(
            roomID: roomID,
            chatID: chatID,
            screenKey: key,
            screenNavigator: navigator
        )
    }
}
