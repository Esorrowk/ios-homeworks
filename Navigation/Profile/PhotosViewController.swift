import UIKit
import QuartzCore
import iOSIntPackage

final class PhotosViewController: UIViewController {
    private let cellReuseIdentifier = PhotosCollectionViewCell.reuseIdentifier
    private let imageProcessor = ImageProcessor()

    // Замеры времени обработки 5 изображений (post1, post2, post3, post4, profile)
    // фильтром CoreImage (CIFilter) через ImageProcessor.processImagesOnThread
    // на симуляторе iPhone 17 (iOS 26.1), Debug-сборка (результаты в консоли):
    //   qos = .userInteractive  + .noir                       -> ~0.25 с
    //   qos = .userInitiated    + .chrome                     -> ~0.24–0.25 с
    //   qos = .utility          + .sepia(intensity: 0.8)      -> ~0.23 с
    //   qos = .background       + .gaussianBlur(radius: 4.0)  -> ~1.2 с
    // Вывод: при «лёгких» фильтрах время почти одинаково независимо от qos,
    // а самым медленным оказался gaussianBlur(radius: 4.0), т.к. основной вклад
    // вносит сложность самого фильтра, а не приоритет фонового потока.

    private var photos: [UIImage] = []

    private lazy var collectionView: UICollectionView = {
        let spacing: CGFloat = 8
        let columns: CGFloat = 3
        let itemSize = (view.bounds.width - spacing * (columns + 1)) / columns

        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: itemSize, height: itemSize)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .white
        collectionView.dataSource = self
        collectionView.register(PhotosCollectionViewCell.self, forCellWithReuseIdentifier: cellReuseIdentifier)
        return collectionView
    }()

    private var testSteps: [(qos: QualityOfService, filter: ColorFilter, title: String)] = []
    private var testStepIndex = 0
    private var sourcePhotos: [UIImage] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Photos"
        view.backgroundColor = .white
        setupView()
        photos = userPhotos()
        collectionView.reloadData()
        startProcessingTest()
    }

    private func setupView() {
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func userPhotos() -> [UIImage] {
        ["post1", "post2", "post3", "post4", "profile"].compactMap { UIImage(named: $0) }
    }

    private func startProcessingTest() {
        testSteps = [
            (qos: .userInteractive, filter: .noir, title: "qos = .userInteractive, filter = .noir"),
            (qos: .userInitiated, filter: .chrome, title: "qos = .userInitiated, filter = .chrome"),
            (qos: .utility, filter: .sepia(intensity: 0.8), title: "qos = .utility, filter = .sepia(intensity: 0.8)"),
            (qos: .background, filter: .gaussianBlur(radius: 4.0), title: "qos = .background, filter = .gaussianBlur(radius: 4.0)")
        ]
        sourcePhotos = userPhotos()
        runNextProcessingStep()
    }

    private func runNextProcessingStep() {
        guard testStepIndex < testSteps.count else {
            return
        }
        let step = testSteps[testStepIndex]
        testStepIndex += 1

        let startTime = CACurrentMediaTime()
        imageProcessor.processImagesOnThread(
            sourceImages: sourcePhotos,
            filter: step.filter,
            qos: step.qos
        ) { [weak self] cgImages in
            let elapsedTime = CACurrentMediaTime() - startTime
            let processedImages = cgImages.compactMap { $0.map { UIImage(cgImage: $0) } }

            DispatchQueue.main.async {
                guard let self else { return }
                self.photos = processedImages
                self.collectionView.reloadData()
                NSLog("IMAGE PROCESSING: %@ -> %.4f sec", step.title, elapsedTime)
                self.runNextProcessingStep()
            }
        }
    }
}

extension PhotosViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        photos.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: cellReuseIdentifier, for: indexPath) as! PhotosCollectionViewCell
        cell.photoImageView.image = photos[indexPath.item]
        return cell
    }
}