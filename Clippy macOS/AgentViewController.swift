//
//  AgentViewController.swift
//  Clippy
//
//  Created by Devran on 04.09.19.
//  Updated by JordanE on 01.07.26.
//  Copyright © 2019 Devran. All rights reserved.
//



import AppKit



class AgentViewController: NSViewController {
    var agentController: AgentController
    var agentView: AgentView


    init() {
        agentView = AgentView()
        agentController = AgentController(agentView: agentView)
        AppDelegate.agentController = agentController
        super.init(nibName: nil, bundle: nil)
        agentController.delegate = self
    }


    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }


    override func loadView() {
        let size = CGSize(width: 100, height: 200)
        view = NSView(frame: CGRect(origin: CGPoint.zero, size: size))
        view.wantsLayer = true
        view.layer?.backgroundColor = .clear
    }


    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(agentView)
        setupConstraints()
        setupTrackingArea()
    }



    override func viewDidAppear() {
        super.viewDidAppear()
        view.window?.makeFirstResponder(self)


        let lastUsedName = (NSApplication.shared.delegate as? AppDelegate)?.lastUsedAgent
        let name = lastUsedName ?? Agent.randomAgentName()
        if let name = name {
            try? agentController.load(name: name)
            agentController.show()
        }
        
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            agentController.randomAnimationsEnabled = appDelegate.isRandomAnimationsEnabled
        }
    }


    func setupConstraints() {
        agentView.translatesAutoresizingMaskIntoConstraints = false
        agentView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        agentView.leftAnchor.constraint(equalTo: view.leftAnchor).isActive = true
        view.rightAnchor.constraint(equalTo: agentView.rightAnchor).isActive = true
        view.bottomAnchor.constraint(equalTo: agentView.bottomAnchor).isActive = true
    }


    func setupTrackingArea() {
        let options: NSTrackingArea.Options = [.mouseEnteredAndExited, .inVisibleRect, .activeAlways]
        let trackingArea = NSTrackingArea(rect: view.frame, options: options, owner: self, userInfo: nil)
        view.addTrackingArea(trackingArea)
    }
}



extension AgentViewController {
    override func mouseEntered(with event: NSEvent) {
        self.view.superview?.window?.alphaValue = 1.0
    }


