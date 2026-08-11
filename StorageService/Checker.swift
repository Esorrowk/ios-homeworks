public final class Checker {
    public static let shared = Checker()

    private let login = "user"
    private let password = "password"

    private init() {}

    public func check(login: String, password: String) -> Bool {
        login == self.login && password == self.password
    }
}