// 实时活动（灵动岛 / 锁屏）的数据结构。
//
// 这个文件有两份，内容必须完全相同：
//   ios/Runner/WalkLiveActivityAttributes.swift            （App 用来开始 / 更新实时活动）
//   ios/WalkLiveActivity/WalkLiveActivityAttributes.swift  （扩展用来画灵动岛和锁屏）
// 系统按类型名和字段把 App 推送的状态交给扩展，两边对不上就显示不出来。
// 改一份就要同步改另一份；test/platform/ios_live_activity_test.dart 会检查两份是否一致。

import Foundation

#if canImport(ActivityKit)
import ActivityKit

@available(iOS 16.1, *)
struct WalkLiveActivityAttributes: ActivityAttributes {
  /// 会随记录变化的部分。文字都由 Dart 端格式化好，这里只负责显示。
  struct ContentState: Codable, Hashable {
    /// true = 已暂停
    var paused: Bool

    /// 本次距离，如 "2.36"
    var distanceKm: String

    /// 记录中时，计时从这个时刻往后走（= 收到状态的时刻 - 已记录时长），
    /// 系统自己让数字每秒跳动，不需要 App 每秒推送。
    var timerStart: Date

    /// 已暂停时显示的固定时长，如 "27:48"
    var elapsedText: String

    /// 当前速度，如 "5.4"；暂停或没有速度时是 "—"
    var speed: String

    /// GPS 精度，如 "±5 m"；没有时为空
    var gps: String
  }

  // 不随记录变化的部分：暂时不需要，留空即可。
}
#endif
