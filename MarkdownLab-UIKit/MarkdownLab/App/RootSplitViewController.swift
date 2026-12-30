import SafariServices
import UIKit

/// Catalog and Detail side by side on iPad, and one after the other on iPhone.
final class RootSplitViewController: UISplitViewController {
  private let registry: RendererRegistry
  private let catalog: CatalogViewController
  private var selectedID: RendererInfo.ID?

  init(registry: RendererRegistry) {
    self.registry = registry
    catalog = CatalogViewController(registry: registry)
    super.init(style: .doubleColumn)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  override func viewDidLoad() {
    super.viewDidLoad()
    delegate = self
    preferredDisplayMode = .oneBesideSecondary
    preferredSplitBehavior = .tile

    catalog.onSelect = { [weak self] entry in self?.show(entry) }
    catalog.onOpenRepository = { [weak self] url in
      self?.present(SFSafariViewController(url: url), animated: true)
    }
    let navigation = UINavigationController(rootViewController: catalog)
    navigation.navigationBar.prefersLargeTitles = true
    setViewController(navigation, for: .primary)
  }

  override func viewIsAppearing(_ animated: Bool) {
    super.viewIsAppearing(animated)
    // `isCollapsed` is still false here on iPhone, so it cannot be used.
    if traitCollection.horizontalSizeClass == .regular { selectFirstLibraryIfNeeded() }
  }

  private func show(_ entry: RendererEntry) {
    if isCollapsed || entry.id != selectedID {
      selectedID = entry.id
      let detail = DetailViewController(entry: entry)
      setViewController(UINavigationController(rootViewController: detail), for: .secondary)
    }
    show(.secondary)
  }

  /// An empty second column would look broken.
  private func selectFirstLibraryIfNeeded() {
    guard selectedID == nil, let first = registry.entries.first else { return }
    show(first)
    catalog.highlight(first.id)
  }
}

extension RootSplitViewController: UISplitViewControllerDelegate {
  func splitViewControllerDidExpand(_ svc: UISplitViewController) {
    selectFirstLibraryIfNeeded()
    if let selectedID { catalog.highlight(selectedID) }
  }
}
