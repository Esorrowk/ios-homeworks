import UIKit
import iOSIntPackage

final class PhotosViewController: UIViewController {
    private let cellReuseIdentifier = PhotosCollectionViewCell.reuseIdentifier
    private let imagesPublisherFacade = ImagePublisherFacade()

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

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Photos"
        view.backgroundColor = .white
        setupView()
        startImagePublishing()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        imagesPublisherFacade.removeSubscription(for: self)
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

    private func startImagePublishing() {
        imagesPublisherFacade.subscribe(self)
        imagesPublisherFacade.addImagesWithTimer(time: 0.5, repeat: 12, userImages: userPhotos())
    }

    private func userPhotos() -> [UIImage] {
        ["post1", "post2", "post3", "post4", "profile"].compactMap { UIImage(named: $0) }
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

extension PhotosViewController: ImageLibrarySubscriber {
    nonisolated func receive(images: [UIImage]) {
        MainActor.assumeIsolated {
            photos = images
            collectionView.reloadData()
        }
    }
}