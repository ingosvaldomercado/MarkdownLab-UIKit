import SafariServices
import UIKit

/// Renders a fixture with one library and describes that library.
final class DetailViewController: UIViewController {
  private enum Mode: Int, CaseIterable {
    case rendered, source

    var title: String {
      switch self {
      case .rendered: "Rendered"
      case .source: "Source"
      }
    }
  }

  private let entry: RendererEntry
  let renderer: any MarkdownRenderer
  private let coordinator = RenderCoordinator()

  private(set) var fixture = Fixture.basic
  private var mode = Mode.rendered

  private let scrollView = UIScrollView()
  private let preview = PreviewContainerView()
  private let sourceView = SelectableTextView()
  private let statusLabel = UILabel("", font: Theme.font(.footnote), color: .secondaryLabel)
  private let fixtureButton = UIButton.themed(title: "", symbol: "doc.text")
  private let modeControl = UISegmentedControl(items: Mode.allCases.map(\.title))
  private lazy var controls = UIStackView(arrangedSubviews: [fixtureButton, modeControl])

  init(entry: RendererEntry) {
    self.entry = entry
    renderer = entry.makeRenderer()
    super.init(nibName: nil, bundle: nil)
    title = entry.info.name
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) { fatalError("Storyboards are not used") }

  override func viewDidLoad() {
    super.viewDidLoad()
    style()
    layout()
    updateControlsAxis()
    NotificationCenter.default.addObserver(
      self, selector: #selector(textSizeDidChange),
      name: UIContentSizeCategory.didChangeNotification, object: nil)
    show(fixture)
  }

  /// Shows a fixture, replacing the one that is still being rendered, if any.
  @discardableResult
  func show(_ fixture: Fixture) -> Task<Void, Never>? {
    self.fixture = fixture
    fixtureButton.configuration?.title = fixture.title
    fixtureButton.accessibilityLabel = "Fixture"
    fixtureButton.accessibilityValue = fixture.title
    preview.scrollToTop()

    let markdown: String
    do {
      markdown = try fixture.markdown()
    } catch {
      coordinator.cancel()
      showFailure(error)
      return nil
    }
    sourceView.text = markdown
    setStatus("Rendering…")
    return coordinator.render(markdown, with: renderer) { [weak self] result in
      self?.didRender(result, isEmpty: markdown.isEmpty)
    }
  }
}

// MARK: - Rendering

extension DetailViewController {
  private func didRender(_ result: Result<Duration, any Error>, isEmpty: Bool) {
    switch result {
    case .success(let duration):
      let time = duration.formatted(
        .units(allowed: [.milliseconds], fractionalPart: .show(length: 1)))
      setStatus(isEmpty ? "This document is empty." : "Render call: \(time), without layout")
    case .failure(let error): showFailure(error)
    }
  }

  private func showFailure(_ error: any Error) {
    setStatus("Could not render: \(error.localizedDescription)", color: Theme.Color.unsupported)
  }

  private func setStatus(_ text: String, color: UIColor = .secondaryLabel) {
    statusLabel.text = text
    statusLabel.textColor = color
  }

  private func show(_ mode: Mode) {
    self.mode = mode
    preview.show(mode == .rendered ? renderer.view : sourceView)
  }

  @objc private func textSizeDidChange() {
    updateControlsAxis()
    show(fixture)
  }

  private func open(_ url: URL) {
    if ["http", "https"].contains(url.scheme?.lowercased()) {
      present(SFSafariViewController(url: url), animated: true)
    } else {
      UIApplication.shared.open(url)
    }
  }
}

// MARK: - Views

extension DetailViewController {
  private func style() {
    view.backgroundColor = Theme.Color.background
    navigationItem.largeTitleDisplayMode = .never
    scrollView.accessibilityIdentifier = "detail"
    statusLabel.accessibilityIdentifier = "status"

    renderer.onLinkTap = { [weak self] url in self?.open(url) }
    sourceView.font = Theme.font(.footnote, design: .monospaced)
    sourceView.adjustsFontForContentSizeCategory = true

    fixtureButton.accessibilityIdentifier = "fixture"
    fixtureButton.showsMenuAsPrimaryAction = true
    fixtureButton.menu = UIMenu(children: [
      // Built each time it opens, so the checkmark is always on the current fixture.
      UIDeferredMenuElement.uncached { [weak self] completion in
        completion(self?.fixtureActions() ?? [])
      }
    ])
    modeControl.selectedSegmentIndex = mode.rawValue
    modeControl.addAction(
      UIAction { [weak self] _ in
        guard let self, let mode = Mode(rawValue: modeControl.selectedSegmentIndex) else { return }
        show(mode)
      }, for: .valueChanged)
  }

