package de.pietschie.talkpuppy.dictation

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.util.Log
import de.pietschie.talkpuppy.R
import de.pietschie.talkpuppy.overlay.OverlayState

/**
 * Runs the dictations of one [DictationPanelView]. After silence or an
 * error the panel stays, and another tap tries again.
 */
class PanelDictation(
    private val context: Context,
    private val autoStop: Boolean,
    /** A non-empty transcript; the panel is idle again. */
    private val onText: (String) -> Unit,
) : DictationClient {
    private val sessions = DictationSessions.get(context)
    private var sessionId: String? = null

    /** The panel to draw on; it can be replaced while a dictation runs. */
    var panel: DictationPanelView? = null
        set(value) {
            field = value
            value?.show(state, message, offerApp)
        }

    var state = OverlayState.IDLE
        private set
    private var message: Int? = R.string.panel_tap_to_speak
    private var offerApp = false

    /** From start until the result or error; taps then only stop. */
    val isActive get() = sessionId != null

    fun start() {
        if (sessionId != null) return
        if (context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            onError(DictationError.MICROPHONE)
            return
        }
        val id = sessions.claim(this)
        if (id == null) {
            onError(DictationError.BUSY)
            return
        }
        sessionId = id
        show(OverlayState.PREPARING, null)
        // No foreground service: the panel is on screen while recording.
        sessions.begin(id, autoStop)
    }

    fun tap() {
        val id = sessionId
        if (id == null) start() else sessions.stop(id)
    }

    fun cancel() {
        val id = sessionId ?: return
        sessionId = null
        sessions.cancel(id)
        show(OverlayState.IDLE, R.string.panel_tap_to_speak)
    }

    override fun onRecording() = show(OverlayState.RECORDING, R.string.panel_listening)

    override fun onTranscribing() = show(OverlayState.TRANSCRIBING, R.string.panel_transcribing)

    override fun onLevel(level: Float) {
        panel?.level(level)
    }

    override fun onResult(text: String) {
        sessionId = null
        if (text.isEmpty()) {
            show(OverlayState.NO_SPEECH, R.string.overlay_no_speech)
        } else {
            show(OverlayState.IDLE, R.string.panel_tap_to_speak)
            onText(text)
        }
    }

    override fun onError(error: DictationError) {
        sessionId = null
        // Both are fixed in the app.
        val inApp = error == DictationError.MICROPHONE || error == DictationError.NO_MODEL
        show(OverlayState.ERROR, error.message, inApp)
    }

    private fun show(state: OverlayState, message: Int?, offerApp: Boolean = false) {
        // Only the state, never any text: for adb diagnostics and the
        // end-to-end tests (tool/e2e_android.sh).
        if (this.state != state) Log.i("TalkpuppyPanel", "state=$state")
        this.state = state
        this.message = message
        this.offerApp = offerApp
        panel?.show(state, message, offerApp)
    }
}
