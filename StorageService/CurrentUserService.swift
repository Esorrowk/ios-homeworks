public class CurrentUserService: UserService {
    private let user: User

    public init(user: User) {
        self.user = user
    }

    public func getUser(login: String) -> User? {
        login == user.login ? user : nil
    }
}