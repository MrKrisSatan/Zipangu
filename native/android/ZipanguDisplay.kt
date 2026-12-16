package org.zipangu.fieldlab

import android.app.Activity
import android.app.Presentation
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.hardware.display.DisplayManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.DisplayMetrics
import android.view.Display
import android.view.WindowManager
import android.widget.Button
import android.widget.GridLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import org.json.JSONObject
import java.util.UUID
import java.io.File
import java.util.concurrent.atomic.AtomicBoolean

/** A Presentation owns no gameplay or save state. Only immutable view data crosses the bridge. */
class ZipanguDisplay(godot: Godot) : GodotPlugin(godot), DisplayManager.DisplayListener {
    private val ui = Handler(Looper.getMainLooper())
    private var manager: DisplayManager? = null
    private var panel: Gear? = null
    private var latest: JSONObject? = null
    private var active = false
    private var ready = false
    @Volatile private var closed = false
    private val copying = AtomicBoolean(false)
    private var staged: File? = null
    private var enabled = true
    private val pickRequest = 7351

    override fun getPluginName() = "ZipanguDisplay"
    override fun getPluginSignals() = setOf(SignalInfo("displayEvent", String::class.java))

    private fun send(event: JSONObject) {
        if (!closed && ready) emitSignal("displayEvent", event.toString())
    }

    private fun report(message: String, attached: Boolean = false) {
        send(JSONObject().put("attached", attached).put("notice", message))
    }

    @UsedByGodot fun probe() {
        ui.post {
            if (!closed) {
                enabled = true
                ready = true
                discover()
            }
        }
    }

    @UsedByGodot fun detach() {
        ui.post { enabled = false; dismissPanel() }
    }

    @UsedByGodot fun publish(json: String) {
        ui.post {
            if (!closed) {
                latest = JSONObject(json)
                panel?.render()
            }
        }
    }

    private fun dismissPanel() {
        val previous = panel
        panel = null
        previous?.dismiss()
    }

    private fun discover() {
        if (!active || !enabled || !ready || closed) return
        val host = activity ?: return
        val displays = manager ?: return
        val mainId = host.display?.displayId
        val eligible = displays.getDisplays(DisplayManager.DISPLAY_CATEGORY_PRESENTATION)
            .filter { it.displayId != mainId && it.isValid && it.state != Display.STATE_OFF }
        if (panel != null && eligible.any { it.displayId == panel?.display?.displayId }) {
            report(if (panel?.calibrated == true) "Second screen active" else "Tap the target on the other screen", panel?.calibrated == true)
            return
        }
        dismissPanel()
        val display = eligible.firstOrNull()
        if (display == null) {
            report("Single screen · no presentation display")
            return
        }
        try {
            val next = Gear(host, display)
            panel = next
            next.setOnDismissListener {
                if (panel === next) {
                    panel = null
                    report("Display lost · single screen")
                }
            }
            next.show()
            report("Tap the target on the other screen")
        } catch (problem: RuntimeException) {
            if (host.applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE != 0) {
                android.util.Log.w("ZipanguDisplay", "Secondary surface unavailable", problem)
            }
            dismissPanel()
            report("Single screen · " + problem.javaClass.simpleName)
        }
    }

    override fun onMainResume() {
        if (closed || active) return
        active = true
        if (!copying.get()) activity?.cacheDir?.let { File(it, "zipangu-field-input.tmp").delete() }
        manager = activity?.getSystemService(DisplayManager::class.java)
        manager?.registerDisplayListener(this, ui)
        discover()
    }

    override fun onMainPause() {
        active = false
        manager?.unregisterDisplayListener(this)
        manager = null
        dismissPanel()
        report("Single screen")
    }

    override fun onMainDestroy() {
        closed = true
        onMainPause()
        latest = null
        ui.removeCallbacksAndMessages(null)
    }

