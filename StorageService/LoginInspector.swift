public struct LoginInspector: LoginViewControllerDelegate {
    public init() {}

    public func check(login: String, password: String) -> Bool {
        Checker.shared.check(login: login, password: password)
    }
}