package dev.namdev.habits.widget

import kotlinx.serialization.Serializable

/** How a widget row reacts to a tap. Mirrors `WidgetTap` in the Pigeon file. */
@Serializable
enum class TapKind { TOGGLE, INCREMENT, OPEN }

@Serializable
data class WidgetRow(
    val id: Long,
    val emoji: String,
    val name: String,
    /** ARGB. */
    val color: Long,
    val amount: Long,
    val target: Long,
    val tap: TapKind,
    val subtitle: String,
) {
    val done: Boolean get() = amount >= target
}

/** What the widget shows: the last snapshot the app sent, plus taps made since. */
@Serializable
data class WidgetState(
    /** Days since 1970-01-01, like the app's `Day.epochDay`. */
    val epochDay: Long,
    val title: String,
    val emptyText: String,
    val staleText: String,
    val rows: List<WidgetRow>,
) {
    /** The snapshot is from an earlier day: the app has to send today's list. */
    fun isStale(today: Long): Boolean = today != epochDay

    val doneCount: Int get() = rows.count { it.done }

    /**
     * Applies a tap on [habitId] at once, so the widget reacts without waiting
     * for the app, and returns the tap for the app to save. Null when the tap
     * changes nothing here: a stale day, an unknown habit or a row that opens
     * the app.
     */
    fun tap(habitId: Long, today: Long): Pair<WidgetState, QueuedTap>? {
        if (isStale(today)) return null
        val row = rows.firstOrNull { it.id == habitId } ?: return null
        val delta = when (row.tap) {
            TapKind.TOGGLE -> if (row.done) -row.amount else row.target - row.amount
            TapKind.INCREMENT -> if (row.done) return null else 1L
            TapKind.OPEN -> return null
        }
        val updated = copy(rows = rows.map { if (it.id == habitId) it.copy(amount = it.amount + delta) else it })
        return updated to QueuedTap(habitId, epochDay, delta)
    }
}

/** A tap the app hasn't saved yet. */
@Serializable
data class QueuedTap(val habitId: Long, val epochDay: Long, val delta: Long)
