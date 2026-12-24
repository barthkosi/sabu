package com.example.sabu

import android.app.DatePickerDialog
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.PopupMenu
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class MainActivity : FlutterActivity() {
    private val channelName = "sabu/native_pickers"
    private var pendingMenuResult: MethodChannel.Result? = null
    private var pendingDateResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showMenu" -> showNativeMenu(call.arguments as? Map<*, *>, result)
                    "showDatePicker" -> showNativeDatePicker(call.arguments as? Map<*, *>, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun showNativeMenu(args: Map<*, *>?, result: MethodChannel.Result) {
        if (pendingMenuResult != null) {
            result.error("busy", "A menu is already open.", null)
            return
        }
        val options = (args?.get("options") as? List<*>)?.mapNotNull { it as? String }.orEmpty()
        if (options.isEmpty()) {
            result.success(null)
            return
        }
        val selected = args?.get("selected") as? String
        val density = resources.displayMetrics.density
        val left = (((args?.get("x") as? Number)?.toFloat() ?: 0f) * density).toInt()
        val top = (((args?.get("y") as? Number)?.toFloat() ?: 0f) * density).toInt()
        val width = (((args?.get("width") as? Number)?.toFloat() ?: 1f) * density).toInt().coerceAtLeast(1)
        val height = (((args?.get("height") as? Number)?.toFloat() ?: 1f) * density).toInt().coerceAtLeast(1)

        val root = window.decorView as ViewGroup
        val anchor = View(this)
        val params = FrameLayout.LayoutParams(width, height)
        params.leftMargin = left
        params.topMargin = top
        params.gravity = Gravity.TOP or Gravity.START
        root.addView(anchor, params)

        pendingMenuResult = result
        val popup = PopupMenu(this, anchor)
        options.forEachIndexed { index, option ->
            popup.menu.add(0, index, index, option).apply {
                isCheckable = true
                isChecked = option == selected
            }
        }
        popup.setOnMenuItemClickListener { item ->
            finishMenu(options.getOrNull(item.itemId))
            true
        }
        popup.setOnDismissListener {
            root.removeView(anchor)
            finishMenu(null)
        }
        popup.show()
    }

    private fun finishMenu(value: String?) {
        val reply = pendingMenuResult ?: return
        pendingMenuResult = null
        reply.success(value)
    }

    private fun showNativeDatePicker(args: Map<*, *>?, result: MethodChannel.Result) {
        if (pendingDateResult != null) {
            result.error("busy", "A date picker is already open.", null)
            return
        }
        val initial = parseDate(args?.get("initial") as? String) ?: Calendar.getInstance()
        val first = parseDate(args?.get("first") as? String)
        val last = parseDate(args?.get("last") as? String)

        pendingDateResult = result
        val dialog = DatePickerDialog(
            this,
            { _, year, month, day ->
                finishDate(String.format("%04d-%02d-%02d", year, month + 1, day))
            },
            initial.get(Calendar.YEAR),
            initial.get(Calendar.MONTH),
            initial.get(Calendar.DAY_OF_MONTH),
        )
        first?.let { dialog.datePicker.minDate = it.timeInMillis }
        last?.let { dialog.datePicker.maxDate = it.timeInMillis }
        dialog.setOnCancelListener { finishDate(null) }
        dialog.setOnDismissListener { finishDate(null) }
        dialog.show()
    }

    private fun finishDate(value: String?) {
        val reply = pendingDateResult ?: return
        pendingDateResult = null
        reply.success(value)
    }

    private fun parseDate(raw: String?): Calendar? {
        if (raw.isNullOrEmpty()) return null
        val parts = raw.split("-")
        if (parts.size != 3) return null
        val year = parts[0].toIntOrNull() ?: return null
        val month = parts[1].toIntOrNull() ?: return null
        val day = parts[2].toIntOrNull() ?: return null
        return Calendar.getInstance().apply {
            set(Calendar.YEAR, year)
            set(Calendar.MONTH, month - 1)
            set(Calendar.DAY_OF_MONTH, day)
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
    }
}
