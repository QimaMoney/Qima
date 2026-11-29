package com.devlabtechnologies.qima

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import android.widget.Toast
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * `local_auth`'s Android implementation requires a `FragmentActivity` host
 * (it shows the biometric prompt via `androidx.biometric`), so `MainActivity`
 * is a [FlutterFragmentActivity] rather than the default `FlutterActivity`
 * (spec Phase 4 "App lock").
 *
 * Also hosts a small platform channel that toggles `FLAG_SECURE` — set
 * whenever app lock or hide-balances is on, so the OS recents thumbnail and
 * screenshots never capture a portfolio amount. Dart calls this from
 * `LockGate` whenever either setting (or the locked/hidden state) changes.
 *
 * And the `system_settings` channel `SystemSettings` (Dart) uses to open
 * Qima's notification settings from the "Notifications are off" banner,
 * and on-device dictation ([DictationChannel]), and bank text messages
 * ([BankSmsChannel]), and what other apps share to Qima ([ShareIntake]).
 */
class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.devlabtechnologies.qima/privacy"
    private val systemSettingsChannelName = "com.devlabtechnologies.qima/system_settings"
    private var dictation: DictationChannel? = null
    private var model: OnDeviceModelChannel? = null
    private var bankSms: BankSmsChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // A share starts Qima once. When the system recreates it (the process
        // was killed, or a setting outside configChanges changed) or the
        // person returns to it from Recents, the intent it comes back with
        // is the old share, which is already in the inbox.
        val again = savedInstanceState != null || intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (!again) receiveShare(intent)
        if (again && ShareIntake.isShare(intent)) setIntent(Intent(this, MainActivity::class.java))
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "setSecure" -> {
                    val secure = call.argument<Boolean>("secure") ?: false
                    if (secure) {
                        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        dictation = DictationChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        model = OnDeviceModelChannel(flutterEngine.dartExecutor.binaryMessenger)
        bankSms = BankSmsChannel(this, flutterEngine.dartExecutor.binaryMessenger)
        if (intent?.action == BankSms.OPEN_REVIEW) bankSms?.openReview()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, systemSettingsChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "openNotificationSettings" -> {
                    startActivity(notificationSettingsIntent())
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        model?.dispose()
        model = null
        super.onDestroy()
    }

    override fun onResume() {
        super.onResume()
        BankSms.onScreen = { bankSms?.newMessages() }
    }

    override fun onPause() {
        BankSms.onScreen = null
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        if (intent.action == BankSms.OPEN_REVIEW) bankSms?.openReview()
        receiveShare(intent)
    }

    /**
     * Copies a share into the inbox off the main thread, then opens the
     * review (or tells the person why nothing was added). The intent is
     * replaced first so that nothing can take the same share twice.
     */
    private fun receiveShare(shared: Intent) {
        if (!ShareIntake.isShare(shared)) return
        setIntent(Intent(this, MainActivity::class.java))
        val app = applicationContext
        Thread {
            val outcome = try {
                ShareIntake.receive(app, shared)
            } catch (_: RuntimeException) {
                ShareIntake.Outcome(0, ShareIntake.Problem.UNREADABLE)
            }
            runOnUiThread {
                outcome.problem?.let { Toast.makeText(this, problemText(it, outcome.saved), Toast.LENGTH_LONG).show() }
                if (outcome.saved > 0 && !isDestroyed) {
                    // Reads the inbox if the review is already open; opens it if not
                    // (a cold start asks for it once Dart is listening).
                    bankSms?.newMessages()
                    bankSms?.openReview()
                }
            }
        }.start()
    }

    private fun problemText(problem: ShareIntake.Problem, saved: Int): String = getString(
        when (problem) {
            ShareIntake.Problem.UNSUPPORTED -> if (saved > 0) R.string.share_some_unsupported else R.string.share_unsupported
            ShareIntake.Problem.UNREADABLE -> if (saved > 0) R.string.share_some_unreadable else R.string.share_unreadable
            ShareIntake.Problem.TOO_LARGE -> R.string.share_too_large
        },
    )

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == DictationChannel.PERMISSION_REQUEST) {
            dictation?.onPermissionResult(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        }
        if (requestCode == BankSmsChannel.PERMISSION_REQUEST) bankSms?.onPermissionResult()
    }

    /** Qima's notification settings (Android 8+), else its app info page. */
    private fun notificationSettingsIntent(): Intent =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
        }
}
