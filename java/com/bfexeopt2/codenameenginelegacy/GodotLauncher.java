package com.bfexeopt2.codenameenginelegacy;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.util.Log;
import java.io.File;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.InputStream;
import java.io.OutputStream;
import org.haxe.extension.Extension;

public class GodotLauncher {
	private static final String TAG = "GodotLauncher";
	public static final String PCK_ASSET = "game.pck";

	/** Dipanggil dari Haxe. Menyiapkan game.pck lalu membuka MiniGameActivity. */
	public static void launch() {
		final Activity a = Extension.mainActivity;
		if (a == null) {
			Log.e(TAG, "launch: Extension.mainActivity null");
			return;
		}

		// Salin pck di thread terpisah supaya game tidak membeku, lalu buka activity di UI thread.
		new Thread(new Runnable() {
			public void run() {
				File pck = ensurePck(a);
				if (pck == null) {
					log(a, "launch dibatalkan: game.pck gagal disiapkan");
					return;
				}
				a.runOnUiThread(new Runnable() {
					public void run() {
						try {
							log(a, "membuka MiniGameActivity");
							a.startActivity(new Intent(a, MiniGameActivity.class));
						} catch (Throwable t) {
							log(a, "startActivity gagal: " + t);
						}
					}
				});
			}
		}).start();
	}

	/**
	 * Godot butuh jalur file nyata untuk --main-pack, tidak bisa membaca langsung dari assets APK.
	 * Salin assets/game.pck ke folder internal aplikasi (hanya kalau belum ada atau APK baru diperbarui).
	 */
	public static synchronized File ensurePck(Context c) {
		try {
			File out = new File(c.getFilesDir(), PCK_ASSET);

			long updated = 0;
			try {
				PackageInfo pi = c.getPackageManager().getPackageInfo(c.getPackageName(), 0);
				updated = pi.lastUpdateTime;
			} catch (Throwable ignored) {
			}

			if (out.exists() && out.length() > 0 && out.lastModified() >= updated) {
				return out;
			}

			File tmp = new File(c.getFilesDir(), PCK_ASSET + ".tmp");
			InputStream in = c.getAssets().open(PCK_ASSET);
			OutputStream os = new FileOutputStream(tmp);
			byte[] buf = new byte[1 << 16];
			int n;
			try {
				while ((n = in.read(buf)) != -1) {
					os.write(buf, 0, n);
				}
			} finally {
				in.close();
				os.close();
			}

			if (out.exists()) out.delete();
			if (!tmp.renameTo(out)) {
				log(c, "gagal mengganti nama " + tmp + " ke " + out);
				return null;
			}
			log(c, "game.pck disalin: " + out.length() + " byte ke " + out.getAbsolutePath());
			return out;
		} catch (Throwable t) {
			log(c, "ensurePck gagal: " + t);
			return null;
		}
	}

	/**
	 * Catat ke logcat dan ke file:
	 * /sdcard/Android/data/com.bfexeopt2.codenameenginelegacy/files/minigame_log.txt
	 */
	public static void log(Context c, String msg) {
		Log.e(TAG, msg);
		try {
			if (c == null) return;
			File dir = c.getExternalFilesDir(null);
			if (dir == null) return;
			FileWriter w = new FileWriter(new File(dir, "minigame_log.txt"), true);
			w.write(new java.util.Date() + "  " + msg + "\n");
			w.close();
		} catch (Throwable ignored) {
		}
	}
}
