package com.bfexeopt2.codenameenginelegacy;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.os.Build;
import android.os.Environment;
import android.os.Handler;
import android.os.Looper;
import android.util.Log;
import android.widget.Toast;
import java.io.BufferedReader;
import java.io.DataInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.util.Arrays;
import org.haxe.extension.Extension;

public class GodotLauncher {
	private static final String TAG = "GodotLauncher";
	public static final String PCK_ASSET = "game.pck";
	private static boolean dumping = false;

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
			log(c, "game.pck disalin ke " + out.getAbsolutePath());
			log(c, describePck(out));
			return out;
		} catch (Throwable t) {
			fail(c, "ensurePck gagal: " + t);
			return null;
		}
	}

	/** Baca header pck: memastikan file yang dibaca Godot benar-benar pck dan versinya apa. */
	public static String describePck(File f) {
		try {
			DataInputStream in = new DataInputStream(new FileInputStream(f));
			byte[] head = new byte[20];
			try {
				in.readFully(head);
			} finally {
				in.close();
			}
			if (head[0] != 'G' || head[1] != 'D' || head[2] != 'P' || head[3] != 'C') {
				return "BUKAN pck Godot (header salah), ukuran " + f.length() + " byte";
			}
			int[] v = new int[4];
			for (int i = 0; i < 4; i++) {
				int o = 4 + i * 4;
				v[i] = (head[o] & 0xff) | ((head[o + 1] & 0xff) << 8) | ((head[o + 2] & 0xff) << 16) | ((head[o + 3] & 0xff) << 24);
			}
			return "pck valid: format " + v[0] + ", Godot " + v[1] + "." + v[2] + "." + v[3] + ", ukuran " + f.length() + " byte";
		} catch (Throwable t) {
			return "gagal membaca header pck: " + t;
		}
	}

	/** Info perangkat: model, versi Android, arsitektur CPU, dukungan Vulkan. */
	public static String describeDevice(Context c) {
		StringBuilder sb = new StringBuilder();
		sb.append(Build.MANUFACTURER).append(' ').append(Build.MODEL);
		sb.append(" | Android ").append(Build.VERSION.RELEASE).append(" (SDK ").append(Build.VERSION.SDK_INT).append(")");
		sb.append(" | ABI ").append(Arrays.toString(Build.SUPPORTED_ABIS));
		try {
			sb.append(" | vulkan=").append(c.getPackageManager().hasSystemFeature("android.hardware.vulkan.version"));
		} catch (Throwable ignored) {
		}
		return sb.toString();
	}

	/**
	 * Mulai thread yang menyimpan potongan logcat milik aplikasi ini (termasuk pesan error Godot)
	 * ke godot_logcat.txt beberapa detik setelah mini game dimulai. Aplikasi hanya bisa membaca
	 * log miliknya sendiri, jadi tidak butuh izin khusus.
	 */
	public static synchronized void startLogcatDumps(final Context c) {
		if (dumping) return;
		dumping = true;
		new Thread(new Runnable() {
			public void run() {
				int[] delays = {3000, 5000, 12000};
				for (int i = 0; i < delays.length; i++) {
					try {
						Thread.sleep(delays[i]);
					} catch (InterruptedException e) {
						return;
					}
					dumpLogcat(c, "godot_logcat.txt");
				}
			}
		}).start();
	}

	public static void dumpLogcat(Context c, String fileName) {
		try {
			Process p = Runtime.getRuntime().exec(new String[] {"logcat", "-d", "-v", "time", "-t", "2000"});
			BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
			StringBuilder sb = new StringBuilder();
			String line;
			while ((line = r.readLine()) != null) {
				String l = line.toLowerCase();
				if (l.contains("godot") || l.contains("androidruntime") || l.contains("fatal")
						|| l.contains("sigsegv") || l.contains("libc ") || l.contains("minigame")) {
					sb.append(line).append('\n');
				}
			}
			r.close();
			String text = sb.length() == 0 ? "(tidak ada baris godot di logcat)\n" : sb.toString();
			writeFile(new File(c.getFilesDir(), fileName), text, false);
			try {
				File dir = new File(Environment.getExternalStorageDirectory(), "bfexeoptfilev4");
				if (!dir.exists()) dir.mkdirs();
				writeFile(new File(dir, fileName), text, false);
			} catch (Throwable ignored) {
			}
		} catch (Throwable t) {
			log(c, "dumpLogcat gagal: " + t);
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

	private static void writeFile(File f, String s, boolean append) {
		try {
			FileWriter w = new FileWriter(f, append);
			w.write(s);
			w.close();
		} catch (Throwable ignored) {
		}
	}

	/**
	 * Catat ke logcat dan ke tiga file minigame_log.txt:
	 *  1. folder internal aplikasi (selalu bisa; dibaca oleh aplikasi tes)
	 *  2. /sdcard/bfexeoptfilev4/ (butuh izin akses semua file)
	 *  3. folder khusus aplikasi di Android/data (cadangan)
	 */
	public static void log(Context c, String msg) {
		Log.e(TAG, msg);
		String line = new java.util.Date() + "  " + msg + "\n";

		try {
			if (c != null) writeFile(new File(c.getFilesDir(), "minigame_log.txt"), line, true);
		} catch (Throwable ignored) {
		}

		try {
			File dir = new File(Environment.getExternalStorageDirectory(), "bfexeoptfilev4");
			if (!dir.exists()) dir.mkdirs();
			writeFile(new File(dir, "minigame_log.txt"), line, true);
		} catch (Throwable ignored) {
		}

		try {
			if (c == null) return;
			File dir = c.getExternalFilesDir(null);
			if (dir != null) writeFile(new File(dir, "minigame_log.txt"), line, true);
		} catch (Throwable ignored) {
		}
	}
}
