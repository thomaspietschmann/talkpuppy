package de.pietschie.talkpuppy.ime

import android.inputmethodservice.InputMethodService
import android.os.Build
import android.view.View
import android.view.inputmethod.EditorInfo
import android.view.inputmethod.InputMethodManager
import android.widget.Toast
import de.pietschie.talkpuppy.R
import de.pietschie.talkpuppy.SensitiveClip
import de.pietschie.talkpuppy.dictation.DictationPanelView
import de.pietschie.talkpuppy.dictation.PanelDictation
import de.pietschie.talkpuppy.overlay.OverlayState
import de.pietschie.talkpuppy.overlay.TextInserter

/**
 * Talkpuppy as a voice keyboard: switching to it records right away, a tap
 * stops, the text is typed into the field and the previous keyboard comes
 * back. Keyboards like HeliBoard and FlorisBoard switch here from their mic
 * key.
 */
class VoiceInputMethodService : InputMethodService() {
    private val dictation by lazy { PanelDictation(this, autoStop = false, onText = ::deliver) }
    private val arrival = ImeRules.Arrival()
    private var visit = 0
    private var shown = false

    /** The field in front, and the one the running dictation is meant for. */
    private var field: ImeRules.Field? = null
    private var target: ImeRules.Field? = null

    override fun onCreateInputView(): View {
        val panel = DictationPanelView(
            this,
            onTap = {
                // A tap that only stops must not move the text elsewhere.
                if (!dictation.isActive) target = field
                dictation.tap()
            },
            onCancel = dictation::cancel,
            onKeyboard = {
                dictation.cancel()
                switchBack()
            },
        )
        dictation.panel = panel
        return panel
    }

    // Talking is no use without the panel, so show it even where a hardware
    // keyboard would hide a typing keyboard.
    override fun onEvaluateInputViewShown(): Boolean {
        super.onEvaluateInputViewShown()
        return true
    }

    // The panel is small; never cover the app with it.
    override fun onEvaluateFullscreenMode() = false

    override fun onStartInput(info: EditorInfo, restarting: Boolean) {
        super.onStartInput(info, restarting)
        visit++
        field = ImeRules.Field(
            info.packageName,
            info.fieldId,
            info.inputType,
            info.imeOptions,
            info.hintText?.toString(),
            visit,
        )
        // Clearly another field: don't keep recording for it. After a mere
        // restart it may or may not be, so deliver() copies instead.
        val meant = target ?: return
        if (isRecording() && (!restarting || field?.looksLike(meant) != true)) dictation.cancel()
    }

    override fun onFinishInput() {
        super.onFinishInput()
        visit++
        field = null
        if (isRecording()) dictation.cancel()
    }

    override fun onStartInputView(info: EditorInfo, restarting: Boolean) {
        super.onStartInputView(info, restarting)
        shown = true
        val current = field ?: return
        if (arrival.autoStarts(current)) {
            target = current
            dictation.start()
        }
    }

    override fun onWindowHidden() {
        super.onWindowHidden()
        shown = false
        // A running transcription carries on; see deliver().
        if (isRecording()) dictation.cancel()
    }

    override fun onDestroy() {
        if (isRecording()) dictation.cancel()
        shown = false
        dictation.panel = null
        super.onDestroy()
    }

    private fun isRecording() =
        dictation.state == OverlayState.PREPARING || dictation.state == OverlayState.RECORDING

    private fun deliver(text: String) {
        val connection = currentInputConnection
        // Gone, or possibly a different field by now: don't type it there.
        if (!shown || field != target || connection == null) {
            copy(text)
            return
        }
        val password = field?.let { ImeRules.isPassword(it.inputType) } ?: false
        val before = if (password) null else connection.getTextBeforeCursor(1, 0)?.lastOrNull()
        val after = if (password) null else connection.getTextAfterCursor(1, 0)?.firstOrNull()
        if (connection.commitText(TextInserter.withSpaces(before, after, text), 1)) {
            switchBack()
        } else {
            copy(text)
        }
    }

    private fun copy(text: String) {
        SensitiveClip.copy(applicationContext, text)
        Toast.makeText(applicationContext, R.string.overlay_copied, Toast.LENGTH_SHORT).show()
    }

    @Suppress("DEPRECATION")
    private fun switchBack() {
        val manager = getSystemService(InputMethodManager::class.java)
        val switched = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            switchToPreviousInputMethod()
        } else {
            manager.switchToLastInputMethod(window?.window?.attributes?.token)
        }
        // The next arrival records by itself again; if we never left, not.
        if (switched) arrival.left() else manager.showInputMethodPicker()
    }
}
