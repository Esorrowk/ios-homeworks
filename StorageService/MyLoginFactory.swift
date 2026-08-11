public struct MyLoginFactory: LoginFactory {
    public init() {}

    public func makeLoginInspector() -> LoginInspector {
        LoginInspector()
    }
}