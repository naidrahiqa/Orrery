package id.orrery.v4

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews

class OrreryHomeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (widgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, widgetId)
        }
    }

    companion object {
        private const val PREFS = "orrery_home_widget"
        private const val KEY_TITLE = "title"
        private const val KEY_TOTAL_LABEL = "totalLabel"
        private const val KEY_TOTAL_VALUE = "totalValue"
        private const val KEY_AVAILABLE_LABEL = "availableLabel"
        private const val KEY_AVAILABLE_VALUE = "availableValue"
        private const val KEY_AGENDA_LABEL = "agendaLabel"
        private const val KEY_AGENDA_VALUE = "agendaValue"

        fun saveAndUpdate(context: Context, data: Map<String, String>) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            prefs
                .edit()
                .putString(KEY_TITLE, data["title"].orEmpty())
                .putString(KEY_TOTAL_LABEL, data["totalLabel"].orEmpty())
                .putString(KEY_TOTAL_VALUE, data["totalValue"].orEmpty())
                .putString(KEY_AVAILABLE_LABEL, data["availableLabel"].orEmpty())
                .putString(KEY_AVAILABLE_VALUE, data["availableValue"].orEmpty())
                .putString(KEY_AGENDA_LABEL, data["agendaLabel"].orEmpty())
                .putString(KEY_AGENDA_VALUE, data["agendaValue"].orEmpty())
                .apply()
            updateAll(context)
        }

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(
                ComponentName(context, OrreryHomeWidgetProvider::class.java),
            )
            if (ids.isEmpty()) return
            for (widgetId in ids) {
                updateWidget(context, manager, widgetId)
            }
        }

        private fun updateWidget(
            context: Context,
            manager: AppWidgetManager,
            widgetId: Int,
        ) {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val views = RemoteViews(context.packageName, R.layout.orrery_widget)
            views.setTextViewText(
                R.id.widget_title,
                prefs.getString(KEY_TITLE, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_title),
            )
            views.setTextViewText(
                R.id.widget_total_label,
                prefs.getString(KEY_TOTAL_LABEL, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_total_label),
            )
            views.setTextViewText(
                R.id.widget_total_value,
                prefs.getString(KEY_TOTAL_VALUE, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_empty),
            )
            views.setTextViewText(
                R.id.widget_available_label,
                prefs.getString(KEY_AVAILABLE_LABEL, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_available_label),
            )
            views.setTextViewText(
                R.id.widget_available_value,
                prefs.getString(KEY_AVAILABLE_VALUE, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_empty),
            )
            views.setTextViewText(
                R.id.widget_agenda_label,
                prefs.getString(KEY_AGENDA_LABEL, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_agenda_label),
            )
            views.setTextViewText(
                R.id.widget_agenda_value,
                prefs.getString(KEY_AGENDA_VALUE, null)?.takeIf { it.isNotEmpty() }
                    ?: context.getString(R.string.widget_empty),
            )
            val intent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                action = Intent.ACTION_MAIN
                addCategory(Intent.CATEGORY_LAUNCHER)
            }
            val pending = PendingIntent.getActivity(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            manager.updateAppWidget(widgetId, views)
        }
    }
}
