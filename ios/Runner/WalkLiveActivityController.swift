// Runner target：接收 Dart 端推来的记录状态，开始 / 更新 / 结束实时活动。
// 界面在扩展里：ios/WalkLiveActivity/WalkLiveActivityLiveActivity.swift
//
// 通道名和 Dart 端 lib/live_activity/live_activity_bridge.dart 里的 channelName 一致。
// 数据格式就是桌面小组件用的那份快照（WalkWidgetSnapshot.toMap）。

import Flutter
import Foundation

#if canImport(ActivityKit)
import ActivityKit
#endif

final class WalkLiveActivityChannel {
  static let name = "org.eu.lyaotian.flutter_walk_app/live_activity"

  private let channel: FlutterMethodChannel

  init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: WalkLiveActivityChannel.name, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "update":
        guard let args = call.arguments as? [String: Any] else {
          result(FlutterError(code: "bad_args", message: "update 需要一个 Map 参数", details: nil))
          return
        }
        #if canImport(ActivityKit)
        if #available(iOS 16.2, *) {
          // 控制器只在主线程上工作
          Task { @MainActor in
            WalkLiveActivityController.shared.apply(args)
          }
        }
        #endif
        result(nil)
      case "isEnabled":
        #if canImport(ActivityKit)
        if #available(iOS 16.2, *) {
          result(ActivityAuthorizationInfo().areActivitiesEnabled)
          return
        }
        #endif
        result(false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}

#if canImport(ActivityKit)
@available(iOS 16.2, *)
@MainActor
final class WalkLiveActivityController {
  static let shared = WalkLiveActivityController()

  /// 记录中的状态超过这么久没更新，就显示「记录已中断」。Dart 端每 15 秒推一次心跳。
  private let staleAfter: TimeInterval = 5 * 60

  private var activity: Activity<WalkLiveActivityAttributes>?

  /// 上一次的处理还没做完时排队，保证开始 / 更新 / 结束按顺序执行
  private var pending: Task<Void, Never>?

  func apply(_ args: [String: Any]) {
    let phase = args["phase"] as? String ?? "idle"
    let state = WalkLiveActivityAttributes.ContentState(snapshot: args, now: Date())
    let previous = pending
    pending = Task { @MainActor in
      await previous?.value
      if phase == "recording" || phase == "paused" {
        await self.show(state)
      } else {
        // 待开始：记录结束了，或者 App 重启后清掉上次残留的
        await self.endAll()
      }
    }
  }

  private func show(_ state: WalkLiveActivityAttributes.ContentState) async {
    // 已暂停时不会再有心跳，不设过期时间，免得暂停一会儿就显示「中断」
    let stale = state.paused ? nil : Date().addingTimeInterval(staleAfter)
    let content = ActivityContent(state: state, staleDate: stale, relevanceScore: 100)
    if let current = currentActivity() {
      await current.update(content)
      return
    }
    // 用户在系统设置里关掉了实时活动：不弹任何提示，记录照常
    guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
    do {
      activity = try Activity.request(
        attributes: WalkLiveActivityAttributes(),
        content: content,
        pushType: nil
      )
    } catch {
      // 常见原因：App 在后台（系统只允许在前台开始）、用户把它划掉了、数量超限
      NSLog("WalkLiveActivity: 无法开始实时活动：\(error)")
    }
  }

  /// 正在显示的那一个。App 被杀掉重启后，内存里没有引用，从系统里找回来。
  private func currentActivity() -> Activity<WalkLiveActivityAttributes>? {
    if let a = activity, a.activityState == .active { return a }
    activity = Activity<WalkLiveActivityAttributes>.activities.first { $0.activityState == .active }
    return activity
  }

  private func endAll() async {
    for a in Activity<WalkLiveActivityAttributes>.activities {
      await a.end(nil, dismissalPolicy: .immediate)
    }
    activity = nil
  }
}

@available(iOS 16.1, *)
extension WalkLiveActivityAttributes.ContentState {
  /// 从小组件快照（WalkWidgetSnapshot.toMap）里取出要显示的几项。
  init(snapshot: [String: Any], now: Date) {
    let elapsedMs = (snapshot["liveElapsedMs"] as? NSNumber)?.doubleValue ?? 0
    let elapsed = max(0, elapsedMs / 1000)
    self.init(
      paused: (snapshot["phase"] as? String) == "paused",
      distanceKm: snapshot["liveKm"] as? String ?? "0.00",
      timerStart: now.addingTimeInterval(-elapsed),
      elapsedText: WalkLiveActivityAttributes.ContentState.format(seconds: Int(elapsed)),
      speed: snapshot["liveSpeed"] as? String ?? "—",
      gps: snapshot["gps"] as? String ?? ""
    )
  }

  /// 27:48 或 1:05:09，和 App 里的写法一致
  static func format(seconds: Int) -> String {
    let h = seconds / 3600, m = seconds % 3600 / 60, s = seconds % 60
    return h > 0
      ? String(format: "%d:%02d:%02d", h, m, s)
      : String(format: "%02d:%02d", m, s)
  }
}
#endif
