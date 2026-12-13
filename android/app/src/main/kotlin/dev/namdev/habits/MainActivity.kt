package dev.namdev.habits

import dev.namdev.habits.bridge.HabitsFlutterApi
import dev.namdev.habits.bridge.HabitsHostApi
import dev.namdev.habits.bridge.HostBridge
import dev.namdev.habits.widget.WidgetEvents
import dev.namdev.habits.widget.WidgetStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import kotlinx.coroutines.MainScope
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {
    private val scope = MainScope()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        HabitsHostApi.setUp(messenger, HostBridge(this, WidgetStore.from(this), scope))
        val flutterApi = HabitsFlutterApi(messenger)
        // Widget taps while the app runs are saved straight away.
        WidgetEvents.listener = {
            scope.launch { runCatching { flutterApi.pendingCheckInsAdded() } }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        WidgetEvents.listener = null
        HabitsHostApi.setUp(flutterEngine.dartExecutor.binaryMessenger, null)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
