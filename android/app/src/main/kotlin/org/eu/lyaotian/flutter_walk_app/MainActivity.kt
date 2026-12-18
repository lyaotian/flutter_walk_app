package org.eu.lyaotian.flutter_walk_app

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** 和 Dart 端 lib/widget/widget_bridge.dart 里的 channelName 保持一致。 */
object WalkWidgetChannel {
    const val NAME = "org.eu.lyaotian.flutter_walk_app/widget"
}

class MainActivity : FlutterActivity() {
    private var widgetChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // 只在全新启动时接收小组件指令。
        // 进程被系统杀掉后从最近任务恢复时 savedInstanceState 不为空，
        // 否则会把当初点「开始」的那个 intent 再执行一遍，凭空开始一次记录。
        if (savedInstanceState == null) {
            WalkWidgetActions.offer(intent)
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WalkWidgetChannel.NAME)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "update" -> {
                    val args = call.arguments as? Map<*, *>
                    if (args == null) {
                        result.error("bad_args", "update 需要一个 Map 参数", null)
                    } else {
                        WalkWidgetStore.save(applicationContext, args)
                        WalkWidgetUpdater.updateAll(applicationContext)
                        result.success(null)
                    }
                }
                "takePendingAction" -> result.success(WalkWidgetActions.take())
                else -> result.notImplemented()
            }
        }
        widgetChannel = channel
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        // App 已经在运行时再点小组件按钮：通知 Dart 来取指令
        if (WalkWidgetActions.offer(intent)) {
            widgetChannel?.invokeMethod("actionAvailable", null)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        widgetChannel?.setMethodCallHandler(null)
        widgetChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
