import Flutter
import UIKit

/// Native UIKit menus and date pickers for Sabu.
final class NativePickersPlugin: NSObject {
  static let menuViewType = "sabu/native_menu"
  static let channelName = "sabu/native_pickers"

  private let channel: FlutterMethodChannel
  private var pendingDateResult: FlutterResult?
  private weak var presentedDatePicker: UIViewController?

  private init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    super.init()
    channel.setMethodCallHandler(handle)
  }

  @discardableResult
  static func register(with registrar: FlutterApplicationRegistrar) -> NativePickersPlugin {
    let plugin = NativePickersPlugin(messenger: registrar.messenger())
    let factory = NativeMenuButtonFactory(channel: plugin.channel)
    registrar.registerViewFactory(
      factory,
      withId: menuViewType,
      gestureRecognizersBlockingPolicy: .doNotBlockGesture
    )
    return plugin
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "showDatePicker":
      presentDatePicker(arguments: call.arguments, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func presentDatePicker(arguments: Any?, result: @escaping FlutterResult) {
    if pendingDateResult != nil {
      result(
        FlutterError(
          code: "busy",
          message: "A date picker is already open.",
          details: nil
        )
      )
      return
    }
    guard let presenter = Self.topViewController() else {
      result(
        FlutterError(
          code: "no_presenter",
          message: "Could not find a view controller for the date picker.",
          details: nil
        )
      )
      return
    }

    let args = arguments as? [String: Any] ?? [:]
    let initial = Self.parseDate(args["initial"] as? String) ?? Date()
    let first = Self.parseDate(args["first"] as? String)
    let last = Self.parseDate(args["last"] as? String)

    pendingDateResult = result
    let picker = NativeDatePickerController(
      initialDate: initial,
      minimumDate: first,
      maximumDate: last
    )
    picker.onCancel = { [weak self] in
      self?.finishDatePicker(nil)
    }
    picker.onDone = { [weak self] date in
      self?.finishDatePicker(Self.formatDate(date))
    }
    presentedDatePicker = picker

    let nav = UINavigationController(rootViewController: picker)
    nav.modalPresentationStyle = .pageSheet
    if let sheet = nav.sheetPresentationController {
      if #available(iOS 16.0, *) {
        sheet.detents = [
          .custom { _ in 520 },
          .large(),
        ]
      } else {
        sheet.detents = [.medium(), .large()]
      }
      sheet.prefersGrabberVisible = true
      sheet.preferredCornerRadius = 16
    }
    presenter.present(nav, animated: true) {
      nav.presentationController?.delegate = picker
    }
  }

  private func finishDatePicker(_ value: String?) {
    let reply = pendingDateResult
    pendingDateResult = nil
    presentedDatePicker = nil
    reply?(value)
  }

  static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow)
      ?? scenes.first?.windows.first
    var controller = window?.rootViewController
    while let presented = controller?.presentedViewController {
      controller = presented
    }
    return controller
  }

  static func parseDate(_ raw: String?) -> Date? {
    guard let raw, !raw.isEmpty else { return nil }
    let parts = raw.split(separator: "-")
    guard parts.count == 3,
      let year = Int(parts[0]),
      let month = Int(parts[1]),
      let day = Int(parts[2])
    else {
      return nil
    }
    var components = DateComponents()
    components.year = year
    components.month = month
    components.day = day
    return Calendar.current.date(from: components)
  }

  static func formatDate(_ date: Date) -> String {
    let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
    let year = parts.year ?? 1970
    let month = parts.month ?? 1
    let day = parts.day ?? 1
    return String(format: "%04d-%02d-%02d", year, month, day)
  }
}

final class NativeMenuButtonFactory: NSObject, FlutterPlatformViewFactory {
  private let channel: FlutterMethodChannel

  init(channel: FlutterMethodChannel) {
    self.channel = channel
    super.init()
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    NativeMenuButtonView(
      frame: frame,
      viewId: viewId,
      arguments: args as? [String: Any],
      channel: channel
    )
  }
}

final class NativeMenuButtonView: NSObject, FlutterPlatformView {
  private let button: UIButton
  private let viewId: Int64
  private let channel: FlutterMethodChannel
  private var options: [String]
  private var selected: String?

  init(
    frame: CGRect,
    viewId: Int64,
    arguments: [String: Any]?,
    channel: FlutterMethodChannel
  ) {
    self.viewId = viewId
    self.channel = channel
    options = arguments?["options"] as? [String] ?? []
    selected = arguments?["selected"] as? String
    button = UIButton(frame: frame)
    super.init()
    configureButton()
    rebuildMenu()
  }

  func view() -> UIView {
    button
  }

  private func configureButton() {
    button.backgroundColor = .clear
    button.isOpaque = false
    button.showsMenuAsPrimaryAction = true
    button.accessibilityTraits.insert(.button)
    if #available(iOS 15.0, *) {
      button.changesSelectionAsPrimaryAction = false
    }
  }

  private func rebuildMenu() {
    let actions = options.map { option in
      UIAction(
        title: option,
        state: option == selected ? .on : .off
      ) { [weak self] _ in
        guard let self else { return }
        self.selected = option
        self.rebuildMenu()
        self.channel.invokeMethod(
          "menuSelected",
          arguments: [
            "viewId": self.viewId,
            "value": option,
          ]
        )
      }
    }
    button.menu = UIMenu(children: actions)
  }
}

final class NativeDatePickerController: UIViewController, UIAdaptivePresentationControllerDelegate {
  var onCancel: (() -> Void)?
  var onDone: ((Date) -> Void)?
  private var finished = false

  private let picker = UIDatePicker()
  private let initialDate: Date
  private let minimumDate: Date?
  private let maximumDate: Date?

  init(initialDate: Date, minimumDate: Date?, maximumDate: Date?) {
    self.initialDate = initialDate
    self.minimumDate = minimumDate
    self.maximumDate = maximumDate
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    title = "Select Date"
    navigationItem.leftBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .cancel,
      target: self,
      action: #selector(cancelTapped)
    )
    navigationItem.rightBarButtonItem = UIBarButtonItem(
      barButtonSystemItem: .done,
      target: self,
      action: #selector(doneTapped)
    )

    picker.translatesAutoresizingMaskIntoConstraints = false
    picker.datePickerMode = .date
    picker.date = initialDate
    picker.minimumDate = minimumDate
    picker.maximumDate = maximumDate
    if #available(iOS 14.0, *) {
      picker.preferredDatePickerStyle = .inline
    }
    view.addSubview(picker)
    NSLayoutConstraint.activate([
      picker.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
      picker.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
      picker.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
    ])
  }

  @objc private func cancelTapped() {
    finish(cancelled: true, date: picker.date)
  }

  @objc private func doneTapped() {
    finish(cancelled: false, date: picker.date)
  }

  func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
    finish(cancelled: true, date: picker.date, dismiss: false)
  }

  private func finish(cancelled: Bool, date: Date, dismiss shouldDismiss: Bool = true) {
    if finished { return }
    finished = true
    let complete = { [weak self] in
      guard let self else { return }
      if cancelled {
        self.onCancel?()
      } else {
        self.onDone?(date)
      }
    }
    if shouldDismiss {
      dismiss(animated: true, completion: complete)
    } else {
      complete()
    }
  }
}
