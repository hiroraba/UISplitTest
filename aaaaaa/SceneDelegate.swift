//
//  SceneDelegate.swift
//  
//  
//  Created by matsuohiroki on 2025/09/21.
//  
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = buildRootSplitViewController()
        self.window = window
        window.makeKeyAndVisible()
    }


    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

// MARK: - UI Building

// Fills any left-side gap introduced by UISplitViewController layout
final class FullBleedSplitViewController: UISplitViewController {
    // Interactive fillers that swallow taps/gestures in the gaps
    let leadingFiller = UIControl()
    let trailingFiller = UIControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        for filler in [leadingFiller, trailingFiller] {
            filler.isUserInteractionEnabled = true
            filler.backgroundColor = .clear
            filler.addTarget(self, action: #selector(ignoreTap), for: .touchUpInside)
            view.addSubview(filler)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let primaryVC = self.viewController(for: .primary) else {
            leadingFiller.frame = .zero
            trailingFiller.frame = .zero
            return
        }
        let primaryFrame = primaryVC.view.convert(primaryVC.view.bounds, to: self.view)
        let leftGap = max(0, primaryFrame.minX)
        let rightGapActual = max(0, view.bounds.maxX - primaryFrame.maxX)
        let rightGap = max(leftGap, rightGapActual)

        leadingFiller.frame = CGRect(x: 0, y: 0, width: leftGap, height: view.bounds.height)
        trailingFiller.frame = CGRect(x: view.bounds.width - rightGap, y: 0, width: rightGap, height: view.bounds.height)

        minimumPrimaryColumnWidth = UIScreen.main.bounds.width - (leadingFiller.frame.width*2)
        maximumPrimaryColumnWidth = UIScreen.main.bounds.width - (leadingFiller.frame.width*2)
    }

    @objc private func ignoreTap() { /* no-op */ }

    private func visibleContentController(from vc: UIViewController) -> UIViewController? {
        if let tab = vc as? UITabBarController, let selected = tab.selectedViewController {
            return visibleContentController(from: selected)
        }
        if let nav = vc as? UINavigationController, let top = nav.topViewController {
            return visibleContentController(from: top)
        }
        if let split = vc as? UISplitViewController {
            return visibleContentController(from: split.viewController(for: .primary) ?? vc)
        }
        return vc
    }
}

private extension SceneDelegate {
    func buildRootSplitViewController() -> UIViewController {
        let splitVC = FullBleedSplitViewController(style: .doubleColumn)
        splitVC.preferredDisplayMode = .oneBesideSecondary
        // Keep primary full-width; do not use secondary column
        splitVC.preferredSplitBehavior = .tile
        splitVC.presentsWithGesture = false
        splitVC.preferredPrimaryColumnWidthFraction = 1.0
        print(splitVC.leadingFiller.frame.size.width)
        splitVC.minimumPrimaryColumnWidth = UIScreen.main.bounds.width
        splitVC.maximumPrimaryColumnWidth = UIScreen.main.bounds.width


        // Primary: Tab bar with two sample tabs
        let tabBar = UITabBarController()

        let first = PrimarySampleViewController(titleText: "First", accentColor: .systemBlue)
        first.title = "First"
        first.view.backgroundColor = .systemRed

        first.tabBarItem = UITabBarItem(title: "First", image: UIImage(systemName: "list.bullet"), selectedImage: UIImage(systemName: "list.bullet.circle.fill"))
        let firstNav = UINavigationController(rootViewController: first)

        let second = PrimarySampleViewController(titleText: "Second", accentColor: .systemGreen)
        second.title = "Second"
        second.tabBarItem = UITabBarItem(title: "Second", image: UIImage(systemName: "star"), selectedImage: UIImage(systemName: "star.fill"))
        let secondNav = UINavigationController(rootViewController: second)

        tabBar.viewControllers = [firstNav, secondNav]

        // Attach only primary at launch for strict full-screen on iPad
        splitVC.setViewController(tabBar, for: .primary)

        return splitVC
    }
}

// MARK: - Sample Controllers

final class PrimarySampleViewController: UIViewController {
    private let titleText: String
    private let accentColor: UIColor

    init(titleText: String, accentColor: UIColor) {
        self.titleText = titleText
        self.accentColor = accentColor
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let label = UILabel()
        label.text = "Primary: " + titleText
        label.font = .preferredFont(forTextStyle: .title2)
        label.translatesAutoresizingMaskIntoConstraints = false

        let button = UIButton(type: .system)
        button.setTitle("Show Detail from \(titleText)", for: .normal)
        button.tintColor = accentColor
        button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(showDetailModal), for: .touchUpInside)

        view.addSubview(label)
        view.addSubview(button)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -20),
            button.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            button.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 16)
        ])
    }

    @objc private func showDetailModal() {
        let detail = DetailViewController(detailText: "Detail opened from \(titleText) tab")
        detail.title = "Detail"
        let nav = UINavigationController(rootViewController: detail)
        nav.modalPresentationStyle = .overFullScreen
        nav.modalTransitionStyle = .coverVertical
        present(nav, animated: true)
    }
    @objc private func showDetailTapped() {
        showDetailModal()
    }
}

final class DetailViewController: UIViewController {
    private let detailText: String

    init(detailText: String) {
        self.detailText = detailText
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let label = UILabel()
        label.text = detailText
        label.font = .preferredFont(forTextStyle: .title2)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Close", style: .plain, target: self, action: #selector(closeDetail))
    }

    @objc private func closeDetail() {
        dismiss(animated: true)
    }
}
