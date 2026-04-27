import UIKit

final class ProfileHeaderView: UIView {
    private var statusText = ""

    private let avatarImageView: UIImageView = {
        
        let imageView = UIImageView()
        
        imageView.image = UIImage(named: "profile")
        imageView.tintColor = .systemGray3
        imageView.backgroundColor = .white
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 50
        imageView.layer.borderWidth = 3
        imageView.layer.borderColor = UIColor.white.cgColor
        imageView.contentMode = .scaleAspectFill
        
        return imageView
    }()

    private let fullNameLabel: UILabel = {
        let label = UILabel()
        
        label.text = "Chip leader"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .black
        
        return label
    }()

    private let statusLabel: UILabel = {
        
        let label = UILabel()
        label.text = "Waiting for something..."
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .gray
        
        return label
    }()

    private let statusTextField: UITextField = {
        let textField = UITextField()
        
        textField.placeholder = "Set your status"
        textField.font = .systemFont(ofSize: 15, weight: .regular)
        textField.textColor = .black
        textField.backgroundColor = .white
        textField.layer.cornerRadius = 12
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.black.cgColor
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        
        return textField
    }()

    private let setStatusButton: UIButton = {
        let button = UIButton(type: .system)
        
        button.setTitle("Show status", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 4
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 4, height: 4)
        button.layer.shadowRadius = 4
        button.layer.shadowOpacity = 0.7
        
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let sideInset: CGFloat = 16
        let avatarSize: CGFloat = 100
        let topInset = safeAreaInsets.top + 16

        avatarImageView.frame = CGRect(x: sideInset, y: topInset, width: avatarSize, height: avatarSize)

        let textX = avatarImageView.frame.maxX + 16
        let textWidth = bounds.width - textX - sideInset

        fullNameLabel.frame = CGRect(x: textX, y: topInset + 11, width: textWidth, height: 24)
        statusLabel.frame = CGRect(x: textX, y: fullNameLabel.frame.maxY + 14, width: textWidth, height: 18)

        statusTextField.frame = CGRect(
            x: sideInset,
            y: avatarImageView.frame.maxY + 16,
            width: bounds.width - sideInset * 2,
            height: 40
        )

        setStatusButton.frame = CGRect(
            x: sideInset,
            y: statusTextField.frame.maxY + 16,
            width: bounds.width - sideInset * 2,
            height: 50
        )
    }

    private func setupView() {
        addSubview(avatarImageView)
        addSubview(fullNameLabel)
        addSubview(statusLabel)
        addSubview(statusTextField)
        addSubview(setStatusButton)

        statusTextField.addTarget(self, action: #selector(statusTextChanged(_:)), for: .editingChanged)
        setStatusButton.addTarget(self, action: #selector(buttonPressed), for: .touchUpInside)
    }

    @objc
    private func statusTextChanged(_ textField: UITextField) {
        statusText = textField.text ?? ""
    }

    @objc
    private func buttonPressed() {
        if !statusText.isEmpty {
            statusLabel.text = statusText
        }
        print(statusLabel.text ?? "")
    }
}
