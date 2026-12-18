//
//  WalkLiveActivityBundle.swift
//  WalkLiveActivity
//
//  Created by Yaotian on 2026/12/18.
//
//  这个扩展只提供实时活动（灵动岛 / 锁屏）。
//  Xcode 模板里的桌面小组件（WalkLiveActivity.swift）和控制中心按钮
//  （WalkLiveActivityControl.swift，需要 iOS 18）都没有用到，已删除。
//

import SwiftUI
import WidgetKit

@main
struct WalkLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        WalkLiveActivityLiveActivity()
    }
}
