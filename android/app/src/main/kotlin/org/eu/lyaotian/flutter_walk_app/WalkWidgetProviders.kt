package org.eu.lyaotian.flutter_walk_app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.util.Log

private const val TAG = "WalkWidget"

/** 宽版 4×2。 */
class WalkWidgetWideProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        try {
            appWidgetManager.updateAppWidget(
                appWidgetIds,
                WalkWidgetRenderer.wide(context, WalkWidgetStore.load(context)),
            )
        } catch (e: Exception) {
            Log.e(TAG, "更新宽版小组件失败", e)
        }
    }
}

/** 紧凑版 2×2。 */
class WalkWidgetSmallProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        try {
            appWidgetManager.updateAppWidget(
                appWidgetIds,
                WalkWidgetRenderer.small(context, WalkWidgetStore.load(context)),
            )
        } catch (e: Exception) {
            Log.e(TAG, "更新紧凑版小组件失败", e)
        }
    }
}

/** App 收到新数据后，刷新桌面上所有已经放置的小组件。 */
object WalkWidgetUpdater {
    fun updateAll(context: Context) {
        try {
            val manager = AppWidgetManager.getInstance(context)
            val snapshot = WalkWidgetStore.load(context)

            val wideIds = manager.getAppWidgetIds(ComponentName(context, WalkWidgetWideProvider::class.java))
            if (wideIds.isNotEmpty()) {
                manager.updateAppWidget(wideIds, WalkWidgetRenderer.wide(context, snapshot))
            }

            val smallIds = manager.getAppWidgetIds(ComponentName(context, WalkWidgetSmallProvider::class.java))
            if (smallIds.isNotEmpty()) {
                manager.updateAppWidget(smallIds, WalkWidgetRenderer.small(context, snapshot))
            }
        } catch (e: Exception) {
            Log.e(TAG, "刷新小组件失败", e)
        }
    }
}
