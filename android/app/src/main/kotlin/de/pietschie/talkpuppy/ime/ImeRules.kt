package de.pietschie.talkpuppy.ime

import android.text.InputType

/** The voice keyboard's decisions, apart from Android's machinery. */
object ImeRules {
    /**
     * What a text field is, as far as the keyboard can tell fields apart.
     * [visit] counts the input starts, restarts included: moving between two
     * web fields that look alike shows up as nothing but a restart.
     */
    data class Field(
        val packageName: String?,
        val fieldId: Int,
        val inputType: Int,
        val imeOptions: Int = 0,
        val hint: String? = null,
        val visit: Int = 0,
    ) {
        /** Can't be told apart, though the input may have restarted since. */
        fun looksLike(other: Field) = copy(visit = other.visit) == other
    }

    fun isPassword(inputType: Int): Boolean {
        val variation = inputType and InputType.TYPE_MASK_VARIATION
        return when (inputType and InputType.TYPE_MASK_CLASS) {
            InputType.TYPE_CLASS_TEXT ->
                variation == InputType.TYPE_TEXT_VARIATION_PASSWORD ||
                    variation == InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD ||
                    variation == InputType.TYPE_TEXT_VARIATION_WEB_PASSWORD
            InputType.TYPE_CLASS_NUMBER -> variation == InputType.TYPE_NUMBER_VARIATION_PASSWORD
            else -> false
        }
    }

    /**
     * Recording starts by itself once per switch to the keyboard: on the
     * field it arrives at, unless that is a password field, and never on a
     * field focused afterwards.
     */
    class Arrival {
        private var arrived = false

        /** The panel is shown for [field]; whether to start recording. */
        fun autoStarts(field: Field): Boolean {
            val first = !arrived
            arrived = true
            return first && !isPassword(field.inputType)
        }

        /** Switched back to the typing keyboard. */
        fun left() {
            arrived = false
        }
    }
}
