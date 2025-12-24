//
//  KeyboardShortcutHandler.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  全局键盘快捷键处理器
//

import SwiftUI
import AppKit

/// 键盘快捷键处理器视图
struct KeyboardShortcutHandler: NSViewRepresentable {
    let onCommandN: () -> Void
    let onCommandComma: () -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = KeyShortcutView()
        view.onCommandN = onCommandN
        view.onCommandComma = onCommandComma
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {
        if let keyView = nsView as? KeyShortcutView {
            keyView.onCommandN = onCommandN
            keyView.onCommandComma = onCommandComma
        }
    }
}

/// 处理键盘快捷键的 NSView
class KeyShortcutView: NSView {
    var onCommandN: (() -> Void)?
    var onCommandComma: (() -> Void)?
    
    override var acceptsFirstResponder: Bool { true }
    
    override func keyDown(with event: NSEvent) {
        // Cmd+N
        if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "n" {
            onCommandN?()
            return
        }
        
        // Cmd+,
        if event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers == "," {
            onCommandComma?()
            return
        }
        
        super.keyDown(with: event)
    }
}

