package dev.namdev.habits.widget

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetStoreTest {
    private val today = 20_800L

    private class MapStore : KeyValueStore {
        val values = mutableMapOf<String, String>()

        override fun get(key: String): String? = values[key]

        override fun put(values: Map<String, String?>) {
            values.forEach { (key, value) -> if (value == null) this.values.remove(key) else this.values[key] = value }
        }
    }

    private fun row(id: Long, tap: TapKind, amount: Long = 0, target: Long = 1) =
        WidgetRow(id, "✅", "Habit $id", 0xFF43A047, amount, target, tap, "")

    private val sample = WidgetState(
        epochDay = today,
        title = "Today",
        emptyText = "Nothing due",
        staleText = "Open the app",
        rows = listOf(
            row(1, TapKind.TOGGLE),
            row(2, TapKind.INCREMENT, amount = 7, target = 8),
            row(3, TapKind.OPEN, target = 20),
        ),
    )

    @Test
    fun `toggling fills the target and toggling again clears it`() {
        val (on, first) = sample.tap(1, today)!!
        assertEquals(1L, on.rows[0].amount)
        assertEquals(QueuedTap(1, today, 1), first)
        val (off, second) = on.tap(1, today)!!
        assertEquals(0L, off.rows[0].amount)
        assertEquals(QueuedTap(1, today, -1), second)
        assertEquals(0, off.doneCount)
    }

    @Test
    fun `counting stops at the target`() {
        val (done, tap) = sample.tap(2, today)!!
        assertTrue(done.rows[1].done)
        assertEquals(1L, tap.delta)
        assertNull(done.tap(2, today))
    }

    @Test
    fun `rows that open the app, unknown habits and old days change nothing`() {
        assertNull(sample.tap(3, today))
        assertNull(sample.tap(99, today))
        assertNull(sample.tap(1, today + 1))
        assertTrue(sample.isStale(today + 1))
    }

    @Test
    fun `taps are saved and handed over once, oldest first`() {
        val store = WidgetStore(MapStore())
        assertFalse(store.tap(1, today))
        store.save(sample)
        assertTrue(store.tap(1, today))
        assertTrue(store.tap(2, today))
        // The widget redraws from the flow.
        assertEquals(2, store.state.value!!.doneCount)
        assertEquals(listOf(QueuedTap(1, today, 1), QueuedTap(2, today, 1)), store.takePending())
        assertEquals(emptyList<QueuedTap>(), store.takePending())
    }

    @Test
    fun `a new snapshot replaces the optimistic state but keeps the queue`() {
        val store = WidgetStore(MapStore())
        store.save(sample)
        store.tap(1, today)
        store.save(sample)
        assertEquals(0L, store.state.value!!.rows[0].amount)
        assertEquals(1, store.takePending().size)
    }

    @Test
    fun `a new store reads what an earlier one saved`() {
        val storage = MapStore()
        WidgetStore(storage).apply {
            save(sample)
            tap(1, today)
        }
        val reopened = WidgetStore(storage)
        assertEquals(1L, reopened.state.value!!.rows[0].amount)
        assertEquals(listOf(QueuedTap(1, today, 1)), reopened.takePending())
    }

    @Test
    fun `unreadable saved values are dropped instead of crashing the widget`() {
        val storage = MapStore()
        storage.values["state"] = "{not json"
        storage.values["queue"] = "[1, 2]"
        val store = WidgetStore(storage)
        assertNull(store.state.value)
        assertEquals(emptyList<QueuedTap>(), store.takePending())
    }
}
