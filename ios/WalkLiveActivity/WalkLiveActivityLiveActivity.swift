//
//  WalkLiveActivityLiveActivity.swift
//  WalkLiveActivity
//
//  灵动岛和锁屏上的记录状态。数据由 App 推送（ios/Runner/WalkLiveActivityController.swift），
//  这里只负责显示。点卡片或灵动岛会打开 App。
//

import ActivityKit
import Foundation
import SwiftUI
import WidgetKit

/// App 的颜色（和 Android 小组件、App 主题一致）
private enum WalkColor {
  static let green = Color(red: 0x3B / 255, green: 0x69 / 255, blue: 0x39 / 255)
  /// 灵动岛是黑底，用浅一些的绿
  static let greenOnDark = Color(red: 0xA1 / 255, green: 0xD3 / 255, blue: 0x99 / 255)
  static let card = Color(red: 0xF8 / 255, green: 0xFB / 255, blue: 0xF1 / 255)
  static let ink = Color(red: 0x19 / 255, green: 0x1D / 255, blue: 0x17 / 255)
  static let muted = Color(red: 0x5D / 255, green: 0x65 / 255, blue: 0x59 / 255)
  static let live = Color(red: 0xBA / 255, green: 0x1A / 255, blue: 0x1A / 255)
}

private typealias State = WalkLiveActivityAttributes.ContentState

/// 时长：记录中由系统自己走字，暂停时是固定的数
private struct ElapsedText: View {
  let state: State

  var body: some View {
    if state.paused {
      Text(state.elapsedText)
    } else {
      Text(state.timerStart, style: .timer)
    }
  }
}

private func statusText(_ state: State, stale: Bool) -> String {
  if stale { return "记录已中断 · 点按打开 App" }
  if state.paused { return "已暂停" }
  return state.gps.isEmpty ? "正在记录" : "正在记录 · GPS \(state.gps)"
}

struct WalkLiveActivityLiveActivity: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: WalkLiveActivityAttributes.self) { context in
      LockScreenView(state: context.state, stale: context.isStale)
        .activityBackgroundTint(WalkColor.card)
        .activitySystemActionForegroundColor(WalkColor.green)
    } dynamicIsland: { context in
      let state = context.state
      return DynamicIsland {
        // 长按灵动岛展开
        DynamicIslandExpandedRegion(.leading) {
          VStack(alignment: .leading, spacing: 2) {
            Text("距离").font(.caption2).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
              Text(state.distanceKm)
                .font(.system(size: 30, weight: .semibold, design: .rounded))
                .monospacedDigit()
              Text("km").font(.caption).foregroundStyle(.secondary)
            }
          }
          .padding(.leading, 4)
        }
        DynamicIslandExpandedRegion(.trailing) {
          VStack(alignment: .trailing, spacing: 2) {
            Text("时长").font(.caption2).foregroundStyle(.secondary)
            ElapsedText(state: state)
              .font(.system(size: 24, weight: .semibold, design: .rounded))
              .monospacedDigit()
              .multilineTextAlignment(.trailing)
              .frame(maxWidth: 110, alignment: .trailing)
          }
          .padding(.trailing, 4)
        }
        DynamicIslandExpandedRegion(.bottom) {
          HStack(spacing: 6) {
            Image(systemName: state.paused ? "pause.circle.fill" : "figure.walk")
              .foregroundStyle(state.paused ? Color.orange : WalkColor.greenOnDark)
            Text(statusText(state, stale: context.isStale))
              .font(.caption)
              .lineLimit(1)
            Spacer()
            if !state.paused && state.speed != "—" {
              Text("\(state.speed) km/h").font(.caption).monospacedDigit()
            }
          }
          .foregroundStyle(.secondary)
          .padding(.horizontal, 4)
        }
      } compactLeading: {
        Image(systemName: state.paused ? "pause.fill" : "figure.walk")
          .foregroundStyle(state.paused ? Color.orange : WalkColor.greenOnDark)
      } compactTrailing: {
        Text("\(state.distanceKm) km")
          .monospacedDigit()
          .foregroundStyle(WalkColor.greenOnDark)
      } minimal: {
        // 同时有别的实时活动时，只剩一个小圆点
        Image(systemName: state.paused ? "pause.fill" : "figure.walk")
          .foregroundStyle(state.paused ? Color.orange : WalkColor.greenOnDark)
      }
      .keylineTint(WalkColor.greenOnDark)
    }
  }
}

/// 锁屏和没有灵动岛的机型上方的横幅
private struct LockScreenView: View {
  let state: State
  let stale: Bool

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack(spacing: 8) {
        Image(systemName: "figure.walk")
          .font(.system(size: 14, weight: .bold))
          .foregroundStyle(.white)
          .frame(width: 28, height: 28)
          .background(WalkColor.green, in: RoundedRectangle(cornerRadius: 9))
        VStack(alignment: .leading, spacing: 1) {
          Text("步行记录").font(.caption.bold()).foregroundStyle(WalkColor.ink)
          Text(statusText(state, stale: stale))
            .font(.caption2)
            .foregroundStyle(WalkColor.muted)
            .lineLimit(1)
        }
        Spacer()
        if !stale {
          HStack(spacing: 5) {
            Circle()
              .fill(state.paused ? Color.orange : WalkColor.live)
              .frame(width: 6, height: 6)
            Text(state.paused ? "已暂停" : "记录中").font(.caption2.bold())
          }
          .foregroundStyle(WalkColor.ink)
          .padding(.horizontal, 9)
          .padding(.vertical, 5)
          .background(Color.white.opacity(0.9), in: Capsule())
        }
      }
      HStack(alignment: .lastTextBaseline) {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
          Text(state.distanceKm)
            .font(.system(size: 36, weight: .bold, design: .rounded))
            .monospacedDigit()
          Text("km").font(.footnote.bold()).foregroundStyle(WalkColor.muted)
        }
        Spacer()
        VStack(alignment: .trailing, spacing: 1) {
          ElapsedText(state: state)
            .font(.system(size: 20, weight: .semibold, design: .rounded))
            .monospacedDigit()
            .multilineTextAlignment(.trailing)
          Text(state.paused || state.speed == "—" ? "时长" : "时长 · \(state.speed) km/h")
            .font(.caption2)
            .foregroundStyle(WalkColor.muted)
        }
      }
      .foregroundStyle(WalkColor.ink)
    }
    .padding(16)
  }
}
