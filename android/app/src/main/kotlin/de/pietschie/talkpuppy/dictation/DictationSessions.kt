package de.pietschie.talkpuppy.dictation

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import de.pietschie.talkpuppy.R
import java.util.UUID

/** Why a dictation failed, with the message to show for it. */
enum class DictationError(val message: Int) {
    NO_MODEL(R.string.overlay_error_no_model),
    MODEL_LOAD(R.string.overlay_error_model_load),
    MICROPHONE(R.string.overlay_error_microphone),
    TRANSCRIPTION(R.string.overlay_error_transcription),
    BUSY(R.string.overlay_error_busy),

    /** The engine or the microphone never got going. */
    STARTUP(R.string.overlay_error_startup),
}

/** Who a dictation belongs to: gets its progress and outcome. */
interface DictationClient {
    fun onRecording()

    /** Auto-stop sessions: the first words were heard. */
    fun onSpeech() {}
    fun onTranscribing()

    /** Microphone level 0..1 while recording. */
    fun onLevel(level: Float) {}

    /** The transcript, "" if nothing was recognized. The session is over. */
    fun onResult(text: String)

    /** The session is over. */
    fun onError(error: DictationError)
}

/** Commands to the Dart side, see [EngineLine]. */
interface DictationLine {
    fun send(method: String, args: Map<String, Any?> = emptyMap())
}

/** Runs [action] later; the returned function cancels it. */
fun interface Scheduler {
    fun schedule(delayMs: Long, action: () -> Unit): () -> Unit
}

/**
 * The dictations of every Android front end (floating button, voice
 * keyboard, speech popup, recognition service). There is one microphone and
 * one model, so only one runs at a time: a front end [claim]s it, [begin]s
 * recording, then [stop]s or [cancel]s. Main thread only.
 */
class DictationSessions(
    createLine: (onMessage: (String, Map<String, Any?>) -> Unit) -> DictationLine,
    private val scheduler: Scheduler,
    private val newId: () -> String = { UUID.randomUUID().toString() },
    private val log: (String) -> Unit = {},
) {
    private enum class Phase { STARTING, RECORDING, TRANSCRIBING }

    private class Session(val id: String, val client: DictationClient) {
        var phase = Phase.STARTING
        var stopRequested = false
        var cancelTimeout: () -> Unit = {}
    }

    private val line = createLine(::onMessage)
    private var session: Session? = null

    /** The new session's id, or null while another one runs. */
    fun claim(client: DictationClient): String? {
        if (session != null) return null
        val claimed = Session(newId(), client)
        session = claimed
        timeout(claimed, START_TIMEOUT_MS, DictationError.STARTUP)
        return claimed.id
    }

    /**
     * Starts recording; [autoStop] ends it on silence. Where Android needs a
     * foreground service for the microphone, call this once it runs.
     */
    fun begin(id: String, autoStop: Boolean) {
        if (session?.id != id) return
        line.send("startSession", mapOf("sessionId" to id, "autoStop" to autoStop))
    }

    /**
     * Like [stop], but remembered while still starting: for callers that
     * say stop only once (`SpeechRecognizer.stopListening`).
     */
    fun stopWhenRecording(id: String) {
        val current = session?.takeIf { it.id == id } ?: return
        if (current.phase == Phase.STARTING) current.stopRequested = true else stop(id)
    }

    /** Stops recording and transcribes; ignored unless recording. */
    fun stop(id: String) {
        val current = session?.takeIf { it.id == id && it.phase == Phase.RECORDING } ?: return
        transcribing(current)
        line.send("stopSession", mapOf("sessionId" to id))
    }

    /** Drops the session; its client hears nothing more. */
    fun cancel(id: String) {
        val current = session?.takeIf { it.id == id } ?: return
        release(current)
        line.send("cancelSession", mapOf("sessionId" to id))
    }

    private fun transcribing(current: Session) {
        current.phase = Phase.TRANSCRIBING
        // If the engine died, don't leave the UI spinning.
        timeout(current, TRANSCRIPTION_TIMEOUT_MS, DictationError.TRANSCRIPTION)
        current.client.onTranscribing()
    }

    private fun timeout(current: Session, delayMs: Long, error: DictationError) {
        current.cancelTimeout()
        current.cancelTimeout = scheduler.schedule(delayMs) { fail(current, error) }
    }

    /** Gives up from this side. */
    private fun fail(current: Session, error: DictationError) {
        if (session !== current) return
        cancel(current.id)
        current.client.onError(error)
    }

    private fun release(current: Session) {
        current.cancelTimeout()
        session = null
    }

    private fun onMessage(method: String, args: Map<String, Any?>) {
        val current = session ?: return
        if (method == "startupFailed") {
            // The app's Dart side couldn't set itself up.
            fail(current, DictationError.STARTUP)
            return
        }
        if (args["sessionId"] != current.id) return // late message of an old session
        when (method) {
            "sessionState" -> when (args["state"]) {
                "recording" -> if (current.phase == Phase.STARTING) {
                    current.cancelTimeout()
                    current.phase = Phase.RECORDING
                    current.client.onRecording()
                    if (current.stopRequested) stop(current.id)
                }
                "speech" -> current.client.onSpeech()
                "transcribing" -> if (current.phase != Phase.TRANSCRIBING) transcribing(current)
            }
            "amplitude" -> current.client.onLevel((args["level"] as? Double)?.toFloat() ?: 0f)
            "result" -> {
                release(current)
                current.client.onResult((args["text"] as? String).orEmpty().trim())
            }
            "error" -> {
                log("error kind=${args["kind"]} detail=${(args["detail"] as? String)?.take(200)}")
                release(current)
                current.client.onError(errorOf(args["kind"] as? String))
            }
        }
    }

    private fun errorOf(kind: String?) = when (kind) {
        "noModel" -> DictationError.NO_MODEL
        "modelLoad" -> DictationError.MODEL_LOAD
        "recorderStart", "recorderStop" -> DictationError.MICROPHONE
        "busy" -> DictationError.BUSY
        else -> DictationError.TRANSCRIPTION
    }

    companion object {
        private const val LOG_TAG = "TalkpuppyDictation"
        const val START_TIMEOUT_MS = 20_000L
        const val TRANSCRIPTION_TIMEOUT_MS = 10 * 60 * 1000L

        private var instance: DictationSessions? = null

        /** The process-wide instance, on the shared engine. */
        fun get(context: Context): DictationSessions = instance ?: run {
            val handler = Handler(Looper.getMainLooper())
            DictationSessions(
                createLine = { EngineLine(context.applicationContext, it) },
                scheduler = { delayMs, action ->
                    val runnable = Runnable(action)
                    handler.postDelayed(runnable, delayMs)
                    ({ handler.removeCallbacks(runnable) })
                },
                log = { Log.i(LOG_TAG, it) },
            ).also { instance = it }
        }
    }
}
