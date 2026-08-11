public class CurrentUserService: UserService {
    public var user: User

    public init(user: User) {
        self.user = user
    }
}