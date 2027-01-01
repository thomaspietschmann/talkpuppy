package de.pietschie.talkpuppy.recognition

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.speech.RecognizerIntent
import android.view.Gravity
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.widget.FrameLayout
import de.pietschie.talkpuppy.dictation.DictationPanelView
import de.pietschie.talkpuppy.dictation.PanelDictation

/**
 * The "recognize speech" popup keyboards and apps open for a single
 * utterance (`RecognizerIntent.ACTION_RECOGNIZE_SPEECH`). Stops on silence
 * and returns the text to the caller.
 */
class RecognizeSpeechActivity : Activity() {
    private lateinit var dictation: PanelDictation

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        dictation = PanelDictation(this, autoStop = true, onText = ::deliver)
        val panel = DictationPanelView(
            this,
            onTap = dictation::tap,
            onCancel = ::finish,
            onKeyboard = null,
        )
        dictation.panel = panel
        // A sheet at the bottom; tapping above it dismisses.
        val root = FrameLayout(this)
        root.setOnClickListener { finish() }
        panel.isClickable = true
        root.addView(panel, FrameLayout.LayoutParams(MATCH_PARENT, WRAP_CONTENT, Gravity.BOTTOM))
        setContentView(root)

        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            dictation.start()
        } else {
            requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), 0)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        // Starting without the permission shows why it can't.
        dictation.start()
    }

    // Left for somewhere else: don't keep recording.
    override fun onStop() {
        super.onStop()
        dictation.cancel()
        if (!isChangingConfigurations) finish()
    }

    override fun onDestroy() {
        dictation.cancel()
        dictation.panel = null
        super.onDestroy()
    }

    private fun deliver(text: String) {
        val results = Intent()
            .putStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS, arrayListOf(text))
            // -1: no confidence score available.
            .putExtra(RecognizerIntent.EXTRA_CONFIDENCE_SCORES, floatArrayOf(-1f))
        val pending = pendingResult()
        if (pending == null) {
            setResult(RESULT_OK, results)
        } else {
            intent.getBundleExtra(RecognizerIntent.EXTRA_RESULTS_PENDINGINTENT_BUNDLE)?.let(results::putExtras)
            try {
                pending.send(this, RESULT_OK, results)
            } catch (_: PendingIntent.CanceledException) {
                // The caller gave up.
            }
        }
        finish()
    }

    @Suppress("DEPRECATION")
    private fun pendingResult(): PendingIntent? {
        val key = RecognizerIntent.EXTRA_RESULTS_PENDINGINTENT
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(key, PendingIntent::class.java)
        } else {
            intent.getParcelableExtra(key)
        }
    }
}
