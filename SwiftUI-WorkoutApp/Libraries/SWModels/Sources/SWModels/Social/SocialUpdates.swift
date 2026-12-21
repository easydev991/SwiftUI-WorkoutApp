import Foundation

/// Социальные обновления главного пользователя: профиль, друзья, заявки в друзья и черный список
public struct SocialUpdates: Sendable {
    public let user: UserResponse
    public let friends: [UserResponse]
    public let friendRequests: [UserResponse]
    // swiftlint:disable:next inclusive_language
    public let blacklist: [UserResponse]

    public init(
        user: UserResponse,
        friends: [UserResponse],
        friendRequests: [UserResponse],
        // swiftlint:disable:next inclusive_language
        blacklist: [UserResponse]
    ) {
        self.user = user
        self.friends = friends
        self.friendRequests = friendRequests
        self.blacklist = blacklist
    }
}
