public protocol LoginFactory {
    func makeLoginInspector() -> LoginInspector
}