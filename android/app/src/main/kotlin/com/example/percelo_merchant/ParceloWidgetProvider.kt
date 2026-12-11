package com.example.percelo_merchant

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Home screen widget: upcoming payment, today's orders, parcels on the way.
 *  The numbers are written by the app (HomeWidget.saveWidgetData). */
class ParceloWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { id ->
            val views = RemoteViews(context.packageName, R.layout.parcelo_widget).apply {
                setTextViewText(R.id.w_due, widgetData.getString("w_due", "৳0"))
                setTextViewText(R.id.w_today, widgetData.getString("w_today", "Today: 0 orders"))
                setTextViewText(R.id.w_active, widgetData.getString("w_active", "On the way: 0"))
                val pending = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
