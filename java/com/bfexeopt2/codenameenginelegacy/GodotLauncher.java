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

	private static String extraDir = null;
	private static boolean crashLoggerOn = false;

	/** Dipanggil dari Haxe saat game mulai: folder penyimpanan game (mis. /sdcard/bfexeoptfilev4/). */
	public static void setLogDir(String dir) {
		extraDir = dir;
		logMsg("log dir: " + dir);
	}

	/** Dipanggil dari Haxe: catat satu baris ke file log (tanpa perlu Context). */
	public static void logMsg(String msg) {
		log(Extension.mainActivity, msg);
	}

	/**
	 * Catat error Java yang tidak tertangkap (yang biasanya membuat game langsung keluar)
	 * ke crash_log.txt sebelum proses mati.
	 */
	public static synchronized void installCrashLogger() {
		if (crashLoggerOn) return;
		crashLoggerOn = true;
		final Thread.UncaughtExceptionHandler old = Thread.getDefaultUncaughtExceptionHandler();
		Thread.setDefaultUncaughtExceptionHandler(new Thread.UncaughtExceptionHandler() {
			public void uncaughtException(Thread t, Throwable e) {
				try {
					java.io.StringWriter sw = new java.io.StringWriter();
					e.printStackTrace(new java.io.PrintWriter(sw));
					writeAll(Extension.mainActivity, "crash_log.txt",
							new java.util.Date() + "  CRASH di thread " + t.getName() + "\n" + sw + "\n", true);
				} catch (Throwable ignored) {
				}
				if (old != null) old.uncaughtException(t, e);
			}
		});
	}

	/**
	 * Simpan log sistem milik aplikasi ini dari proses SEBELUMNYA (termasuk sebab game tiba-tiba keluar)
	 * ke previous_run_logcat.txt. Dipanggil dari Haxe tiap game dibuka.
	 */
	public static void dumpPreviousRun() {
		new Thread(new Runnable() {
			public void run() {
				Context c = Extension.mainActivity;
				if (c == null) c = appContext();
				dumpExitReasons(c);
				dumpLogcat(c, "previous_run_logcat.txt");
			}
		}).start();
	}

	/**
	 * Alasan Android untuk matinya proses game sebelumnya (Android 11+): kehabisan memori,
	 * crash native, dimatikan sistem, keluar sendiri, dll. Ini yang menjelaskan "game keluar
	 * tanpa error". Disimpan ke exit_reasons.txt.
	 */
	public static void dumpExitReasons(Context c) {
		try {
			if (c == null) c = appContext();
			logMsg("dumpExitReasons dipanggil, sdk=" + Build.VERSION.SDK_INT + ", context=" + (c != null));
			if (c == null) {
				writeAll(null, "exit_reasons.txt", "context aplikasi tidak tersedia, alasan keluar tidak bisa dibaca\n", false);
				return;
			}
			if (Build.VERSION.SDK_INT < 30) {
				writeAll(c, "exit_reasons.txt", "Android di bawah 11: alasan keluar tidak tersedia\n", false);
				return;
			}
			android.app.ActivityManager am = (android.app.ActivityManager) c.getSystemService(Context.ACTIVITY_SERVICE);
			java.util.List<android.app.ApplicationExitInfo> list = am.getHistoricalProcessExitReasons(null, 0, 8);
			StringBuilder sb = new StringBuilder();
			sb.append("Dicatat ").append(new java.util.Date()).append("  (paling baru di atas)\n");
			if (list == null || list.isEmpty()) sb.append("(tidak ada riwayat)\n");
			else for (android.app.ApplicationExitInfo i : list) {
				sb.append(new java.util.Date(i.getTimestamp())).append("  proses=").append(i.getProcessName())
					.append("  alasan=").append(reasonName(i.getReason()))
					.append("  status=").append(i.getStatus())
					.append("  rss=").append(i.getRss() / 1024).append("MB")
					.append("  pss=").append(i.getPss() / 1024).append("MB")
					.append("  ket=").append(i.getDescription()).append('\n');
			}
			writeAll(c, "exit_reasons.txt", sb.toString(), false);
		} catch (Throwable t) {
			log(c, "dumpExitReasons gagal: " + t);
		}
	}

	/** Cadangan kalau Extension.mainActivity belum siap: ambil Application lewat ActivityThread. */
	private static Context appContext() {
		try {
			Class<?> at = Class.forName("android.app.ActivityThread");
			Object app = at.getMethod("currentApplication").invoke(null);
			return (Context) app;
		} catch (Throwable t) {
			return null;
		}
	}

	private static String reasonName(int r) {
		switch (r) {
			case 1: return "EXIT_SELF (game menutup dirinya sendiri)";
			case 2: return "SIGNALED (dimatikan sinyal)";
			case 3: return "LOW_MEMORY (dimatikan sistem karena kehabisan memori)";
			case 4: return "CRASH (error Java tidak tertangkap)";
			case 5: return "CRASH_NATIVE (crash kode native/C++)";
			case 6: return "ANR (tidak merespons)";
			case 7: return "INITIALIZATION_FAILURE";
			case 8: return "PERMISSION_CHANGE";
			case 9: return "EXCESSIVE_RESOURCE_USAGE";
			case 10: return "USER_REQUESTED";
			case 11: return "USER_STOPPED";
			case 12: return "DEPENDENCY_DIED";
			case 13: return "OTHER";
			case 14: return "FREEZER";
			case 15: return "PERMISSION_CHANGE";
			case 16: return "PACKAGE_STATE_CHANGE";
			case 17: return "PACKAGE_UPDATED";
			default: return "tidak dikenal (" + r + ")";
		}
	}

	/** Dipanggil dari Haxe. Membuka MiniGameActivity. */
	public static void launch() {
		try {
			installCrashLogger();
			final Activity a = Extension.mainActivity;
			logMsg("launch() dipanggil, mainActivity=" + (a != null));
			if (a == null) {
				Log.e(TAG, "launch: Extension.mainActivity null");
				return;
			}
			startLogcatDumps(a);

			a.runOnUiThread(new Runnable() {
				public void run() {
					try {
						log(a, "membuka MiniGameActivity");
						a.startActivity(new Intent(a, MiniGameActivity.class));
						log(a, "startActivity selesai tanpa error");
					} catch (Throwable t) {
						fail(a, "startActivity gagal: " + t);
					}
				}
			});
		} catch (Throwable t) {
			Log.e(TAG, "launch gagal: " + t);
			try {
				logMsg("launch gagal: " + t);
			} catch (Throwable ignored) {
			}
		}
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
				int[] delays = {1500, 2000, 4000, 8000};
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
			Process p = Runtime.getRuntime().exec(new String[] {"logcat", "-d", "-v", "time", "-t", "4000"});
			BufferedReader r = new BufferedReader(new InputStreamReader(p.getInputStream()));
			StringBuilder sb = new StringBuilder();
			String line;
			while ((line = r.readLine()) != null) {
				String l = line.toLowerCase();
				if (l.contains("godot") || l.contains("androidruntime") || l.contains("fatal")
						|| l.contains("sigsegv") || l.contains("libc ") || l.contains("minigame")
						|| l.contains("signal") || l.contains("abort") || l.contains("hxcpp")
						|| l.contains("lowmemory") || l.contains("outofmemory") || l.contains("died")
						|| l.contains("killed") || l.contains("jni") || l.contains("crash")) {
					sb.append(line).append('\n');
				}
			}
			r.close();
			String text = sb.length() == 0 ? "(tidak ada baris godot di logcat)\n" : sb.toString();
			writeAll(c, fileName, text, false);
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

	private static boolean writeFile(File f, String s, boolean append) {
		try {
			FileWriter w = new FileWriter(f, append);
			w.write(s);
			w.close();
			return true;
		} catch (Throwable t) {
			Log.e(TAG, "gagal menulis " + f + ": " + t);
			return false;
		}
	}

	/** Semua folder tujuan log. Folder yang tidak bisa ditulis dilewati dan dicatat di logcat. */
	private static java.util.List<File> logDirs(Context c) {
		java.util.List<File> dirs = new java.util.ArrayList<File>();
		if (extraDir != null && extraDir.length() > 0) dirs.add(new File(extraDir));
		try {
			dirs.add(new File(Environment.getExternalStorageDirectory(), "bfexeoptfilev4"));
		} catch (Throwable ignored) {
		}
		try {
			if (c != null) {
				File ext = c.getExternalFilesDir(null);
				if (ext != null) dirs.add(ext);
				dirs.add(c.getFilesDir());
			}
		} catch (Throwable ignored) {
		}
		return dirs;
	}

	/** Tulis ke semua folder tujuan. Mengembalikan jumlah folder yang berhasil. */
	public static int writeAll(Context c, String name, String text, boolean append) {
		int ok = 0;
		for (File dir : logDirs(c)) {
			try {
				if (!dir.exists()) dir.mkdirs();
				if (writeFile(new File(dir, name), text, append)) ok++;
			} catch (Throwable t) {
				Log.e(TAG, "folder log gagal " + dir + ": " + t);
			}
		}
		return ok;
	}

	/**
	 * Catat ke logcat dan ke minigame_log.txt di: folder game (dari Haxe), /sdcard/bfexeoptfilev4/,
	 * Android/data dan folder internal aplikasi.
	 */
	public static void log(Context c, String msg) {
		Log.e(TAG, msg);
		writeAll(c, "minigame_log.txt", new java.util.Date() + "  " + msg + "\n", true);
	}
}
