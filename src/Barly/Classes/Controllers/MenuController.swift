//
//  MenuController.swift
//  Barly
//
//  Created by Dominic Rodemer on 09.12.25.
//

import Cocoa
import Sparkle
import SwiftUI

@MainActor
class MenuController: NSObject, NSMenuItemValidation {
    // MARK: - Properties

    private var preferencesWindow: NSWindow?
    private let updaterController: SPUStandardUpdaterController
    var displayModeManager: DisplayModeManager?

    // MARK: - Initialization

    init(updaterController: SPUStandardUpdaterController) {
        self.updaterController = updaterController
        super.init()
    }

    // MARK: - Context Menu

    func createContextMenu() -> NSMenu {
        let menu = NSMenu()

        // Add "Hide Notch" / "Show Notch" toggle only if Mac has a notch
        if DeviceInformation.hasNotch {
            let is16by10 = self.isCurrentResolution16by10()
            let notchItem = NSMenuItem(
                title: is16by10
                    ? String(
                        localized: "Show Notch",
                        comment: "Menu item that switches the built-in display back to its original resolution"
                    )
                    : String(
                        localized: "Hide Notch",
                        comment: "Menu item that switches the built-in display to a resolution without the notch area"
                    ),
                action: #selector(self.toggleNotch(_:)),
                keyEquivalent: ""
            )
            notchItem.target = self
            notchItem.setAccessibilityIdentifier("MenuController.notchItem")
            menu.addItem(notchItem)
            menu.addItem(NSMenuItem.separator())
        }

        let prefsItem = NSMenuItem(
            title: String(localized: "Settings…", comment: "Menu item that opens the settings window"),
            action: #selector(showPreferences(_:)),
            keyEquivalent: ","
        )
        prefsItem.target = self
        prefsItem.setAccessibilityIdentifier("MenuController.prefsItem")
        menu.addItem(prefsItem)

        let aboutItem = NSMenuItem(
            title: String(localized: "About Barly", comment: "Menu item that shows the About panel"),
            action: #selector(showAbout(_:)),
            keyEquivalent: ""
        )
        aboutItem.target = self
        aboutItem.setAccessibilityIdentifier("MenuController.aboutItem")
        menu.addItem(aboutItem)

        let updatesItem = NSMenuItem(
            title: String(
                localized: "Check for Updates…",
                comment: "Menu item that checks for a new version of the app"
            ),
            action: #selector(checkForUpdates(_:)),
            keyEquivalent: ""
        )
        updatesItem.target = self
        updatesItem.setAccessibilityIdentifier("MenuController.updatesItem")
        menu.addItem(updatesItem)

        menu.addItem(NSMenuItem.separator())

        let quitItem = NSMenuItem(
            title: String(localized: "Quit", comment: "Menu item and button that quit the app"),
            action: #selector(quit(_:)),
            keyEquivalent: "q"
        )
        quitItem.target = self
        quitItem.setAccessibilityIdentifier("MenuController.quitItem")
        menu.addItem(quitItem)

        return menu
    }

    private func isCurrentResolution16by10() -> Bool {
        let displayID = CGMainDisplayID()
        guard let mode = CGDisplayCopyDisplayMode(displayID) else { return false }

        let width = Double(mode.width)
        let height = Double(mode.height)

        // 16:10 = 1.6, with some tolerance for rounding
        let aspectRatio = width / height
        return abs(aspectRatio - 1.6) < 0.01
    }

    // MARK: - Menu Validation

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        if menuItem.action == #selector(self.toggleNotch(_:)) {
            // Disable when built-in display is not active (lid closed with external monitor)
            return self.displayModeManager?.isBuiltInDisplayActive ?? false
        }
        return true
    }

    // MARK: - Menu Actions

    @objc
    private func toggleNotch(_: Any?) {
        self.displayModeManager?.toggle()
    }

    @objc
    private func showPreferences(_: Any?) {
        self.showPreferencesWindow()
    }

    @objc
    private func showAbout(_: Any?) {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc
    private func checkForUpdates(_: Any?) {
        self.updaterController.checkForUpdates(nil)
    }

    @objc
    private func quit(_: Any?) {
        NSApp.terminate(nil)
    }

    // MARK: - Preferences Window

    func showPreferencesWindow() {
        NSApp.activate(ignoringOtherApps: true)

        if self.preferencesWindow == nil {
            let contentView = PreferencesView()
            let hostingController = NSHostingController(rootView: contentView)

            let window = NSWindow(contentViewController: hostingController)
            window.title = String(localized: "Welcome to Barly", comment: "Title of the welcome and settings window")
            window.styleMask = [.titled, .closable]
            window.setContentSize(NSSize(width: 640, height: 420))
            window.center()

            self.preferencesWindow = window
        }

        self.preferencesWindow?.makeKeyAndOrderFront(nil)
    }
}
