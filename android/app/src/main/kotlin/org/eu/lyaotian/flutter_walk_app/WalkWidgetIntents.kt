package org.eu.lyaotian.flutter_walk_app

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.SystemClock

/** 小组件上的点击：打开 App，或者让 App 执行开始 / 暂停 / 继续 / 结束。 */
object WalkWidgetIntents {
    private const val PREFIX = "org.eu.lyaotian.flutter_walk_app.widget."
    const val START = PREFIX + "START"
    const val PAUSE = PREFIX + "PAUSE"
    const val RESUME = PREFIX + "RESUME"
    const val STOP = PREFIX + "STOP"

    private fun flags(): Int = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

    private fun base(context: Context): Intent =
        Intent(context, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }

    /** 点卡片本身：只是打开 App。 */
    fun openApp(context: Context): PendingIntent {
        val intent = base(context).apply {
            action = Intent.ACTION_MAIN
            addCategory(Intent.CATEGORY_LAUNCHER)
        }
        return PendingIntent.getActivity(context, 1, intent, flags())
    }

    /**
     * 点动作按钮：打开 App 并带上指令。
     * PendingIntent 的身份不看 extras，所以每个动作用不同的 action 和 requestCode。
     */
    fun action(context: Context, action: String): PendingIntent {
        val code = when (action) {
            START -> 2
            PAUSE -> 3
            RESUME -> 4
            else -> 5
        }
        val intent = base(context).apply { this.action = action }
        return PendingIntent.getActivity(context, code, intent, flags())
    }
}

/** App 收到的小组件指令。只保留最近一条，超过一分钟没人取就作废。 */
object WalkWidgetActions {
    private const val EXPIRE_MS = 60_000L

    private var pending: String? = null
    private var pendingAt: Long = 0L

    private fun nameOf(action: String?): String? = when (action) {
        WalkWidgetIntents.START -> "start"
        WalkWidgetIntents.PAUSE -> "pause"
        WalkWidgetIntents.RESUME -> "resume"
        WalkWidgetIntents.STOP -> "stop"
        else -> null
    }

    /** 记下 intent 里的指令。返回 true 表示这是一条小组件指令。 */
    @Synchronized
    fun offer(intent: Intent?): Boolean {
        val name = nameOf(intent?.action) ?: return false
        pending = name
        pendingAt = SystemClock.elapsedRealtime()
        return true
    }

    /** 取走指令，取一次就清掉；过期的返回 null。 */
    @Synchronized
    fun take(): String? {
        val name = pending
        pending = null
        if (name == null) return null
        return if (SystemClock.elapsedRealtime() - pendingAt <= EXPIRE_MS) name else null
    }
}
