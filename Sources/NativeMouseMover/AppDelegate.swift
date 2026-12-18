import AppKit
import ApplicationServices
import CoreGraphics
import MouseMoverCore
import os

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let logger = Logger(subsystem: "com.librajiang.NativeMouseMover", category: "app")
    private let idleMonitor = SystemIdleMonitor()
    private let cursorMover = SystemCursorMover()
    private let policy = IdlePolicy(idleThreshold: 60)

    private var statusItem: NSStatusItem!
    private var statusMenuItem: NSMenuItem!
    private var startMenuItem: NSMenuItem!
    private var stopMenuItem: NSMenuItem!
    private var timer: Timer?
    private var movementPlanner = CursorMovementPlanner()
    private var isRunning = false
    private var isSystemSleeping = false
    private var lastMoveAt: Date?
    private lazy var statusTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        FileLog.write(
            "launched version=\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development")"
        )
        configureStatusItem()
        observeSystemSleep()
        startMonitoring()
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopMonitoring()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }

    private func configureStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(
                systemSymbolName: "cursorarrow.motionlines",
                accessibilityDescription: "Native Mouse Mover"
            )
            // Dynamic status belongs in the menu. A changing tooltip can be
            // surfaced near the pointer and is needless UI work during tracking.
            button.toolTip = nil
        }

        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.delegate = self

        statusMenuItem = NSMenuItem(title: "Starting…", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        menu.addItem(.separator())

        startMenuItem = NSMenuItem(title: "Start", action: #selector(startMonitoring), keyEquivalent: "s")
        startMenuItem.target = self
        menu.addItem(startMenuItem)

        stopMenuItem = NSMenuItem(title: "Stop", action: #selector(stopMonitoring), keyEquivalent: ".")
        stopMenuItem.target = self
        menu.addItem(stopMenuItem)

        menu.addItem(.separator())

        let permissionItem = NSMenuItem(
            title: "Open Accessibility Settings…",
            action: #selector(openAccessibilitySettings),
            keyEquivalent: ""
        )
        permissionItem.target = self
        menu.addItem(permissionItem)

        let logsItem = NSMenuItem(
            title: "Open Logs Folder…",
            action: #selector(openLogsFolder),
            keyEquivalent: ""
        )
        logsItem.target = self
        menu.addItem(logsItem)

        let aboutItem = NSMenuItem(
            title: "About Native Mouse Mover",
            action: #selector(showAbout),
            keyEquivalent: ""
        )
        aboutItem.target = self
        menu.addItem(aboutItem)

        let quitItem = NSMenuItem(
            title: "Quit Native Mouse Mover",
            action: #selector(quit),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        updateMenu()
    }

    private func observeSystemSleep() {
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(
            self,
            selector: #selector(systemWillSleep),
            name: NSWorkspace.willSleepNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(systemDidWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(systemWillSleep),
            name: NSWorkspace.screensDidSleepNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(systemDidWake),
            name: NSWorkspace.screensDidWakeNotification,
            object: nil
        )
    }

    @objc private func systemWillSleep(_ notification: Notification) {
        isSystemSleeping = true
        FileLog.write("system sleeping; movement paused")
        updateMenu()
    }

    @objc private func systemDidWake(_ notification: Notification) {
        isSystemSleeping = false
        FileLog.write("system awake; movement resumed")
        updateMenu()
    }

    @objc private func startMonitoring() {
        guard hasMovementPermission(prompt: true) else {
            isRunning = false
            FileLog.write("monitoring not started: Accessibility permission missing")
            updateMenu()
            showPermissionAlert()
            return
        }

        guard !isRunning else {
            updateMenu()
            return
        }

        isRunning = true
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
        timer.tolerance = 0.2
        // Do not run housekeeping during mouse-down/drag event tracking.
        RunLoop.main.add(timer, forMode: .default)
        self.timer = timer
        logger.info("Monitoring started")
        FileLog.write("monitoring started; idle threshold=\(Int(policy.idleThreshold))s")
        updateMenu()
    }

    @objc private func stopMonitoring() {
        guard isRunning || timer != nil else {
            updateMenu()
            return
        }

        timer?.invalidate()
        timer = nil
        isRunning = false
        logger.info("Monitoring stopped")
        FileLog.write("monitoring stopped")
        updateMenu()
    }

    private func tick() {
        let idle = idleMonitor.idleSeconds()
        guard policy.shouldMove(
            isRunning: isRunning,
            isSystemSleeping: isSystemSleeping,
            idleSeconds: idle
        ) else {
            return
        }

        guard hasMovementPermission(prompt: false) else {
            stopMonitoring()
            return
        }

        let delta = movementPlanner.nextDelta()
        if cursorMover.move(by: delta) {
            lastMoveAt = Date()
            logger.info("Moved the pointer after \(Int(idle)) seconds idle")
            FileLog.write("moved pointer after \(Int(idle))s idle")
            updateMenu()
        } else {
            logger.error("Could not create or post a mouse-move event")
            FileLog.write("error: could not create or post a mouse-move event")
        }
    }

    private func hasMovementPermission(prompt: Bool) -> Bool {
        if CGPreflightPostEventAccess() {
            return true
        }
        return prompt && CGRequestPostEventAccess()
    }

    @objc private func openAccessibilitySettings() {
        _ = hasMovementPermission(prompt: true)
        if let url = URL(
            string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        ) {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func openLogsFolder() {
        try? FileManager.default.createDirectory(
            at: FileLog.directory,
            withIntermediateDirectories: true
        )
        NSWorkspace.shared.open(FileLog.directory)
    }

    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.alertStyle = .informational
        alert.messageText = "Accessibility permission is required"
        alert.informativeText = """
        Allow Native Mouse Mover in System Settings → Privacy & Security → Accessibility, then choose Start again.

        The app only posts a mouse-move event when the Mac has been idle for 60 seconds.
        """
        alert.addButton(withTitle: "Open Accessibility Settings")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            openAccessibilitySettings()
        }
    }

    @objc private func showAbout() {
        NSApp.orderFrontStandardAboutPanel(
            options: [
                .applicationName: "Native Mouse Mover",
                .applicationVersion: Bundle.main.object(
                    forInfoDictionaryKey: "CFBundleShortVersionString"
                ) as? String ?? "development",
                .credits: NSAttributedString(
                    string: "A native, privacy-first idle mouse mover for Apple Silicon Macs."
                )
            ]
        )
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }

    func menuWillOpen(_ menu: NSMenu) {
        // Refresh on demand so the menu remains current without waking the UI
        // once per second while the user is moving the pointer.
        updateMenu()
    }

    private func updateMenu() {
        startMenuItem?.isEnabled = !isRunning
        stopMenuItem?.isEnabled = isRunning

        let permission = CGPreflightPostEventAccess()
        let state: String
        if isSystemSleeping {
            state = "Paused · system asleep"
        } else if !isRunning {
            state = permission ? "Stopped" : "Stopped · permission needed"
        } else if !permission {
            state = "Permission needed"
        } else if let lastMoveAt {
            state = "Running · last move \(statusTimeFormatter.string(from: lastMoveAt))"
        } else {
            state = "Running · waiting for idle"
        }
        statusMenuItem?.title = state

        statusItem?.button?.appearsDisabled = !isRunning
    }
}
