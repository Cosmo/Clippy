//
//  AppDelegate.swift
//  Clippy macOS
//
//  Created by Devran on 03.09.19.
//  Updated by JordanE on 01.07.26.
//  Copyright © 2019 Devran. All rights reserved.
//


import Cocoa



class AppDelegate: NSObject, NSApplicationDelegate {
    let applicationName = "Clippy"
    var window: NSWindow?
    var statusItem: NSStatusItem?
    var agentsMenuItem: NSMenuItem?
    static var agentController: AgentController?
    var lastUsedAgent: String?


    var isTransparencyEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(isTransparencyEnabled, forKey: "transparencyEnabled")
            NotificationCenter.default.post(name: .transparencyDidChange, object: nil)
        }
    }
    
    var isRandomAnimationsEnabled: Bool = false {
        didSet {
            UserDefaults.standard.set(isRandomAnimationsEnabled, forKey: "randomAnimationsEnabled")
            AppDelegate.agentController?.randomAnimationsEnabled = isRandomAnimationsEnabled
            NotificationCenter.default.post(name: .randomAnimationsDidChange, object: nil)
        }
    }
    
    var isAlwaysOnTop: Bool = true {
        didSet {
            UserDefaults.standard.set(isAlwaysOnTop, forKey: "alwaysOnTop")
            updateWindowLevel()
            NotificationCenter.default.post(name: .alwaysOnTopDidChange, object: nil)
        }
    }


    func applicationDidFinishLaunching(_ aNotification: Notification) {
        isTransparencyEnabled = UserDefaults.standard.object(forKey: "transparencyEnabled") as? Bool ?? true
        isRandomAnimationsEnabled = UserDefaults.standard.object(forKey: "randomAnimationsEnabled") as? Bool ?? false
        isAlwaysOnTop = UserDefaults.standard.object(forKey: "alwaysOnTop") as? Bool ?? true


        window = AgentWindow(contentRect: CGRect.zero, styleMask: [], backing: .buffered, defer: true)
        window?.title = applicationName
        window?.contentViewController = AgentViewController()
        if !Agent.agentNames().isEmpty {
            window?.makeKeyAndOrderFront(self)
        }
        window?.center()
        
        updateWindowLevel()
        setupStatusBar()
    }


    func applicationWillTerminate(_ aNotification: Notification) {
    }


    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }


    func setupStatusBar() {
        let statusBar = NSStatusBar.system
        statusItem = statusBar.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem?.button {
            button.title = "📎"
        }


        setupStatusBarMenu()
    }


    func createAgentsMenu() -> NSMenu {
        let agentsMenu = NSMenu(title: "Agents")
        let agentNames = Agent.agentNames()


        if agentNames.isEmpty {
            agentsMenu.addItem(withTitle: "No Agents found.",
                               action: nil,
                               keyEquivalent: "")
        }
        for agentName in agentNames {
            let item = NSMenuItem(title: agentName.capitalized,
                                  action: #selector(selectAgent(sender:)),
                                  keyEquivalent: "")
            if lastUsedAgent == agentName {
                item.state = .on
            }
            agentsMenu.addItem(item)
        }
        agentsMenu.addItem(NSMenuItem.separator())
        agentsMenu.addItem(withTitle: "Reload",
                           action: #selector(reloadAction(sender:)),
                           keyEquivalent: "")
        return agentsMenu
    }


    func setupStatusBarMenu() {
        let statusBarMenu = NSMenu(title: "Clippy")
        statusBarMenu.delegate = self
        agentsMenuItem = NSMenuItem(title: "Agents", action: nil, keyEquivalent: "")


        statusBarMenu.addItem(withTitle: "Show", action: #selector(showAction(sender:)), keyEquivalent: "")
        statusBarMenu.addItem(withTitle: "Hide", action: #selector(hideAction(sender:)), keyEquivalent: "")
        statusBarMenu.addItem(withTitle: "Mute", action: #selector(toggleMuteAction(sender:)), keyEquivalent: "")


        let transparencyItem = NSMenuItem(title: "Transparency When Inactive", action: #selector(toggleTransparencyAction(sender:)), keyEquivalent: "")
        transparencyItem.state = isTransparencyEnabled ? .on : .off
        statusBarMenu.addItem(transparencyItem)
        
        let randomAnimationsItem = NSMenuItem(title: "Random Animations", action: #selector(toggleRandomAnimationsAction(sender:)), keyEquivalent: "")
        randomAnimationsItem.state = isRandomAnimationsEnabled ? .on : .off
        statusBarMenu.addItem(randomAnimationsItem)
        
        let alwaysOnTopItem = NSMenuItem(title: "Always On Top", action: #selector(toggleAlwaysOnTopAction(sender:)), keyEquivalent: "")
        alwaysOnTopItem.state = isAlwaysOnTop ? .on : .off
        statusBarMenu.addItem(alwaysOnTopItem)


        statusBarMenu.addItem(NSMenuItem.separator())
        guard let menuItem = agentsMenuItem else  { return }
        statusBarMenu.addItem(menuItem)
        statusBarMenu.addItem(withTitle: "Show in Finder",
                           action: #selector(openFolderAction(sender:)),
                           keyEquivalent: "")
        statusBarMenu.addItem(NSMenuItem.separator())
        statusBarMenu.addItem(withTitle: "Quit \(applicationName)", action: #selector(quitAction(sender:)), keyEquivalent: "")


        statusBarMenu.setSubmenu(createAgentsMenu(), for: menuItem)


        statusItem?.menu = statusBarMenu
    }


    @objc func quitAction(sender: AnyObject) {
        NSApplication.shared.terminate(self)
    }


    @objc func reloadAction(sender: AnyObject) {
        agentsMenuItem?.submenu = createAgentsMenu()
    }


    @objc func openFolderAction(sender: AnyObject) {
        NSWorkspace.shared.open(Agent.agentsURL())
    }


    @objc func hideAction(sender: AnyObject) {
        AppDelegate.agentController?.hide()
    }


    @objc func showAction(sender: AnyObject) {
        window?.makeKeyAndOrderFront(self)
    }


    @objc func toggleMuteAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        guard let isMuted = AppDelegate.agentController?.isMuted else { return }
        let newValue = !isMuted
        AppDelegate.agentController?.isMuted = newValue
        menuItem.state = newValue ? .on : .off
    }


    @objc func toggleTransparencyAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        isTransparencyEnabled = !isTransparencyEnabled
        menuItem.state = isTransparencyEnabled ? .on : .off


        if let agentWindow = window, !agentWindow.isKeyWindow {
            agentWindow.alphaValue = isTransparencyEnabled ? 0.5 : 1.0
        }
    }
    
    @objc func toggleRandomAnimationsAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        isRandomAnimationsEnabled = !isRandomAnimationsEnabled
        menuItem.state = isRandomAnimationsEnabled ? .on : .off
    }
    
    @objc func toggleAlwaysOnTopAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        isAlwaysOnTop = !isAlwaysOnTop
        menuItem.state = isAlwaysOnTop ? .on : .off
    }
    
    func updateWindowLevel() {
        window?.level = isAlwaysOnTop ? .floating : .normal
    }


    @objc func selectAgent(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        let name = menuItem.title.lowercased()


        if let isVisible = window?.isVisible, isVisible == true {
            try? AppDelegate.agentController?.load(name: name)
            if let animation = AppDelegate.agentController?.agent?.findAnimation("Show") {
                AppDelegate.agentController?.play(animation: animation)
            }
        } else {
            lastUsedAgent = name
            window?.makeKeyAndOrderFront(self)
        }


        agentsMenuItem?.submenu = createAgentsMenu()
    }
}


extension AppDelegate: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        for item in menu.items {
            if item.title == "Mute" {
                if let isMuted = AppDelegate.agentController?.isMuted {
                    item.state = isMuted ? .on : .off
                }
            } else if item.title == "Transparency When Inactive" {
                item.state = isTransparencyEnabled ? .on : .off
            } else if item.title == "Random Animations" {
                item.state = isRandomAnimationsEnabled ? .on : .off
            } else if item.title == "Always On Top" {
                item.state = isAlwaysOnTop ? .on : .off
            }
        }
    }
}


extension Notification.Name {
    static let transparencyDidChange = Notification.Name("transparencyDidChange")
    static let muteDidChange = Notification.Name("muteDidChange")
    static let randomAnimationsDidChange = Notification.Name("randomAnimationsDidChange")
    static let alwaysOnTopDidChange = Notification.Name("alwaysOnTopDidChange")
}
