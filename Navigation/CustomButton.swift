import UIKit

final class CustomButton: UIButton {

    private var action: (() -> Void)?

    init(
        title: String,
        titleColor: UIColor = .systemBlue,
        backgroundColor: UIColor = .clear,
        cornerRadius: CGFloat = 0,
        titleFont: UIFont? = nil,
        clipsToBounds: Bool = false,
        action: @escaping () -> Void
    ) {
        self.action = action
        super.init(frame: .zero)
        self.setTitle(title, for: .normal)
        self.setTitleColor(titleColor, for: .normal)
        self.titleLabel?.font = titleFont
        self.backgroundColor = backgroundColor
        self.layer.cornerRadius = cornerRadius
        self.clipsToBounds = clipsToBounds
        self.translatesAutoresizingMaskIntoConstraints = false
        self.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc
    private func buttonTapped() {
        action?()
    }
}