    override func mouseExited(with event: NSEvent) {
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            if appDelegate.isTransparencyEnabled {
                self.view.superview?.window?.alphaValue = 0.5
            }
        }
    }


    @objc func animateAction() {
        agentController.animate()
    }


    @objc func chooseAssistantAction() {
        guard let name = Agent.randomAgentName() else { return }
        try? agentController.load(name: name)
    }


    override var acceptsFirstResponder: Bool {
        return true
    }


    override func becomeFirstResponder() -> Bool {
        return true
    }


    override func keyDown(with event: NSEvent) {
        guard let agent = agentController.agent else {
            super.keyDown(with: event)
            return
        }
        switch Int(event.keyCode) {
        case 49:
            agentController.animate()
        case 36:
            guard let name = Agent.randomAgentName() else { return }
            try? agentController.load(name: name)
            agentController.show()
        case 124:
            guard let animation = agent.findAnimation("LookLeft") else { break }
            agentController.play(animation: animation)
        case 123:
            guard let animation = agent.findAnimation("LookRight") else { break }
            agentController.play(animation: animation)
        case 126:
            guard let animation = agent.findAnimation("LookUp") else { break }
            agentController.play(animation: animation)
        case 125:
            guard let animation = agent.findAnimation("LookDown") else { break }
            agentController.play(animation: animation)
        default:
            super.keyDown(with: event)
        }
    }


    override func mouseDown(with event: NSEvent) {
        if event.clickCount == 2 {
            agentController.animate()
        }
    }


    func createOptionsSubmenu() -> NSMenu {
        let optionsMenu = NSMenu(title: "Options")


        let muteItem = NSMenuItem(title: "Mute", action: #selector(toggleMuteAction(sender:)), keyEquivalent: "")
        if let isMuted = AppDelegate.agentController?.isMuted {
            muteItem.state = isMuted ? .on : .off
        }
        optionsMenu.addItem(muteItem)


        let transparencyItem = NSMenuItem(title: "Transparency When Inactive", action: #selector(toggleTransparencyAction(sender:)), keyEquivalent: "")
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            transparencyItem.state = appDelegate.isTransparencyEnabled ? .on : .off
        }
        optionsMenu.addItem(transparencyItem)
        
        let randomAnimationsItem = NSMenuItem(title: "Random Animations", action: #selector(toggleRandomAnimationsAction(sender:)), keyEquivalent: "")
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            randomAnimationsItem.state = appDelegate.isRandomAnimationsEnabled ? .on : .off
        }
        optionsMenu.addItem(randomAnimationsItem)
        
        let alwaysOnTopItem = NSMenuItem(title: "Always On Top", action: #selector(toggleAlwaysOnTopAction(sender:)), keyEquivalent: "")
        if let appDelegate = NSApplication.shared.delegate as? AppDelegate {
            alwaysOnTopItem.state = appDelegate.isAlwaysOnTop ? .on : .off
        }
        optionsMenu.addItem(alwaysOnTopItem)


        return optionsMenu
    }


    override func rightMouseDown(with event: NSEvent) {
        guard let _ = agentController.agent else { return }


        let menu = NSMenu(title: "Agent")


        let optionsMenuItem = NSMenuItem(title: "Options", action: nil, keyEquivalent: "")
        optionsMenuItem.submenu = createOptionsSubmenu()


        let menuItems = [
            optionsMenuItem,
            NSMenuItem.separator(),
            NSMenuItem(title: "Choose Assistant…",
                       action: #selector(chooseAssistantAction),
                       keyEquivalent: ""),
            NSMenuItem(title: "Animate!",
                       action: #selector(animateAction),
                       keyEquivalent: ""),
            NSMenuItem.separator(),
            NSMenuItem(title: "Hide",
                       action: #selector(hideAction(sender:)),
                       keyEquivalent: "")
        ]


        for (index, menuItem) in menuItems.enumerated() {
            menu.insertItem(menuItem, at: index)
        }
        NSMenu.popUpContextMenu(menu, with: event, for: agentView)
    }


    @objc func hideAction(sender: AnyObject) {
        agentController.hide()
    }


    @objc func toggleMuteAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        guard let isMuted = AppDelegate.agentController?.isMuted else { return }
        let newValue = !isMuted
        AppDelegate.agentController?.isMuted = newValue
        menuItem.state = newValue ? .on : .off


        NotificationCenter.default.post(name: .muteDidChange, object: nil)
    }


    @objc func toggleTransparencyAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        guard let appDelegate = NSApplication.shared.delegate as? AppDelegate else { return }


        appDelegate.isTransparencyEnabled = !appDelegate.isTransparencyEnabled
        menuItem.state = appDelegate.isTransparencyEnabled ? .on : .off


        if let window = view.window, !window.isKeyWindow {
            window.alphaValue = appDelegate.isTransparencyEnabled ? 0.5 : 1.0
        }
    }
    
    @objc func toggleRandomAnimationsAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        guard let appDelegate = NSApplication.shared.delegate as? AppDelegate else { return }


        appDelegate.isRandomAnimationsEnabled = !appDelegate.isRandomAnimationsEnabled
        menuItem.state = appDelegate.isRandomAnimationsEnabled ? .on : .off
    }
    
    @objc func toggleAlwaysOnTopAction(sender: AnyObject) {
        guard let menuItem = sender as? NSMenuItem else { return }
        guard let appDelegate = NSApplication.shared.delegate as? AppDelegate else { return }


        appDelegate.isAlwaysOnTop = !appDelegate.isAlwaysOnTop
        menuItem.state = appDelegate.isAlwaysOnTop ? .on : .off
    }
}
