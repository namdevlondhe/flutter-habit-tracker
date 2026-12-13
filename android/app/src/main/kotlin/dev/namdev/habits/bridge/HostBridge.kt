package dev.namdev.habits.bridge

import android.app.Activity
import android.view.WindowManager
import androidx.glance.appwidget.updateAll
import dev.namdev.habits.widget.HabitsWidget
import dev.namdev.habits.widget.TapKind
import dev.namdev.habits.widget.WidgetRow
import dev.namdev.habits.widget.WidgetState
import dev.namdev.habits.widget.WidgetStore
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.launch

/** The Android side of `pigeons/host_api.dart`. Calls arrive on the main thread. */
class HostBridge(
    private val activity: Activity,
    private val store: WidgetStore,
    private val scope: CoroutineScope,
) : HabitsHostApi {
    override fun updateWidget(snapshot: WidgetSnapshot) {
        store.save(snapshot.toState())
        val context = activity.applicationContext
        scope.launch { HabitsWidget().updateAll(context) }
    }

    override fun takePendingCheckIns(): List<PendingCheckIn> =
        store.takePending().map { PendingCheckIn(habitId = it.habitId, epochDay = it.epochDay, delta = it.delta) }

    override fun setKeepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
    }
}

fun WidgetSnapshot.toState(): WidgetState =
    WidgetState(
        epochDay = epochDay,
        title = title,
        emptyText = emptyText,
        staleText = staleText,
        rows = habits.map {
            WidgetRow(
                id = it.id,
                emoji = it.emoji,
                name = it.name,
                color = it.color,
                amount = it.amount,
                target = it.target,
                tap = when (it.tap) {
                    WidgetTap.TOGGLE -> TapKind.TOGGLE
                    WidgetTap.INCREMENT -> TapKind.INCREMENT
                    WidgetTap.OPEN -> TapKind.OPEN
                },
                subtitle = it.progressText,
            )
        },
    )
