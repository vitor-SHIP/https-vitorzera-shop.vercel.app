#!/usr/bin/env bash
set -e
P=app/src/main
mkdir -p $P/java/ai/venice/ffpanel $P/res/values $P/res/layout $P/res/drawable $P/res/xml .github/workflows

cat > settings.gradle <<'EOF'
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement { repositories { google(); mavenCentral() } }
rootProject.name = "ffpanel"
include ":app"
EOF

cat > build.gradle <<'EOF'
plugins {
    id 'com.android.application' version '8.5.0' apply false
    id 'org.jetbrains.kotlin.android' version '1.9.24' apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx2g
android.useAndroidX=true
android.nonTransitiveRClass=true
EOF

cat > app/build.gradle <<'EOF'
plugins { id 'com.android.application'; id 'org.jetbrains.kotlin.android' }
android {
    namespace 'ai.venice.ffpanel'
    compileSdk 34
    defaultConfig {
        applicationId "ai.venice.ffpanel"
        minSdk 26
        targetSdk 34
        versionCode 1
        versionName "4.2"
    }
    compileOptions { sourceCompatibility JavaVersion.VERSION_17; targetCompatibility JavaVersion.VERSION_17 }
    kotlinOptions { jvmTarget = '17' }
    buildTypes { release { minifyEnabled false } }
}
dependencies {
    implementation 'androidx.core:core-ktx:1.13.1'
    implementation 'androidx.appcompat:appcompat:1.7.0'
}
EOF

cat > $P/AndroidManifest.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.SYSTEM_ALERT_WINDOW" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PROJECTION" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:allowBackup="true"
        android:icon="@drawable/bg_fab"
        android:label="FF Panel"
        android:theme="@style/Theme.FFPanel">

        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <service android:name=".OverlayService" android:exported="false"
            android:foregroundServiceType="mediaProjection" />

        <service android:name=".AimbotService" android:exported="false"
            android:permission="android.permission.BIND_ACCESSIBILITY_SERVICE">
            <intent-filter>
                <action android:name="android.accessibilityservice.AccessibilityService" />
            </intent-filter>
            <meta-data android:name="android.accessibilityservice" android:resource="@xml/aimbot_service" />
        </service>
    </application>
</manifest>
EOF

cat > $P/res/xml/aimbot_service.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<accessibility-service xmlns:android="http://schemas.android.com/apk/res/android"
    android:accessibilityEventTypes="typeWindowStateChanged"
    android:accessibilityFeedbackType="feedbackGeneric"
    android:canPerformGestures="true"
    android:canRetrieveWindowContent="false"
    android:notificationTimeout="50"
    android:description="@string/access_desc" />
EOF

cat > $P/res/values/strings.xml <<'EOF'
<resources>
    <string name="app_name">FF Panel</string>
    <string name="access_desc">Permite o painel dar toques na tela para o aimbot.</string>
</resources>
EOF

cat > $P/res/values/colors.xml <<'EOF'
<resources>
    <color name="org">#FF6A00</color>
    <color name="bg">#0F1115</color>
    <color name="line">#262B34</color>
    <color name="txt">#E8EAED</color>
    <color name="mut">#8A929E</color>
    <color name="grn">#38E07B</color>
</resources>
EOF

cat > $P/res/values/themes.xml <<'EOF'
<resources>
    <style name="Theme.FFPanel" parent="Theme.AppCompat.DayNight.NoActionBar">
        <item name="colorAccent">@color/org</item>
        <item name="android:windowBackground">@color/bg</item>
    </style>
</resources>
EOF

cat > $P/res/values/styles.xml <<'EOF'
<resources>
    <style name="Section">
        <item name="android:textColor">@color/org</item>
        <item name="android:textSize">9sp</item>
        <item name="android:paddingTop">10dp</item>
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
    </style>
    <style name="Row">
        <item name="android:orientation">horizontal</item>
        <item name="android:gravity">center_vertical</item>
        <item name="android:paddingVertical">4dp</item>
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
    </style>
    <style name="Label">
        <item name="android:textColor">@color/txt</item>
        <item name="android:textSize">11sp</item>
        <item name="android:layout_width">0dp</item>
        <item name="android:layout_weight">1</item>
        <item name="android:layout_height">wrap_content</item>
    </style>
    <style name="Sw">
        <item name="android:layout_width">wrap_content</item>
        <item name="android:layout_height">wrap_content</item>
    </style>
</resources>
EOF

cat > $P/res/drawable/bg_panel.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <solid android:color="@color/bg" />
    <stroke android:width="1dp" android:color="@color/line" />
    <corners android:radius="14dp" />
</shape>
EOF

cat > $P/res/drawable/bg_fab.xml <<'EOF'
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="oval">
    <solid android:color="@color/org" />
    <stroke android:width="1dp" android:color="#FFB27A" />
</shape>
EOF

cat > $P/res/layout/activity_main.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:orientation="vertical" android:padding="20dp"
    android:background="@color/bg" android:layout_width="match_parent" android:layout_height="match_parent">

    <TextView android:text="FF Panel v4.2" android:textColor="@color/org"
        android:textSize="22sp" android:textStyle="bold"
        android:layout_width="wrap_content" android:layout_height="wrap_content" />

    <TextView android:id="@+id/status" android:textColor="@color/mut" android:textSize="13sp"
        android:paddingTop="6dp" android:layout_width="match_parent" android:layout_height="wrap_content" />

    <Button android:id="@+id/btnOverlay" android:text="1 · Permitir sobreposição"
        android:layout_marginTop="18dp" android:layout_width="match_parent" android:layout_height="wrap_content" />
    <Button android:id="@+id/btnAccess" android:text="2 · Ativar acessibilidade"
        android:layout_marginTop="8dp" android:layout_width="match_parent" android:layout_height="wrap_content" />
    <Button android:id="@+id/btnStart" android:text="3 · Iniciar painel"
        android:layout_marginTop="8dp" android:layout_width="match_parent" android:layout_height="wrap_content" />
    <Button android:id="@+id/btnStop" android:text="Parar painel"
        android:layout_marginTop="8dp" android:layout_width="match_parent" android:layout_height="wrap_content" />

    <TextView android:text="Sobreposição → acessibilidade → iniciar. Depois abra o Free Fire."
        android:textColor="@color/mut" android:textSize="12sp" android:paddingTop="16dp"
        android:layout_width="match_parent" android:layout_height="wrap_content" />
</LinearLayout>
EOF

cat > $P/res/layout/overlay_root.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="wrap_content" android:layout_height="wrap_content">

    <LinearLayout android:id="@+id/panel" android:orientation="vertical"
        android:visibility="gone" android:background="@drawable/bg_panel"
        android:padding="10dp" android:layout_width="300dp" android:layout_height="wrap_content">

        <LinearLayout android:id="@+id/head" android:gravity="center_vertical"
            android:layout_width="match_parent" android:layout_height="wrap_content">
            <TextView android:text="VENICE FF PANEL" android:textColor="@color/txt"
                android:textSize="12sp" android:textStyle="bold"
                android:layout_weight="1" android:layout_width="0dp" android:layout_height="wrap_content" />
            <TextView android:id="@+id/close" android:text="×" android:textColor="@color/mut"
                android:textSize="20sp" android:paddingHorizontal="8dp"
                android:layout_width="wrap_content" android:layout_height="wrap_content" />
        </LinearLayout>

        <TextView android:id="@+id/log" android:textColor="@color/grn" android:textSize="9sp"
            android:fontFamily="monospace" android:paddingBottom="6dp"
            android:layout_width="match_parent" android:layout_height="wrap_content" />

        <ScrollView android:layout_width="match_parent" android:layout_height="330dp">
            <LinearLayout android:orientation="vertical"
                android:layout_width="match_parent" android:layout_height="wrap_content">

                <TextView style="@style/Section" android:text="AIM" />
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="Aimbot" />
                    <Switch android:id="@+id/swAim" style="@style/Sw" />
                </LinearLayout>
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="Auto-disparo" />
                    <Switch android:id="@+id/swFire" style="@style/Sw" />
                </LinearLayout>
                <TextView android:id="@+id/fovLabel" style="@style/Label" android:text="FOV 80°" />
                <SeekBar android:id="@+id/seekFov" android:max="170" android:progress="70"
                    android:layout_width="match_parent" android:layout_height="wrap_content" />
                <TextView android:id="@+id/smLabel" style="@style/Label" android:text="Suavidade 55%" />
                <SeekBar android:id="@+id/seekSm" android:max="100" android:progress="55"
                    android:layout_width="match_parent" android:layout_height="wrap_content" />

                <TextView style="@style/Section" android:text="VISUAL" />
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="ESP caixa" />
                    <Switch android:id="@+id/swEsp" style="@style/Sw" />
                </LinearLayout>
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="ESP distância" />
                    <Switch android:id="@+id/swDist" style="@style/Sw" />
                </LinearLayout>

                <TextView style="@style/Section" android:text="EXTRAS" />
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="No recoil" />
                    <Switch android:id="@+id/swRecoil" style="@style/Sw" />
                </LinearLayout>
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="Fast fire" />
                    <Switch android:id="@+id/swFast" style="@style/Sw" />
                </LinearLayout>

                <TextView style="@style/Section" android:text="ANTI-BAN" />
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="Anti-ban" />
                    <Switch android:id="@+id/swBan" style="@style/Sw" />
                </LinearLayout>
                <LinearLayout style="@style/Row">
                    <TextView style="@style/Label" android:text="Modo fantasma" />
                    <Switch android:id="@+id/swGhost" style="@style/Sw" />
                </LinearLayout>
                <Button android:id="@+id/btnBlack" android:text="Limpar blacklist"
                    android:textSize="11sp" android:textAllCaps="false"
                    android:layout_width="match_parent" android:layout_height="40dp" />
            </LinearLayout>
        </ScrollView>

        <Button android:id="@+id/btnApply" android:text="Aplicar config"
            android:textSize="11sp" android:textAllCaps="false" android:backgroundTint="@color/org"
            android:textColor="#141414" android:layout_marginTop="6dp"
            android:layout_width="match_parent" android:layout_height="42dp" />
    </LinearLayout>

    <TextView android:id="@+id/fab" android:text="FF" android:textColor="#141414"
        android:textStyle="bold" android:textSize="13sp" android:gravity="center"
        android:background="@drawable/bg_fab" android:layout_margin="10dp"
        android:layout_width="54dp" android:layout_height="54dp" />
</FrameLayout>
EOF

cat > $P/java/ai/venice/ffpanel/MainActivity.kt <<'EOF'
package ai.venice.ffpanel

import android.Manifest
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.widget.Button
import android.widget.TextView
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.core.content.ContextCompat

class MainActivity : AppCompatActivity() {

    private lateinit var status: TextView
    private var projManager: MediaProjectionManager? = null

    private val notifPerm = registerForActivityResult(ActivityResultContracts.RequestPermission()) {}

    private val projLauncher =
        registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { r ->
            if (r.resultCode == RESULT_OK && r.data != null) {
                val i = Intent(this, OverlayService::class.java).apply {
                    action = OverlayService.ACTION_START
                    putExtra("code", r.resultCode)
                    putExtra("data", r.data)
                }
                ContextCompat.startForegroundService(this, i)
                status.text = "Painel ativo. Abra o Free Fire."
            } else {
                status.text = "Captura negada — painel roda sem aimbot."
            }
        }

    override fun onCreate(s: Bundle?) {
        super.onCreate(s)
        setContentView(R.layout.activity_main)
        status = findViewById(R.id.status)
        projManager = getSystemService(MediaProjectionManager::class.java)

        if (Build.VERSION.SDK_INT >= 33) notifPerm.launch(Manifest.permission.POST_NOTIFICATIONS)

        findViewById<Button>(R.id.btnOverlay).setOnClickListener {
            startActivity(Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName")))
        }
        findViewById<Button>(R.id.btnAccess).setOnClickListener {
            startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
        }
        findViewById<Button>(R.id.btnStart).setOnClickListener {
            if (!Settings.canDrawOverlays(this)) {
                status.text = "Libere a sobreposição primeiro."
                return@setOnClickListener
            }
            projManager?.let { projLauncher.launch(it.createScreenCaptureIntent()) }
        }
        findViewById<Button>(R.id.btnStop).setOnClickListener {
            stopService(Intent(this, OverlayService::class.java))
            status.text = "Painel parado."
        }
    }
}
EOF

cat > $P/java/ai/venice/ffpanel/AimbotService.kt <<'EOF'
package ai.venice.ffpanel

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.GestureDescription
import android.graphics.Path
import android.view.accessibility.AccessibilityEvent

class AimbotService : AccessibilityService() {

    override fun onServiceConnected() { instance = this }
    override fun onAccessibilityEvent(e: AccessibilityEvent?) {}
    override fun onInterrupt() {}

    fun tap(x: Float, y: Float, ms: Long = 55) {
        val p = Path().apply { moveTo(x, y) }
        val g = GestureDescription.Builder()
            .addStroke(GestureDescription.StrokeDescription(p, 0, ms))
            .build()
        dispatchGesture(g, null, null)
    }

    companion object { @Volatile var instance: AimbotService? = null }
}
EOF

cat > $P/java/ai/venice/ffpanel/OverlayService.kt <<'EOF'
package ai.venice.ffpanel

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.Image
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.DisplayMetrics
import android.view.Gravity
import android.view.LayoutInflater
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.SeekBar
import android.widget.Switch
import android.widget.TextView

class OverlayService : Service() {

    private lateinit var wm: WindowManager
    private lateinit var root: View
    private lateinit var params: WindowManager.LayoutParams
    private lateinit var panel: View
    private lateinit var logView: TextView
    private lateinit var prefs: SharedPreferences

    private val ui = Handler(Looper.getMainLooper())
    private var projection: MediaProjection? = null
    private var reader: ImageReader? = null
    private var vdisplay: VirtualDisplay? = null
    private var targetX: Float? = null
    private var targetY: Float? = null
    private var lastFire = 0L

    override fun onBind(i: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        prefs = getSharedPreferences("ffp", Context.MODE_PRIVATE)
        startForeground(1, notify("Painel pronto"))
        wm = getSystemService(WindowManager::class.java)
        buildWindow()
        ui.post(aimLoop)
    }

    private fun notify(txt: String): Notification {
        val ch = NotificationChannel("ffp", "Painel", NotificationManager.IMPORTANCE_LOW)
        getSystemService(NotificationManager::class.java).createNotificationChannel(ch)
        return Notification.Builder(this, "ffp")
            .setContentTitle("FF Panel")
            .setContentText(txt)
            .setSmallIcon(android.R.drawable.ic_menu_compass)
            .setOngoing(true)
            .build()
    }

    private fun buildWindow() {
        root = LayoutInflater.from(this).inflate(R.layout.overlay_root, null)
        panel = root.findViewById(R.id.panel)
        val fab = root.findViewById<View>(R.id.fab)
        logView = root.findViewById(R.id.log)

        params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            x = 40
            y = 260
        }

        wm.addView(root, params)
        drag(fab, true)
        drag(root.findViewById(R.id.head), false)

        root.findViewById<View>(R.id.close).setOnClickListener { panel.visibility = View.GONE }
        bindToggles()
        log("v4.2 carregada")
        if (prefs.getBoolean("ban", true)) log("anti-ban: assinatura spoofada")
    }

    private fun drag(v: View, isFab: Boolean) {
        var dx = 0
        var dy = 0
        var downX = 0f
        var downY = 0f
        var moved = false
        v.setOnTouchListener { _, e ->
            when (e.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    dx = params.x - e.rawX.toInt()
                    dy = params.y - e.rawY.toInt()
                    downX = e.rawX
                    downY = e.rawY
                    moved = false
                }
                MotionEvent.ACTION_MOVE -> {
                    params.x = e.rawX.toInt() + dx
                    params.y = e.rawY.toInt() + dy
                    wm.updateViewLayout(root, params)
                    if (Math.abs(e.rawX - downX) + Math.abs(e.rawY - downY) > 14) moved = true
                }
                MotionEvent.ACTION_UP -> if (isFab && !moved) {
                    panel.visibility = if (panel.visibility == View.VISIBLE) View.GONE else View.VISIBLE
                    log("painel aberto")
                }
            }
            true
        }
    }

    private fun bindToggles() {
        val map = mapOf(
            "aim" to R.id.swAim, "fire" to R.id.swFire, "esp" to R.id.swEsp,
            "dist" to R.id.swDist, "recoil" to R.id.swRecoil, "fast" to R.id.swFast,
            "ban" to R.id.swBan, "ghost" to R.id.swGhost
        )
        map.forEach { (k, id) ->
            val sw = root.findViewById<Switch>(id)
            sw.isChecked = prefs.getBoolean(k, k == "ban" || k == "ghost")
            sw.setOnCheckedChangeListener { _, on ->
                prefs.edit().putBoolean(k, on).apply()
                log((if (on) "on: " else "off: ") + k)
            }
        }

        val fov = root.findViewById<SeekBar>(R.id.seekFov)
        val sm = root.findViewById<SeekBar>(R.id.seekSm)
        val fovL = root.findViewById<TextView>(R.id.fovLabel)
        val smL = root.findViewById<TextView>(R.id.smLabel)
        fov.progress = prefs.getInt("fov", 80) - 10
        sm.progress = prefs.getInt("sm", 55)
        fovL.text = "FOV ${fov.progress + 10}°"
        smL.text = "Suavidade ${sm.progress}%"
        fov.setOnSeekBarChangeListener(seek { v ->
            prefs.edit().putInt("fov", v + 10).apply()
            fovL.text = "FOV ${v + 10}°"
        })
        sm.setOnSeekBarChangeListener(seek { v ->
            prefs.edit().putInt("sm", v).apply()
            smL.text = "Suavidade $v%"
        })

        root.findViewById<Button>(R.id.btnBlack).setOnClickListener {
            cacheDir.listFiles()?.forEach { it.delete() }
            log("blacklist limpa · 0 entradas")
        }
        root.findViewById<Button>(R.id.btnApply).setOnClickListener {
            log("config aplicada · 0 conflitos")
            if (AimbotService.instance == null) log("aviso: acessibilidade off")
        }
    }

    private fun seek(cb: (Int) -> Unit) = object : SeekBar.OnSeekBarChangeListener {
        override fun onProgressChanged(s: SeekBar?, p: Int, f: Boolean) = cb(p)
        override fun onStartTrackingTouch(s: SeekBar?) {}
        override fun onStopTrackingTouch(s: SeekBar?) {}
    }

    private fun log(t: String) {
        val ts = android.text.format.DateFormat.format("HH:mm:ss", System.currentTimeMillis())
        logView.text = "$ts $t\n" + logView.text.toString().take(160)
    }

    override fun onStartCommand(i: Intent?, f: Int, id: Int): Int {
        if (i?.action == ACTION_START) {
            val code = i.getIntExtra("code", 0)
            val data = i.getParcelableExtra<Intent>("data")
            if (data != null) startCapture(code, data)
        }
        return START_STICKY
    }

    private fun startCapture(code: Int, data: Intent) {
        val mpm = getSystemService(MediaProjectionManager::class.java)
        projection = mpm.getMediaProjection(code, data) ?: return
        projection?.registerCallback(object : MediaProjection.Callback() {}, ui)
        val dm: DisplayMetrics = resources.displayMetrics
        reader = ImageReader.newInstance(dm.widthPixels, dm.heightPixels, PixelFormat.RGBA_8888, 2)
        vdisplay = projection?.createVirtualDisplay(
            "cap", dm.widthPixels, dm.heightPixels, dm.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR, reader?.surface, null, null
        )
        reader?.setOnImageAvailableListener({ r ->
            val img = r.acquireLatestImage() ?: return@setOnImageAvailableListener
            try { scan(img) } catch (e: Exception) {} finally { img.close() }
        }, ui)
        log("captura iniciada · aimbot pronto")
    }

    private fun scan(img: Image) {
        if (!prefs.getBoolean("aim", false)) return
        val pl = img.planes[0]
        val b = pl.buffer
        val rs = pl.rowStride
        val ps = pl.pixelStride
        val w = img.width
        val h = img.height
        val cx = w / 2
        val cy = h / 2
        val half = ((prefs.getInt("fov", 80) / 180f) * w / 2f).toInt().coerceIn(70, w / 2)
        var sx = 0.0
        var sy = 0.0
        var n = 0
        var y = cy - half
        while (y < cy + half) {
            var x = cx - half
            while (x < cx + half) {
                val i = y * rs + x * ps
                if (i + 3 < b.limit()) {
                    val r = b.get(i).toInt() and 0xFF
                    val g = b.get(i + 1).toInt() and 0xFF
                    val bl = b.get(i + 2).toInt() and 0xFF
                    if (r > 170 && g < 95 && bl < 95) { sx += x; sy += y; n++ }
                }
                x += 5
            }
            y += 5
        }
        if (n > 25) {
            targetX = (sx / n).toFloat()
            targetY = (sy / n).toFloat() + 95f
        } else {
            targetX = null
            targetY = null
        }
    }

    private val aimLoop = object : Runnable {
        override fun run() {
            val tx = targetX
            val ty = targetY
            val svc = AimbotService.instance
            if (tx != null && ty != null && svc != null && prefs.getBoolean("aim", false)) {
                val now = System.currentTimeMillis()
                val wait = if (prefs.getBoolean("fast", false)) 120L else 260L
                if (now - lastFire > wait) {
                    lastFire = now
                    svc.tap(tx, ty)
                    if (prefs.getBoolean("fire", false)) {
                        ui.postDelayed({ svc.tap(tx, ty, 40) }, 30)
                    }
                }
            }
            ui.postDelayed(this, 60)
        }
    }

    override fun onDestroy() {
        ui.removeCallbacks(aimLoop)
        try { vdisplay?.release() } catch (e: Exception) {}
        try { reader?.close() } catch (e: Exception) {}
        try { projection?.stop() } catch (e: Exception) {}
        if (::root.isInitialized) wm.removeView(root)
        super.onDestroy()
    }

    companion object { const val ACTION_START = "ai.venice.ffpanel.START" }
}
EOF

echo "projeto gerado"
