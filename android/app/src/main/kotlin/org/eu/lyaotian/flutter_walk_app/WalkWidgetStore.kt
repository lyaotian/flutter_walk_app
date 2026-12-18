package org.eu.lyaotian.flutter_walk_app

import android.content.Context
import android.os.SystemClock
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * 小组件要显示的快照。字段含义见 Dart 端 lib/widget/widget_models.dart。
 * 文字都是 Dart 端格式化好的，这里只负责存和画。
 */
data class WalkWidgetSnapshot(
    val phase: String,
    val date: String,
    val todayKm: String,
    val todayCount: Int,
    val todayDuration: String,
    val lastTime: String,
    val liveKm: String,
    val liveElapsedMs: Long,
    val liveSpeed: String,
    val gps: String,
    /** 收到这份快照时的 SystemClock.elapsedRealtime()，用来判断记录有没有中断 */
    val receivedAt: Long,
) {
    companion object {
        const val IDLE = "idle"
        const val RECORDING = "recording"
        const val PAUSED = "paused"
    }
}

/** 渲染时真正用到的数据：已经处理了「过了午夜」和「记录中断」两种情况。 */
data class WalkWidgetView(
    val phase: String,
    /** 记录中的快照太久没有更新，认为 App 已经被关掉 */
    val stale: Boolean,
    val todayKm: String,
    val todayCount: Int,
    val todayDuration: String,
    val lastTime: String,
    val liveKm: String,
    val liveElapsedMs: Long,
    val liveSpeed: String,
    val gps: String,
    val receivedAt: Long,
) {
    val running: Boolean get() = phase != WalkWidgetSnapshot.IDLE
}

object WalkWidgetStore {
    private const val FILE = "walk_widget"

    /** 记录中的快照超过这个时间没更新，就当作记录已中断。Dart 端每 15 秒推一次心跳。 */
    const val STALE_MS = 5 * 60 * 1000L

    fun save(context: Context, args: Map<*, *>) {
        fun text(key: String, fallback: String): String = (args[key] as? String) ?: fallback
        fun number(key: String): Long = (args[key] as? Number)?.toLong() ?: 0L
        context.getSharedPreferences(FILE, Context.MODE_PRIVATE).edit()
            .putString("phase", text("phase", WalkWidgetSnapshot.IDLE))
            .putString("date", text("date", ""))
            .putString("todayKm", text("todayKm", "0.00"))
            .putInt("todayCount", number("todayCount").toInt())
            .putString("todayDuration", text("todayDuration", "0 分"))
            .putString("lastTime", text("lastTime", "—"))
            .putString("liveKm", text("liveKm", "0.00"))
            .putLong("liveElapsedMs", number("liveElapsedMs"))
            .putString("liveSpeed", text("liveSpeed", "—"))
            .putString("gps", text("gps", ""))
            .putLong("receivedAt", SystemClock.elapsedRealtime())
            .apply()
    }

    fun load(context: Context): WalkWidgetSnapshot {
        val p = context.getSharedPreferences(FILE, Context.MODE_PRIVATE)
        return WalkWidgetSnapshot(
            phase = p.getString("phase", WalkWidgetSnapshot.IDLE) ?: WalkWidgetSnapshot.IDLE,
            date = p.getString("date", "") ?: "",
            todayKm = p.getString("todayKm", "0.00") ?: "0.00",
            todayCount = p.getInt("todayCount", 0),
            todayDuration = p.getString("todayDuration", "0 分") ?: "0 分",
            lastTime = p.getString("lastTime", "—") ?: "—",
            liveKm = p.getString("liveKm", "0.00") ?: "0.00",
            liveElapsedMs = p.getLong("liveElapsedMs", 0L),
            liveSpeed = p.getString("liveSpeed", "—") ?: "—",
            gps = p.getString("gps", "") ?: "",
            receivedAt = p.getLong("receivedAt", 0L),
        )
    }

    /** 手机当前时区的今天，格式和 Dart 端的 widgetDateKey 一致。 */
    fun todayKey(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

    fun resolve(
        s: WalkWidgetSnapshot,
        today: String = todayKey(),
        now: Long = SystemClock.elapsedRealtime(),
    ): WalkWidgetView {
        // 手机重启后 elapsedRealtime 会归零，now 比收到时间还小，同样认为已经中断
        val stale = s.phase == WalkWidgetSnapshot.RECORDING &&
            (now < s.receivedAt || now - s.receivedAt > STALE_MS)
        val phase = if (stale) WalkWidgetSnapshot.IDLE else s.phase
        // 快照里的今日数字属于哪一天；过了午夜还没打开 App 时，不能继续显示昨天的
        val sameDay = s.date == today
        return WalkWidgetView(
            phase = phase,
            stale = stale,
            todayKm = if (sameDay) s.todayKm else "0.00",
            todayCount = if (sameDay) s.todayCount else 0,
            todayDuration = if (sameDay) s.todayDuration else "0 分",
            lastTime = if (sameDay) s.lastTime else "—",
            liveKm = s.liveKm,
            liveElapsedMs = s.liveElapsedMs,
            liveSpeed = s.liveSpeed,
            gps = s.gps,
            receivedAt = s.receivedAt,
        )
    }
}
