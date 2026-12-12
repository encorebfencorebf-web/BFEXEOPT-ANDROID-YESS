package com.bfexeopt2.codenameenginelegacy;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;
import java.io.File;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.Arrays;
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
					fail(a, "launch dibatalkan: game.pck gagal disiapkan");
					return;
				}
				a.runOnUiThread(new Runnable() {
					public void run() {
						try {
							log(a, "membuka MiniGameActivity");
							a.startActivity(new Intent(a, MiniGameActivity.class));
						} catch (Throwable t) {
							fail(a, "startActivity gagal: " + t);
						}
					}
				});
			}
		}).start();
	}

	/**
	 * Godot butuh jalur file nyata untuk --main-pack. Salin assets/game.pck ke folder internal
	 * aplikasi (hanya kalau belum ada atau APK baru diperbarui).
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

			InputStream in;
			try {
				in = c.getAssets().open(PCK_ASSET);
			} catch (IOException e) {
				String[] names = null;
				try {
					names = c.getAssets().list("");
				} catch (Throwable ignored) {
				}
				fail(c, "assets/" + PCK_ASSET + " tidak ditemukan. Isi assets: "
						+ (names == null ? "?" : Arrays.toString(names)));
				return null;
			}

			File tmp = new File(c.getFilesDir(), PCK_ASSET + ".tmp");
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
				fail(c, "gagal mengganti nama " + tmp + " ke " + out);
				return null;
			}
			log(c, "game.pck disalin: " + out.length() + " byte ke " + out.getAbsolutePath());
			return out;
		} catch (Throwable t) {
			fail(c, "ensurePck gagal: " + t);
			return null;
		}
	}

	/** Catat error dan tampilkan juga di layar, supaya terlihat tanpa harus membuka file log. */
	public static void fail(Context c, String msg) {
		log(c, msg);
		toast(c, "Mini game: " + msg);
	}

	private static void toast(final Context c, final String msg) {
		try {
			if (c == null) return;
			final Context app = c.getApplicationContext();
			new Handler(Looper.getMainLooper()).post(new Runnable() {
				public void run() {
					try {
						Toast.makeText(app, msg, Toast.LENGTH_LONG).show();
					} catch (Throwable ignored) {
					}
				}
			});
		} catch (Throwable ignored) {
		}
	}

	/**
	 * Catat ke logcat dan ke file yang bisa dibuka file manager biasa:
	 *   /sdcard/bfexeoptfilev4/minigame_log.txt   (utama)
	 * Cadangan (hanya bisa dibuka lewat adb atau file manager khusus):
	 *   /sdcard/Android/data/com.bfexeopt2.codenameenginelegacy/files/minigame_log.txt
	 */
	public static void log(Context c, String msg) {
		Log.e(TAG, msg);
		String line = new java.util.Date() + "  " + msg + "\n";

		// 1. Folder publik di /sdcard (butuh izin akses semua file)
		try {
			File dir = new File(Environment.getExternalStorageDirectory(), "bfexeoptfilev4");
			if (!dir.exists()) dir.mkdirs();
			FileWriter w = new FileWriter(new File(dir, "minigame_log.txt"), true);
			w.write(line);
			w.close();
		} catch (Throwable ignored) {
		}

		// 2. Cadangan di folder khusus aplikasi
		try {
			if (c == null) return;
			File dir = c.getExternalFilesDir(null);
			if (dir == null) return;
			FileWriter w = new FileWriter(new File(dir, "minigame_log.txt"), true);
			w.write(line);
			w.close();
		} catch (Throwable ignored) {
		}
	}
}
