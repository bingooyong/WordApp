//
//  WordAppWidgets.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-12-23.
//  Widget Bundle，注册所有 Widget
//

import SwiftUI
import WidgetKit

/// WordApp Widget Bundle
/// 注册所有可用的 Widget
@main
public struct WordAppWidgets: WidgetBundle {
    public init() {}
    
    public var body: some Widget {
        WordWidget()
        ProgressWidget()
    }
}

