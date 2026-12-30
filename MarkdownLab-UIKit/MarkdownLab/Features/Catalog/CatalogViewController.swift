import UIKit

/// The dashboard: every registered library.
final class CatalogViewController: UIViewController {
  private let registry: RendererRegistry
  var onSelect: ((RendererEntry) -> Void)?
  var onOpenRepository: ((URL) -> Void)?

  private lazy var collectionView = UICollectionView(
    frame: .zero, collectionViewLayout: makeLayout())
  private lazy var dataSource = makeDataSource()

  init(registry: RendererRegistry) {
    self.registry = registry
    super.init(nibName: nil, bundle: nil)
    title = "MarkdownLab"
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  override func viewDidLoad() {
    super.viewDidLoad()
    navigationItem.largeTitleDisplayMode = .always
    navigationItem.backButtonTitle = "Libraries"
    collectionView.translatesAutoresizingMaskIntoConstraints = false
    collectionView.backgroundColor = Theme.Color.background
    collectionView.accessibilityIdentifier = "catalog"
    collectionView.delegate = self
    view.addSubview(collectionView)
    NSLayoutConstraint.activate([
      collectionView.topAnchor.constraint(equalTo: view.topAnchor),
      collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])

    var snapshot = NSDiffableDataSourceSnapshot<Int, RendererInfo.ID>()
    snapshot.appendSections([0])
    snapshot.appendItems(registry.entries.map(\.id))
    dataSource.apply(snapshot, animatingDifferences: false)
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    guard splitViewController?.isCollapsed != false else { return }
    for indexPath in collectionView.indexPathsForSelectedItems ?? [] {
      collectionView.deselectItem(at: indexPath, animated: animated)
    }
  }

  /// Highlights a library without calling `onSelect`.
  func highlight(_ id: RendererInfo.ID) {
    loadViewIfNeeded()
    collectionView.selectItem(
      at: dataSource.indexPath(for: id), animated: false, scrollPosition: [])
  }

  private func makeLayout() -> UICollectionViewLayout {
    var configuration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
    configuration.backgroundColor = .clear
    configuration.headerMode = .supplementary
    return UICollectionViewCompositionalLayout.list(using: configuration)
  }

  private func makeDataSource() -> UICollectionViewDiffableDataSource<Int, RendererInfo.ID> {
    let registry = registry
    let cell = UICollectionView.CellRegistration<UICollectionViewListCell, RendererInfo.ID> {
      [weak self] cell, _, id in
      guard let entry = registry.entry(id: id) else { return }
      self?.configure(cell, with: entry)
    }
    let header = UICollectionView.SupplementaryRegistration<UICollectionViewListCell>(
      elementKind: UICollectionView.elementKindSectionHeader
    ) { view, _, _ in
      var content = UIListContentConfiguration.groupedHeader()
      content.text = "Libraries"
      view.contentConfiguration = content
    }

    let dataSource = UICollectionViewDiffableDataSource<Int, RendererInfo.ID>(
      collectionView: collectionView
    ) { collectionView, indexPath, id in
      collectionView.dequeueConfiguredReusableCell(using: cell, for: indexPath, item: id)
    }
    dataSource.supplementaryViewProvider = { collectionView, _, indexPath in
      collectionView.dequeueConfiguredReusableSupplementary(using: header, for: indexPath)
    }
    return dataSource
  }

  private func configure(_ cell: UICollectionViewListCell, with entry: RendererEntry) {
    var content = cell.defaultContentConfiguration()
    content.text = entry.info.name
    content.textProperties.color = .label
    content.textProperties.font = Theme.font(.headline, design: .rounded)
    content.secondaryText = "\(entry.info.version) · \(entry.profile.output.rawValue)"
    content.secondaryTextProperties.font = Theme.font(.subheadline)
    content.secondaryTextProperties.color = .secondaryLabel
    content.textToSecondaryTextVerticalPadding = 4
    content.directionalLayoutMargins.top = Theme.Spacing.medium
    content.directionalLayoutMargins.bottom = Theme.Spacing.medium
    cell.contentConfiguration = content
    cell.configurationUpdateHandler = { cell, state in
      // A light tint keeps both lines of text readable when the row is selected.
      var background = UIBackgroundConfiguration.listGroupedCell().updated(for: state)
      let isActive = state.isSelected || state.isHighlighted
      background.backgroundColor =
        isActive ? Theme.Color.accent.withAlphaComponent(0.18) : Theme.Color.card
      cell.backgroundConfiguration = background
    }
    cell.accessibilityIdentifier = "library-\(entry.id)"
    cell.accessibilityTraits = .button

    var accessories: [UICellAccessory] = []
    var actions: [UIAccessibilityCustomAction] = []
    if let url = entry.info.repositoryURL {
      accessories.append(repositoryAccessory(for: url, name: entry.info.name))
      // The cell is one VoiceOver element, so the button inside it needs an action.
      actions.append(
        UIAccessibilityCustomAction(name: "Open repository") { [weak self] _ in
          self?.onOpenRepository?(url)
          return true
        })
    }
    // The default arrow turns white when the row is selected, and the tint is too light for it.
    accessories.append(.disclosureIndicator(options: .init(tintColor: .secondaryLabel)))
    cell.accessories = accessories
    cell.accessibilityCustomActions = actions
  }

  private func repositoryAccessory(for url: URL, name: String) -> UICellAccessory {
    let button = UIButton(
      type: .system,
      primaryAction: UIAction(image: UIImage(systemName: "link")) { [weak self] _ in
        self?.onOpenRepository?(url)
      })
    button.accessibilityLabel = "Open the \(name) repository"
    button.frame.size = CGSize(width: 44, height: 44)
    return .customView(
      configuration: .init(customView: button, placement: .trailing(), reservedLayoutWidth: .actual)
    )
  }
}

extension CatalogViewController: UICollectionViewDelegate {
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    guard let id = dataSource.itemIdentifier(for: indexPath), let entry = registry.entry(id: id)
    else { return }
    onSelect?(entry)
  }
}
