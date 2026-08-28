package dev.thumbscroll.ui

import android.content.Intent
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import dev.thumbscroll.R

/**
 * Onboarding screen: the "install like a keyboard" flow. We can't enable an
 * AccessibilityService programmatically (Android requires explicit user
 * consent in Settings), so this screen explains the gesture and deep-links
 * to the system Accessibility settings screen to enable it.
 */
class MainActivity : AppCompatActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)

        findViewById<TextView>(R.id.description).text = getString(R.string.gesture_description)

        findViewById<Button>(R.id.enableButton).setOnClickListener {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }
    }
}
