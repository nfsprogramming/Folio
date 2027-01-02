package com.folio.reader.folio

import android.content.Context
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener

/** Reads pages aloud with the phone's own voice. */
class ReadAloud(context: Context, private val onDone: () -> Unit) {
    private var ready: Boolean? = null
    private var waiting: (() -> Unit)? = null
    private var turn = 0
    private val tts: TextToSpeech = TextToSpeech(context.applicationContext) { status ->
        ready = status == TextToSpeech.SUCCESS
        waiting?.invoke()
        waiting = null
    }

    init {
        tts.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
            override fun onStart(utteranceId: String?) {}

            override fun onDone(utteranceId: String?) {
                // Only the last piece of the latest request counts.
                if (utteranceId == "last$turn") onDone()
            }

            @Deprecated("Deprecated in Java")
            override fun onError(utteranceId: String?) {}
        })
    }

    /** [started] hears false when there is no usable voice. */
    fun speak(text: String, rate: Float, started: (Boolean) -> Unit) {
        val run = run@{
            if (ready != true) {
                started(false)
                return@run
            }
            turn++
            tts.setSpeechRate(rate)
            // The engine refuses very long text, so it goes in pieces.
            val pieces = text.chunked(TextToSpeech.getMaxSpeechInputLength() - 1)
            var ok = pieces.isNotEmpty()
            pieces.forEachIndexed { i, piece ->
                val mode = if (i == 0) TextToSpeech.QUEUE_FLUSH else TextToSpeech.QUEUE_ADD
                val id = if (i == pieces.lastIndex) "last$turn" else "part$turn.$i"
                ok = tts.speak(piece, mode, null, id) == TextToSpeech.SUCCESS && ok
            }
            started(ok)
        }
        // The engine takes a moment to wake the first time.
        if (ready == null) waiting = run else run()
    }

    fun stop() {
        turn++
        waiting = null
        tts.stop()
    }

    fun shutdown() {
        stop()
        tts.shutdown()
    }
}
