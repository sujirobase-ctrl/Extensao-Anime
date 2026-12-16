package eu.kanade.tachiyomi.animeextension.pt.tomatobr;

import android.R;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.widget.Toast;

public final class TomatoSession {
    private static final String CHANNEL = "tomato_br_session";
    public static final String EXPIRED = "tomato_session_needs_login";
    private static final int NOTICE = 2727524;

    static void lambda$rejected$0(Context context, String str) {
        if (context == null) {
            return;
        }
        Toast.makeText(context, str, 1).show();
    }

    private TomatoSession() {
    }

    public static void renewed(Context context, SharedPreferences sharedPreferences) {
        NotificationManager notificationManager;
        sharedPreferences.edit().putBoolean(EXPIRED, false).remove("tomato_session_last_notice").apply();
        if (context == null || (notificationManager = (NotificationManager) context.getSystemService("notification")) == null) {
            return;
        }
        notificationManager.cancel(NOTICE);
    }

    public static synchronized void rejected(final Context context, SharedPreferences sharedPreferences) {
        long jCurrentTimeMillis = System.currentTimeMillis();
        long j = sharedPreferences.getLong("tomato_session_last_notice", 0L);
        sharedPreferences.edit().putBoolean(EXPIRED, true).apply();
        if (jCurrentTimeMillis - j < 300000) {
            return;
        }
        sharedPreferences.edit().putLong("tomato_session_last_notice", jCurrentTimeMillis).apply();
        final String str = "Sessão Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar.";
        new Handler(Looper.getMainLooper()).post(new Runnable() {
            @Override // java.lang.Runnable
            public final void run() {
                TomatoSession.lambda$rejected$0(context, str);
            }
        });
        try {
            if (Build.VERSION.SDK_INT >= 33 && context.checkSelfPermission("android.permission.POST_NOTIFICATIONS") != 0) {
                return;
            }
            NotificationManager notificationManager = (NotificationManager) context.getSystemService("notification");
            if (notificationManager == null) {
                return;
            }
            if (Build.VERSION.SDK_INT >= 26) {
                notificationManager.createNotificationChannel(new NotificationChannel(CHANNEL, "Sessão Tomato BR", 3));
            }
            Notification.Builder builder = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(context, CHANNEL) : new Notification.Builder(context);
            Intent launchIntentForPackage = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
            if (launchIntentForPackage != null) {
                builder.setContentIntent(PendingIntent.getActivity(context, NOTICE, launchIntentForPackage, 201326592));
            }
            notificationManager.notify(NOTICE, builder.setSmallIcon(R.drawable.ic_dialog_info).setContentTitle("Entre novamente no Tomato").setContentText("Sessão Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar.").setStyle(new Notification.BigTextStyle().bigText("Sessão Tomato expirada ou acesso recusado. Abra Tomato BR > Entrar no Tomato para renovar.")).setAutoCancel(true).build());
        } catch (RuntimeException e) {
        }
    }
}
