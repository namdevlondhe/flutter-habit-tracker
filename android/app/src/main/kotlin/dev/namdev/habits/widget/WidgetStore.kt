package dev.namdev.habits.widget

import android.content.Context
import android.content.SharedPreferences
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.serialization.SerializationException
import kotlinx.serialization.json.Json

/** Where the store keeps its two strings. Tests use a map. */
interface KeyValueStore {
    fun get(key: String): String?

    fun put(values: Map<String, String?>)
}

class SharedPreferencesStore(private val prefs: SharedPreferences) : KeyValueStore {
    override fun get(key: String): String? = prefs.getString(key, null)

    override fun put(values: Map<String, String?>) {
        val editor = prefs.edit()
        values.forEach { (key, value) -> editor.putString(key, value) }
        editor.commit()
    }
}

/**
 * The widget's state and the taps waiting for the app. The widget and the
 * app's platform channel run on different threads, so every write holds
 * the lock.
 */
class WidgetStore(private val storage: KeyValueStore) {
    private val json = Json { ignoreUnknownKeys = true }
    private val _state = MutableStateFlow(decode(storage.get(STATE)) { json.decodeFromString<WidgetState>(it) })

    /**
     * What the widget shows. Glance keeps its composition alive between
     * updates and only redraws when state it reads changes, so the widget
     * collects this flow.
     */
    val state: StateFlow<WidgetState?> = _state.asStateFlow()

    @Synchronized
    fun save(state: WidgetState) {
        storage.put(mapOf(STATE to json.encodeToString(state)))
        _state.value = state
    }

    /** Applies a tap and queues it. Returns false when the tap changed nothing. */
    @Synchronized
    fun tap(habitId: Long, today: Long): Boolean {
        val (updated, tap) = _state.value?.tap(habitId, today) ?: return false
        storage.put(
            mapOf(
                STATE to json.encodeToString(updated),
                QUEUE to json.encodeToString(pending() + tap),
            ),
        )
        _state.value = updated
        return true
    }

    /** Returns the queued taps and empties the queue. */
    @Synchronized
    fun takePending(): List<QueuedTap> {
        val taps = pending()
        if (taps.isNotEmpty()) storage.put(mapOf(QUEUE to null))
        return taps
    }

    private fun pending(): List<QueuedTap> =
        decode(storage.get(QUEUE)) { json.decodeFromString<List<QueuedTap>>(it) } ?: emptyList()

    /** A value written by an older version that no longer parses is dropped. */
    private fun <T> decode(text: String?, parse: (String) -> T): T? =
        try {
            text?.let(parse)
        } catch (_: SerializationException) {
            null
        } catch (_: IllegalArgumentException) {
            null
        }

    companion object {
        private const val STATE = "state"
        private const val QUEUE = "queue"

        @Volatile
        private var instance: WidgetStore? = null

        /** One store per process, so the widget sees the app's writes. */
        fun from(context: Context): WidgetStore =
            instance ?: synchronized(this) {
                instance ?: WidgetStore(
                    SharedPreferencesStore(
                        context.applicationContext.getSharedPreferences("habits_widget", Context.MODE_PRIVATE),
                    ),
                ).also { instance = it }
            }
    }
}
