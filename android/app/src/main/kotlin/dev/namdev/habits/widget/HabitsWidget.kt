package dev.namdev.habits.widget

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.actionStartActivity
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetReceiver
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.lazy.LazyColumn
import androidx.glance.appwidget.lazy.items
import androidx.glance.appwidget.provideContent
import androidx.glance.appwidget.updateAll
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import dev.namdev.habits.MainActivity
import dev.namdev.habits.R
import java.time.LocalDate

/** Today's habits on the home screen. Tapping a row checks it in. */
class HabitsWidget : GlanceAppWidget() {
    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val store = WidgetStore.from(context)
        provideContent {
            val state by store.state.collectAsState()
            GlanceTheme {
                Content(state, LocalDate.now().toEpochDay())
            }
        }
    }
}

class HabitsWidgetReceiver : GlanceAppWidgetReceiver() {
    override val glanceAppWidget: GlanceAppWidget = HabitsWidget()
}

private val HabitIdKey = ActionParameters.Key<Long>("habitId")

/** Checks a habit in from the widget; the app saves it the next time it runs. */
class TapHabitAction : ActionCallback {
    override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
        val habitId = parameters[HabitIdKey] ?: return
        if (!WidgetStore.from(context).tap(habitId, LocalDate.now().toEpochDay())) return
        HabitsWidget().updateAll(context)
        WidgetEvents.tapsQueued()
    }
}

/** Tells a running app that the widget queued taps. */
object WidgetEvents {
    @Volatile
    var listener: (() -> Unit)? = null

    fun tapsQueued() {
        listener?.invoke()
    }
}

@Composable
private fun Content(state: WidgetState?, today: Long) {
    val context = LocalContext.current
    val openApp = actionStartActivity<MainActivity>()
    val colors = GlanceTheme.colors
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            .background(colors.widgetBackground)
            .cornerRadius(20.dp)
            .padding(14.dp),
    ) {
        Row(
            modifier = GlanceModifier.fillMaxWidth().clickable(openApp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(
                text = state?.title ?: context.getString(R.string.app_name),
                style = TextStyle(color = colors.onSurface, fontSize = 16.sp, fontWeight = FontWeight.Bold),
                modifier = GlanceModifier.defaultWeight(),
            )
            if (state != null && !state.isStale(today) && state.rows.isNotEmpty()) {
                Text(
                    text = "${state.doneCount}/${state.rows.size}",
                    style = TextStyle(color = colors.primary, fontSize = 16.sp, fontWeight = FontWeight.Bold),
                )
            }
        }
        Spacer(GlanceModifier.height(8.dp))
        when {
            state == null -> Message(context.getString(R.string.widget_open_app))
            state.isStale(today) -> Message(state.staleText)
            state.rows.isEmpty() -> Message(state.emptyText)
            else -> LazyColumn {
                items(state.rows, itemId = { it.id }) { row -> HabitRow(row) }
            }
        }
    }
}

@Composable
private fun Message(text: String) {
    Text(
        text = text,
        style = TextStyle(color = GlanceTheme.colors.onSurfaceVariant, fontSize = 14.sp),
        modifier = GlanceModifier.fillMaxWidth().clickable(actionStartActivity<MainActivity>()),
    )
}

@Composable
private fun HabitRow(row: WidgetRow) {
    val context = LocalContext.current
    val colors = GlanceTheme.colors
    val accent = ColorProvider(Color(row.color.toInt()))
    val action = when (row.tap) {
        TapKind.OPEN -> actionStartActivity<MainActivity>()
        else -> actionRunCallback<TapHabitAction>(actionParametersOf(HabitIdKey to row.id))
    }
    val state = context.getString(if (row.done) R.string.widget_done else R.string.widget_not_done)
    Row(
        modifier = GlanceModifier
            .fillMaxWidth()
            .padding(vertical = 5.dp)
            .clickable(action)
            .semantics { contentDescription = "${row.name}, $state" },
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(text = row.emoji, style = TextStyle(fontSize = 20.sp))
        Spacer(GlanceModifier.width(10.dp))
        Column(modifier = GlanceModifier.defaultWeight()) {
            Text(
                text = row.name,
                maxLines = 1,
                style = TextStyle(color = colors.onSurface, fontSize = 14.sp, fontWeight = FontWeight.Medium),
            )
            if (row.subtitle.isNotEmpty()) {
                Text(
                    text = row.subtitle,
                    maxLines = 1,
                    style = TextStyle(color = colors.onSurfaceVariant, fontSize = 12.sp),
                )
            }
        }
        Spacer(GlanceModifier.width(8.dp))
        if (row.tap == TapKind.TOGGLE) {
            Image(
                provider = ImageProvider(if (row.done) R.drawable.widget_done else R.drawable.widget_todo),
                contentDescription = null,
                colorFilter = ColorFilter.tint(accent),
                modifier = GlanceModifier.size(28.dp),
            )
        } else {
            Text(
                text = "${row.amount}/${row.target}",
                style = TextStyle(color = accent, fontSize = 14.sp, fontWeight = FontWeight.Bold),
            )
        }
    }
}
