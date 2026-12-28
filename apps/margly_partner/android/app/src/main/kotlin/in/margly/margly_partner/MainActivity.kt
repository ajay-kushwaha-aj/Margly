package `in`.margly.margly_partner

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.ContactsContract
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val sirenChannel = "in.margly.partner/siren"
    private val contactsChannel = "in.margly.app/contacts"
    private val shareChannel = "in.margly.app/share"
    private val integrityChannel = "in.margly.app/device_integrity"
    private val reqContactsPermission = 4201
    private val reqPickContact = 4202
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingPickResult: MethodChannel.Result? = null
    private var mediaPlayer: MediaPlayer? = null
    private var vibrator: Vibrator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, sirenChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startSiren" -> {
                        startSiren()
                        result.success(true)
                    }
                    "stopSiren" -> {
                        stopSiren()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, contactsChannel)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasPermission" -> {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.READ_CONTACTS,
                        ) == PackageManager.PERMISSION_GRANTED
                        result.success(granted)
                    }
                    "requestPermission" -> {
                        val granted = ContextCompat.checkSelfPermission(
                            this,
                            Manifest.permission.READ_CONTACTS,
                        ) == PackageManager.PERMISSION_GRANTED
                        if (granted) {
                            result.success(true)
                        } else {
                            pendingPermissionResult?.error("CANCELLED", "Superseded", null)
                            pendingPermissionResult = result
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.READ_CONTACTS),
                                reqContactsPermission,
                            )
                        }
                    }
                    "pickContact" -> {
                        pendingPickResult?.error("CANCELLED", "Superseded", null)
                        pendingPickResult = result
                        val intent = Intent(
                            Intent.ACTION_PICK,
                            ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                        )
                        try {
                            @Suppress("DEPRECATION")
                            startActivityForResult(intent, reqPickContact)
                        } catch (e: Exception) {
                            pendingPickResult = null
                            result.error("UNAVAILABLE", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "shareBanner") {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName") ?: "margly_partner_invite.png"
                    val text = call.argument<String>("text") ?: ""
                    val preferWhatsApp = call.argument<Boolean>("preferWhatsApp") ?: true
                    val chooserTitle = call.argument<String>("chooserTitle") ?: "Share Margly Partner"
                    if (bytes == null || bytes.isEmpty()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val shareDir = File(cacheDir, "share")
                        shareDir.mkdirs()
                        val file = File(shareDir, fileName)
                        file.writeBytes(bytes)
                        val uri = FileProvider.getUriForFile(
                            this,
                            "${packageName}.fileprovider",
                            file,
                        )
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "image/png"
                            putExtra(Intent.EXTRA_STREAM, uri)
                            putExtra(Intent.EXTRA_TEXT, text)
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        if (preferWhatsApp) {
                            val waPkg = listOf("com.whatsapp", "com.whatsapp.w4b").firstOrNull {
                                try {
                                    packageManager.getPackageInfo(it, 0)
                                    true
                                } catch (_: Exception) {
                                    false
                                }
                            }
                            if (waPkg != null) {
                                intent.setPackage(waPkg)
                                startActivity(intent)
                                result.success(true)
                                return@setMethodCallHandler
                            }
                        }
                        startActivity(Intent.createChooser(intent, chooserTitle))
                        result.success(true)
                    } catch (_: Exception) {
                        result.success(false)
                    }
                } else {
                    result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, integrityChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "checkIntegrity") {
                    val isRooted = isDeviceRooted()
                    val isDevMode = try {
                        Settings.Global.getInt(
                            contentResolver,
                            Settings.Global.DEVELOPMENT_SETTINGS_ENABLED,
                            0,
                        ) != 0
                    } catch (_: Exception) {
                        false
                    }
                    val isMock = try {
                        @Suppress("DEPRECATION")
                        Settings.Secure.getString(
                            contentResolver,
                            Settings.Secure.ALLOW_MOCK_LOCATION,
                        ) != "0" && Build.VERSION.SDK_INT < Build.VERSION_CODES.M
                    } catch (_: Exception) {
                        false
                    }
                    result.success(
                        mapOf(
                            "isRooted" to isRooted,
                            "isMockLocation" to isMock,
                            "isDeveloperMode" to isDevMode,
                        ),
                    )
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun isDeviceRooted(): Boolean {
        val tags = Build.TAGS
        if (tags != null && tags.contains("test-keys")) return true
        val paths = arrayOf(
            "/system/app/Superuser.apk",
            "/sbin/su",
            "/system/bin/su",
            "/system/xbin/su",
            "/data/local/xbin/su",
            "/data/local/bin/su",
            "/system/sd/xbin/su",
            "/system/bin/failsafe/su",
            "/data/local/su",
        )
        return paths.any { File(it).exists() }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == reqContactsPermission) {
            val granted = grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == reqPickContact) {
            val callback = pendingPickResult ?: return
            pendingPickResult = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                callback.success(null)
                return
            }
            val uri = data.data!!
            val projection = arrayOf(
                ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                ContactsContract.CommonDataKinds.Phone.NUMBER,
            )
            contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val nameIdx = cursor.getColumnIndex(
                        ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
                    )
                    val phoneIdx = cursor.getColumnIndex(
                        ContactsContract.CommonDataKinds.Phone.NUMBER,
                    )
                    val name = if (nameIdx >= 0) cursor.getString(nameIdx) ?: "" else ""
                    val phone = if (phoneIdx >= 0) cursor.getString(phoneIdx) ?: "" else ""
                    callback.success(mapOf("name" to name, "phone" to phone))
                    return
                }
            }
            callback.success(null)
        }
    }

    private fun startSiren() {
        stopSiren()
        try {
            val afd = resources.openRawResourceFd(R.raw.margly_sos_siren)
            val player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                setDataSource(afd.fileDescriptor, afd.startOffset, afd.length)
                isLooping = true
                setVolume(1.0f, 1.0f)
                prepare()
                start()
            }
            afd.close()
            mediaPlayer = player
        } catch (_: Exception) {
            // Keep UI alive if audio focus/device speaker is unavailable
        }

        try {
            val vib = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vm = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                vm.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            vibrator = vib
            val pattern = longArrayOf(0, 350, 180, 350, 450)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vib.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                vib.vibrate(pattern, 0)
            }
        } catch (_: Exception) {
            // Ignore vibration failures on devices without motor
        }
    }

    private fun stopSiren() {
        try {
            mediaPlayer?.let {
                if (it.isPlaying) it.stop()
                it.release()
            }
        } catch (_: Exception) {
        } finally {
            mediaPlayer = null
        }

        try {
            vibrator?.cancel()
        } catch (_: Exception) {
        } finally {
            vibrator = null
        }
    }

    override fun onDestroy() {
        stopSiren()
        super.onDestroy()
    }
}
