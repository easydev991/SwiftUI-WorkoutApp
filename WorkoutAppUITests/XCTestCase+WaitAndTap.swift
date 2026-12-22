import XCTest

extension XCTestCase {
    @MainActor
    @discardableResult
    func waitAndTap(timeout: TimeInterval, element: XCUIElement) -> Bool {
        let isElementFound = element.waitForExistence(timeout: timeout)
        if isElementFound {
            element.tapElement()
        }
        return isElementFound
    }

    @MainActor
    func waitAndTapOrFail(timeout: TimeInterval = 3, element: XCUIElement) {
        if !waitAndTap(timeout: timeout, element: element) {
            XCTFail("Не нашли элемент \(element)")
        }
    }

    /// Иногда сервер очень долго отвечает, или картинки долго грузятся, поэтому ждем
    func waitForServerResponse(_ timeout: UInt32 = 5) {
        sleep(timeout)
    }
}
