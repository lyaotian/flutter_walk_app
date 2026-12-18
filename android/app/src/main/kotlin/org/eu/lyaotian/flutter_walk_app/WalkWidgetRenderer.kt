package org.eu.lyaotian.flutter_walk_app

import android.content.Context
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

/** 把快照画成 RemoteViews。宽版 4×2 和紧凑版 2×2 各一个。 */
object WalkWidgetRenderer {
    private fun visible(show: Boolean): Int = if (show) View.VISIBLE else View.GONE

    /** 记录中：从「收到快照的时刻」往回推已记录的时长，计时控件自己往下走。已暂停：固定在那个时长。 */
    private fun bindChronometer(views: RemoteViews, id: Int, v: WalkWidgetView) {
        if (v.phase == WalkWidgetSnapshot.RECORDING) {
            views.setChronometer(id, v.receivedAt - v.liveElapsedMs, null, true)
        } else {
            views.setChronometer(id, SystemClock.elapsedRealtime() - v.liveElapsedMs, null, false)
        }
    }

    private fun speedText(context: Context, v: WalkWidgetView): String =
        if (v.liveSpeed == "—") "—" else context.getString(R.string.widget_speed_value, v.liveSpeed)

    private fun subtitle(context: Context, v: WalkWidgetView): String = when {
        v.stale -> context.getString(R.string.widget_sub_stale)
        v.phase == WalkWidgetSnapshot.RECORDING ->
            if (v.gps.isNotEmpty()) context.getString(R.string.widget_sub_recording_gps, v.gps)
            else context.getString(R.string.widget_sub_recording)
        v.phase == WalkWidgetSnapshot.PAUSED -> context.getString(R.string.widget_sub_paused)
        else -> context.getString(R.string.widget_sub_idle)
    }

    fun wide(context: Context, snapshot: WalkWidgetSnapshot): RemoteViews {
        val v = WalkWidgetStore.resolve(snapshot)
        val paused = v.phase == WalkWidgetSnapshot.PAUSED
        val views = RemoteViews(context.packageName, R.layout.widget_wide)

        views.setOnClickPendingIntent(R.id.widget_root, WalkWidgetIntents.openApp(context))
        views.setTextViewText(R.id.widget_distance, if (v.running) v.liveKm else v.todayKm)
        views.setTextViewText(
            R.id.widget_hint,
            context.getString(if (v.running) R.string.widget_hint_live else R.string.widget_hint_today),
        )
        views.setTextViewText(R.id.widget_sub, subtitle(context, v))

        // 右上角：待开始是开始按钮，记录中是状态标签
        views.setViewVisibility(R.id.widget_live_pill, visible(v.running))
        views.setTextViewText(
            R.id.widget_live_text,
            context.getString(if (paused) R.string.widget_paused else R.string.widget_recording),
        )
        views.setViewVisibility(R.id.widget_action_start, visible(!v.running))
        views.setOnClickPendingIntent(
            R.id.widget_action_start,
            WalkWidgetIntents.action(context, WalkWidgetIntents.START),
        )

        // 底部：待开始是三项概览，记录中是时长、速度和两个按钮
        views.setViewVisibility(R.id.widget_stats_idle, visible(!v.running))
        views.setViewVisibility(R.id.widget_stats_run, visible(v.running))
        views.setTextViewText(R.id.widget_stat_count, context.getString(R.string.widget_count_value, v.todayCount))
        views.setTextViewText(R.id.widget_stat_duration, v.todayDuration)
        views.setTextViewText(R.id.widget_stat_last, v.lastTime)

        if (v.running) {
            bindChronometer(views, R.id.widget_run_time, v)
            views.setTextViewText(R.id.widget_run_speed, speedText(context, v))
            views.setImageViewResource(
                R.id.widget_btn_pause_icon,
                if (paused) R.drawable.ic_widget_play else R.drawable.ic_widget_pause,
            )
            views.setTextViewText(
                R.id.widget_btn_pause_label,
                context.getString(if (paused) R.string.widget_resume else R.string.widget_pause),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_pause,
                WalkWidgetIntents.action(
                    context,
                    if (paused) WalkWidgetIntents.RESUME else WalkWidgetIntents.PAUSE,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_stop,
                WalkWidgetIntents.action(context, WalkWidgetIntents.STOP),
            )
        }
        return views
    }

    fun small(context: Context, snapshot: WalkWidgetSnapshot): RemoteViews {
        val v = WalkWidgetStore.resolve(snapshot)
        val paused = v.phase == WalkWidgetSnapshot.PAUSED
        val views = RemoteViews(context.packageName, R.layout.widget_small)

        views.setOnClickPendingIntent(R.id.widget_root, WalkWidgetIntents.openApp(context))
        views.setTextViewText(
            R.id.widget_label,
            context.getString(
                when {
                    !v.running -> R.string.widget_small_today
                    paused -> R.string.widget_paused
                    else -> R.string.widget_recording
                },
            ),
        )
        views.setViewVisibility(R.id.widget_live_dot, visible(v.running))
        views.setTextViewText(R.id.widget_distance, if (v.running) v.liveKm else v.todayKm)

        // 副标题：待开始写次数，记录中换成走动的计时
        views.setViewVisibility(R.id.widget_sub, visible(!v.running))
        views.setViewVisibility(R.id.widget_run_time, visible(v.running))
        views.setTextViewText(R.id.widget_sub, context.getString(R.string.widget_small_count, v.todayCount))

        views.setViewVisibility(R.id.widget_row_idle, visible(!v.running))
        views.setViewVisibility(R.id.widget_row_run, visible(v.running))
        views.setOnClickPendingIntent(
            R.id.widget_btn_start,
            WalkWidgetIntents.action(context, WalkWidgetIntents.START),
        )

        if (v.running) {
            bindChronometer(views, R.id.widget_run_time, v)
            views.setImageViewResource(
                R.id.widget_btn_pause,
                if (paused) R.drawable.ic_widget_play else R.drawable.ic_widget_pause,
            )
            views.setContentDescription(
                R.id.widget_btn_pause,
                context.getString(if (paused) R.string.widget_resume else R.string.widget_pause),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_pause,
                WalkWidgetIntents.action(
                    context,
                    if (paused) WalkWidgetIntents.RESUME else WalkWidgetIntents.PAUSE,
                ),
            )
            views.setOnClickPendingIntent(
                R.id.widget_btn_stop,
                WalkWidgetIntents.action(context, WalkWidgetIntents.STOP),
            )
        }
        return views
    }
}
