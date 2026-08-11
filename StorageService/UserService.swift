public protocol UserService {
    var user: User { get set }
    func getUser(login: String) -> User?
}

public extension UserService {
    func getUser(login: String) -> User? {
        login == user.login ? user : nil
    }
}