    override fun onDisplayAdded(id: Int) = discover()
    override fun onDisplayRemoved(id: Int) = discover()
    override fun onDisplayChanged(id: Int) = discover()

    @UsedByGodot fun stagedFile(): String = staged?.absolutePath.orEmpty()

    @UsedByGodot fun clearStaged() {
        ui.post {
            staged?.delete()
            staged = null
            copying.set(false)
        }
    }

    @UsedByGodot fun pick() {
        ui.post {
            val host = activity ?: return@post
            if (copying.get()) return@post
            try {
                val open = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                host.startActivityForResult(open, pickRequest)
            } catch (_: RuntimeException) {
                report("No document picker available")
            }
        }
    }

    override fun onMainActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != pickRequest || closed) return
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null || uri.scheme != "content") {
            send(JSONObject().put("notice","Selection cancelled"))
            return
        }
        val host = activity ?: return
        val resolver = host.contentResolver
        if (!copying.compareAndSet(false, true)) return
        val dir = host.cacheDir
        val target = File(dir, "zipangu-field-input.tmp")
        send(JSONObject().put("notice","Reading local HeartGold file…"))
        Thread {
            val message = try {
                val limit = 134217728L
                if (dir.usableSpace < limit + 2097152L) error("storage")
                var total = 0L
                resolver.openInputStream(uri)?.use { input ->
                    target.outputStream().buffered().use { output ->
                        val chunk = ByteArray(262144)
                        while (!closed) {
                            val amount = input.read(chunk)
                            if (amount <= 0) break
                            total += amount
                            if (total > limit) break
                            output.write(chunk,0,amount)
                        }
                    }
                }
                if (total == limit && !closed) null else "Expected a 128 MiB HeartGold dump"
            } catch (_: Exception) { "Check file access and storage space" }
            ui.post {
                if (closed || message != null) {
                    target.delete()
                    copying.set(false)
                    if (!closed) send(JSONObject().put("notice",message))
                } else {
                    staged = target
                    send(JSONObject().put("staged",true))
                }
            }
        }.start()
    }

    private inner class Gear(ctx: Context, private val screen: Display) : Presentation(ctx, screen, android.R.style.Theme_Material_NoActionBar_Fullscreen) {
        var calibrated = false
        private lateinit var content: LinearLayout
        private lateinit var detail: TextView
        private lateinit var footer: TextView
        private val actions = listOf("Party","Bag","Map","Weather","Dex","Academy","Contacts","Quests","Trainer","Settings","flight","training")
        private val controls = mutableListOf<Button>()
        private var shown: JSONObject? = null

        override fun onCreate(savedInstanceState: Bundle?) {
            super.onCreate(savedInstanceState)
            window?.addFlags(WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE)
            val metrics = DisplayMetrics()
            @Suppress("DEPRECATION")
            screen.getRealMetrics(metrics)
            content = LinearLayout(context).apply {
                orientation = LinearLayout.VERTICAL
                setPadding(24,24,24,24)
                setBackgroundColor(Color.rgb(25,40,64))
            }
            setContentView(ScrollView(context).apply {
                isFillViewport = true
                setBackgroundColor(Color.rgb(25,40,64))
                addView(content)
            })
            detail = TextView(context).apply {
                setTextColor(Color.WHITE)
                textSize = 17f
                minLines = 3
                text = "ZIPANGU   /   POKÉGEAR\n" + screen.name + "    ·    " +
                    metrics.widthPixels + " × " + metrics.heightPixels + "\nKeep the game above and use this screen for menus."
            }
            content.addView(detail)
            content.addView(Button(context).apply {
                isAllCaps = false
                textSize = 18f
                setTextColor(Color.rgb(25,40,64))
                backgroundTintList = android.content.res.ColorStateList.valueOf(Color.rgb(255,203,97))
                text = "Activate Pokégear"
                setOnClickListener {
                    if (panel !== this@Gear) return@setOnClickListener
                    calibrated = true
                    content.removeView(this)
                    addControls()
                    render()
                    report("Second screen active", true)
                }
            })
        }

        private fun addControls() {
            val grid = GridLayout(context).apply { columnCount = 3 }
            content.addView(grid)
            for ((slot, action) in (actions + listOf("confirm","back","detach")).withIndex()) {
                val btn = Button(context).apply {
                    isAllCaps = false
                    textSize = 15f
                    setTextColor(Color.WHITE)
                    backgroundTintList = android.content.res.ColorStateList.valueOf(Color.rgb(50,77,110))
                    text = if (action == "detach") "Single screen" else action
                    layoutParams = GridLayout.LayoutParams().apply {
                        width = 0
                        columnSpec = GridLayout.spec(GridLayout.UNDEFINED, 1f)
                    }
                    var captured: JSONObject? = null
                    setOnTouchListener { _, event ->
                        when (event.actionMasked) {
                            android.view.MotionEvent.ACTION_DOWN -> captured = shown
                            android.view.MotionEvent.ACTION_CANCEL -> captured = null
                        }
                        false
                    }
                    setOnClickListener {
                        val s = captured ?: return@setOnClickListener
                        captured = null
                        if (panel !== this@Gear || !active) return@setOnClickListener
                        val options = s.optJSONObject("practice")?.optJSONArray("options")
                        val choice = if (options == null || action == "detach") action else {
                            val item = options.optJSONObject(slot) ?: return@setOnClickListener
                            if (!item.optBoolean("enabled")) return@setOnClickListener
                            item.getString("id")
                        }
                        send(JSONObject().put("id", UUID.randomUUID().toString())
                            .put("session_id",s.getString("session_id")).put("revision",s.getLong("revision"))
                            .put("context",s.getString("context")).put("action",choice))
                    }
                }
                controls.add(btn)
                grid.addView(btn)
            }
            footer = TextView(context).apply {
                textSize = 15f
                setTextColor(Color.rgb(130,231,198))
                setPadding(16,24,16,20)
            }
            content.addView(footer)
        }

        fun render() {
            if (!calibrated) return
            val s = latest ?: return
            val d = s.getJSONObject("data")
            val index = s.getInt("tab")
            val field = s.getString("context")
            val title = actions[index]
            val practice = s.optJSONObject("practice")
            val options = practice?.optJSONArray("options")
            val party = d.optJSONObject("party")
            val expedition = d.optJSONObject("journey")?.optJSONObject("expedition")
            val body = when (title) {
                "Contacts" -> if (d.has("journey")) "Atlas   ·   Confirm for a free flight" else "Sora   ·   Survey Garden"
                "Party" -> if (d.has("journey")) s.optString("team") + "\nConfirm to manage team and PC" else party?.let {
                    it.getString("starter").replaceFirstChar { c -> c.uppercase() } +
                        "  ·  Lv. 5  ·  HP " + it.getInt("hp") + "\nPractical   " + it.getString("practical")
                } ?: "Enrol at Academy and visit Founders’ Hall"
                "Dex" -> if (expedition != null) {
                    val seen = expedition.getJSONArray("seen").length()
                    val badges = expedition.getJSONArray("badges").length()
                    "Wild species   $seen / 8    ·    Badges   $badges / 2\nConfirm for field records"
                } else party?.let {
                    val owned = mutableListOf(it.getString("starter"))
                    val claims = d.optJSONObject("journey")?.optJSONObject("roster")?.optJSONObject("claims")
                    claims?.keys()?.forEach { key -> owned.add(claims.getString(key)) }
                    "Owned   " + owned.joinToString(", ") +
                        if (it.getString("practical") == "pending") "" else "\nSeen   Eclipse Cleffa"
                } ?: "Visit Founders’ Hall"
                "Weather" -> listOf("Clear","Breeze","Rain","Cloud")[(d.getInt("steps") / 24) % 4]
                "Map" -> when {
                    field == "study" -> "New Bark study  ·  Back to return"
                    d.optString("district","garden") != "garden" -> s.optString("location") + "\n" + s.optString("directions")
                    s.optBoolean("grid_ready") -> "Confirm to start New Bark collision study"
                    else -> "Garden   " + d.getInt("x") + ", " + d.getInt("y")
                }
                "Trainer" -> d.optJSONObject("profile")?.let {
                    it.getString("name") + "  ·  ₽" + it.getInt("funds") + "\n" +
                        it.getString("outfit").replace('_',' ') + "  ·  " + s.optString("headwear") + "\nConfirm to change\n" + s.optString("training")
                } ?: "Steps   " + d.getInt("steps")
                "Academy" -> when {
                    field == "admission" || field == "journal" -> "Continue on the main screen"
                    !d.has("identity") -> "Confirm to enrol"
                    else -> s.optString("academy")
                }
                "Bag" -> (if (d.getBoolean("reward")) "Sky pin   ·   " else "") +
                    "Potions   " + (party?.optInt("potions") ?: 0) +
                    "   ·   Poké Balls   " + ((d.optJSONObject("journey")?.optJSONObject("market")?.optInt("balls") ?: 0) + (expedition?.optInt("supply") ?: 0) + (d.optJSONObject("campus")?.optInt("balls") ?: 0)) +
                    (if (d.optString("district") == "kanto") "\nConfirm for Harbour Market" else "")
                else -> s.getString("task")
            }
            detail.text = "Pokégear   /   " + title + "\n" + (s.optString("message").ifEmpty { body })
            if (options != null) {
                val round = practice.optJSONObject("duel")?.optInt("turn")
                detail.text = if (practice.has("service")) practice.optString("heading") + "\n" + practice.optString("hint") else when (field) {
                    "starter" -> "Choose your first partner"
                    "pledge" -> "Confirm your permanent choice"
                    "challenge" -> "Dyanari   /   Practical"
                    "battle" -> "Turn $round   /   Clear"
                    else -> "Match complete"
                }
            }
            footer.text = when {
                options != null -> "Touch a choice or use the D-pad and A."
                field == "study" -> "New Bark    ·    Walk on the main screen."
                field == "menu" -> "Back to resume walking    ·    " + s.optString("location")
                else -> s.optString("location") + "    ·    " + s.optString("route").ifEmpty { s.optString("task") }
            }
            val defaults = actions + listOf("Confirm","Back","Single screen")
            controls.forEachIndexed { i, button ->
                if (button.isPressed) button.cancelPendingInputEvents()
                val choice = options?.optJSONObject(i)
                button.visibility = if ((options == null && defaults[i] in listOf("flight","training") && !d.has("journey")) || (options != null && choice == null && i != controls.lastIndex))
                    android.view.View.GONE else android.view.View.VISIBLE
                button.text = if (choice == null) when (defaults[i]) {
                    "training" -> "Progress"
                    "flight" -> "Flight"
                    "Confirm" -> if (field == "field") "Check" else "Confirm"
                    "Back" -> if (field == "field") "Pause" else "Back"
                    else -> defaults[i]
                } else listOf(
                    choice.getString("name"), choice.optString("detail")
                ).filter { it.isNotEmpty() }.joinToString("\n")
                button.isEnabled = if (options != null) {
                    i == controls.lastIndex || choice?.optBoolean("enabled") == true
                } else when (field) {
                    "admission", "journal" -> i == controls.lastIndex
                    "field", "menu" -> true
                    else -> i >= actions.size
                }
                val chosen = i == (practice?.optInt("cursor",index) ?: index)
                button.alpha = if (button.isEnabled) 1f else 0.5f
                button.setTextColor(if (chosen) Color.rgb(25,40,64) else Color.WHITE)
                button.backgroundTintList = android.content.res.ColorStateList.valueOf(
                    if (chosen) Color.rgb(255,203,97) else Color.rgb(50,77,110))
            }
            shown = s
        }
    }
}
