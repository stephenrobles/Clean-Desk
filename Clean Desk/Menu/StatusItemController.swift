import AppKit
import KeyboardShortcuts

/// The menu bar icon and its menu. The icon reflects whether the desktop is currently hidden, drawn
/// with the pair of symbols chosen in Settings.
final class StatusItemController: NSObject, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let desktop: DesktopController
    private let preferences: Preferences
    private let updater: AppUpdater
    private let showSettings: () -> Void
    private let toggleItem = NSMenuItem()

    init(desktop: DesktopController, preferences: Preferences, updater: AppUpdater, showSettings: @escaping () -> Void) {
        self.desktop = desktop
        self.preferences = preferences
        self.updater = updater
        self.showSettings = showSettings
        super.init()

        let menu = NSMenu()
        menu.delegate = self

        toggleItem.action = #selector(toggle)
        toggleItem.target = self
        toggleItem.setShortcut(for: .toggleDesktop)
        menu.addItem(toggleItem)
        menu.addItem(.separator())
        menu.addItem(withTitle: "Settings…", action: #selector(openSettings), keyEquivalent: ",").target = self
        if AppUpdater.isAvailable {
            menu.addItem(withTitle: "Check for Updates…", action: #selector(checkForUpdates), keyEquivalent: "").target = self
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit \(AppInfo.name)", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

        statusItem.menu = menu
        statusItem.button?.toolTip = AppInfo.name
        update()
        observeState()
    }

    func menuWillOpen(_ menu: NSMenu) {
        update()
    }

    private func update() {
        let hidden = desktop.isDesktopHidden
        toggleItem.title = hidden ? "Show Desktop Icons" : "Hide Desktop Icons"
        statusItem.button?.image = preferences.menuBarIcon.image(hidden: hidden)
    }

    private func observeState() {
        withObservationTracking {
            _ = desktop.isDesktopHidden
            _ = preferences.menuBarIcon
        } onChange: {
            Task { @MainActor [weak self] in
                self?.update()
                self?.observeState()
            }
        }
    }

    @objc private func toggle() {
        desktop.toggle()
    }

    @objc private func openSettings() {
        showSettings()
    }

    @objc private func checkForUpdates() {
        updater.checkForUpdates()
    }
}