  private func fixtureActions() -> [UIAction] {
    Fixture.allCases.map { fixture in
      UIAction(title: fixture.title, state: fixture == self.fixture ? .on : .off) {
        [weak self] _ in self?.show(fixture)
      }
    }
  }

  private func layout() {
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.alwaysBounceVertical = true
    view.addSubview(scrollView)

    let summary = UILabel(
      entry.profile.summary, font: Theme.font(.body), color: .secondaryLabel)
    let stack = UIStackView(
      vertical: [
        summary, previewCard(), exampleCard(), evaluationCard(), coverageCard(), packageCard(),
      ], spacing: Theme.Spacing.large)
    scrollView.addSubview(stack)
    show(mode)

    let inset = Theme.Spacing.large
    let content = scrollView.contentLayoutGuide
    let frame = scrollView.frameLayoutGuide
    let fullWidth = stack.widthAnchor.constraint(equalTo: frame.widthAnchor, constant: -2 * inset)
    // Above every content priority, and below the required maximum width.
    fullWidth.priority = .required - 1
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      content.widthAnchor.constraint(equalTo: frame.widthAnchor),
      stack.topAnchor.constraint(equalTo: content.topAnchor, constant: inset),
      stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -inset),
      stack.centerXAnchor.constraint(equalTo: content.centerXAnchor),
      stack.widthAnchor.constraint(lessThanOrEqualToConstant: Theme.maximumContentWidth),
      stack.widthAnchor.constraint(lessThanOrEqualTo: frame.widthAnchor, constant: -2 * inset),
      fullWidth,
      preview.heightAnchor.constraint(
        lessThanOrEqualTo: view.safeAreaLayoutGuide.heightAnchor, multiplier: 0.7),
    ])
  }

  private func updateControlsAxis() {
    let isLarge = UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory
    controls.axis = isLarge ? .vertical : .horizontal
    controls.alignment = isLarge ? .leading : .center
  }

  private func previewCard() -> CardView {
    controls.spacing = Theme.Spacing.medium
    controls.distribution = .equalSpacing
    return CardView(title: "Preview", content: [controls, statusLabel, preview])
  }

  private func exampleCard() -> CardView {
    CardView(
      title: "Swift example",
      content: [CodeBlockView(code: entry.profile.exampleCode, copyLabel: "Copy Swift example")])
  }

  private func evaluationCard() -> CardView {
    let advantages = entry.profile.advantages.map {
      IconRowView(symbol: "plus.circle.fill", color: Theme.Color.supported, text: $0)
    }
    let disadvantages = entry.profile.disadvantages.map {
      IconRowView(symbol: "minus.circle.fill", color: Theme.Color.unsupported, text: $0)
    }
    return CardView(
      title: "Advantages and disadvantages",
      content: [subtitle("Advantages")] + advantages + [subtitle("Disadvantages")] + disadvantages)
  }

  private func coverageCard() -> CardView {
    let rows = MarkdownElementKind.allCases.compactMap { element in
      entry.profile.coverage[element].map {
        IconRowView(symbol: $0.symbol, color: $0.color, text: element.rawValue, detail: $0.rawValue)
      }
    }
    return CardView(title: "Coverage", content: rows)
  }

  private func packageCard() -> CardView {
    var content: [UIView] = []
    if let dependency = entry.profile.packageDependency {
      content.append(CodeBlockView(code: dependency, copyLabel: "Copy package dependency"))
    } else {
      content.append(
        UILabel("Part of the iOS SDK. No package is needed.", font: Theme.font(.body)))
    }
    if let url = entry.info.repositoryURL {
      let button = UIButton.themed(
        title: "Open repository", symbol: "arrow.up.right",
        action: UIAction { [weak self] _ in self?.open(url) })
      let link = UILabel(url.absoluteString, font: Theme.font(.footnote), color: .secondaryLabel)
      content.append(
        UIStackView(vertical: [link, button], spacing: Theme.Spacing.small, alignment: .leading))
    }
    return CardView(title: "Swift Package Manager", content: content)
  }

  private func subtitle(_ text: String) -> UILabel {
    let label = UILabel(text, font: Theme.font(.headline))
    label.accessibilityTraits = .header
    return label
  }
}
