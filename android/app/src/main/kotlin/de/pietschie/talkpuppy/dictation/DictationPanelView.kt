package de.pietschie.talkpuppy.dictation

import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.ViewGroup.LayoutParams.MATCH_PARENT
import android.view.ViewGroup.LayoutParams.WRAP_CONTENT
import android.view.WindowInsets
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageButton
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import de.pietschie.talkpuppy.MainActivity
import de.pietschie.talkpuppy.R
import de.pietschie.talkpuppy.overlay.OverlayButtonView
import de.pietschie.talkpuppy.overlay.OverlayState

/**
 * The dictation panel of the voice keyboard and the speech popup: the mic
 * button (the floating button's view), a status line, and ways out.
 */
@SuppressLint("ViewConstructor")
class DictationPanelView(
    context: Context,
    onTap: () -> Unit,
    onCancel: () -> Unit,
    /** The voice keyboard's way back to the typing keyboard; null hides it. */
    onKeyboard: (() -> Unit)?,
) : LinearLayout(context) {
    private val button = OverlayButtonView(
        context,
        object : OverlayButtonView.Listener {
            override fun onTap() = onTap()
            override fun onLongPress() = onCancel()
            override fun onDragStart() = Unit
            override fun onDrag(dx: Float, dy: Float) = Unit
            override fun onDragEnd() = Unit
        },
    )

    private val status = TextView(context).apply {
        setTextColor(Color.WHITE)
        textSize = 16f
        gravity = Gravity.CENTER
    }

    private val openApp = Button(context).apply {
        setText(R.string.panel_open_app)
        visibility = View.GONE
        setOnClickListener {
            context.startActivity(
                Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
        }
    }

    init {
        orientation = VERTICAL
        gravity = Gravity.CENTER_HORIZONTAL
        setBackgroundColor(context.getColor(R.color.launch_background))
        val pad = dp(12)
        setPadding(pad, pad, pad, pad)
        // Keep clear of the navigation bar where the window reaches under it.
        setOnApplyWindowInsetsListener { view, insets ->
            view.setPadding(pad, pad, pad, pad + bottomInset(insets))
            insets
        }

        val bar = FrameLayout(context)
        // Says who is listening: other keyboards' mic keys switch here
        // without a word.
        bar.addView(brand(), FrameLayout.LayoutParams(WRAP_CONTENT, dp(48), Gravity.CENTER_HORIZONTAL))
        if (onKeyboard != null) {
            val keyboard = ImageButton(context).apply {
                setImageResource(R.drawable.ic_panel_keyboard)
                setBackgroundColor(Color.TRANSPARENT)
                contentDescription = context.getString(R.string.panel_back_to_keyboard)
                setOnClickListener { onKeyboard() }
            }
            bar.addView(keyboard, FrameLayout.LayoutParams(dp(48), dp(48), Gravity.START))
        }
        val cancel = Button(context, null, android.R.attr.borderlessButtonStyle).apply {
            setText(android.R.string.cancel)
            setTextColor(Color.WHITE)
            // The popup's old-style theme would give it a grey box.
            setBackgroundColor(Color.TRANSPARENT)
            setOnClickListener { onCancel() }
        }
        bar.addView(cancel, FrameLayout.LayoutParams(WRAP_CONTENT, dp(48), Gravity.END))
        addView(bar, LayoutParams(MATCH_PARENT, WRAP_CONTENT))

        // Half again as big as the floating button.
        button.draggable = false
        button.scaleX = BUTTON_SCALE
        button.scaleY = BUTTON_SCALE
        addView(button, LayoutParams(WRAP_CONTENT, WRAP_CONTENT).apply { setMargins(0, dp(16), 0, dp(24)) })
        addView(status, LayoutParams(MATCH_PARENT, WRAP_CONTENT))
        addView(openApp, LayoutParams(WRAP_CONTENT, WRAP_CONTENT))
        show(OverlayState.IDLE, R.string.panel_tap_to_speak)
    }

    /** The app's icon and name, as the system knows them. */
    private fun brand() = LinearLayout(context).apply {
        gravity = Gravity.CENTER_VERTICAL
        val app = context.applicationInfo
        addView(
            ImageView(context).apply {
                setImageDrawable(app.loadIcon(context.packageManager))
                importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
            },
            LayoutParams(dp(28), dp(28)),
        )
        addView(
            TextView(context).apply {
                text = app.loadLabel(context.packageManager)
                setTextColor(Color.WHITE)
                textSize = 18f
                setTypeface(typeface, Typeface.BOLD)
                setPadding(dp(8), 0, 0, 0)
            },
        )
    }

    fun show(state: OverlayState, message: Int?, offerApp: Boolean = false) {
        button.state = state
        if (message == null) status.text = "" else status.setText(message)
        openApp.visibility = if (offerApp) View.VISIBLE else View.GONE
    }

    fun level(value: Float) {
        button.level = value
    }

    private fun dp(value: Int) = (value * resources.displayMetrics.density).toInt()

    @Suppress("DEPRECATION")
    private fun bottomInset(insets: WindowInsets): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            insets.getInsets(WindowInsets.Type.systemBars()).bottom
        } else {
            insets.systemWindowInsetBottom
        }

    companion object {
        private const val BUTTON_SCALE = 1.5f
    }
}
