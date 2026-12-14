package funkin.backend.utils;

#if android
import lime.system.JNI;
#end
#if mobile
import mobile.backend.MobileUtil;
#end
#if sys
import sys.io.File;
#end

/**
 * Membuka mini game Godot (Android saja).
 * Mengembalikan true kalau Godot benar-benar dibuka, false kalau tidak (platform lain / gagal).
 *
 * Semua langkah dicatat ke godot_haxe_log.txt di folder game (mis. sdcard/bfexeoptfilev4/),
 * jadi kalau game keluar tiba-tiba, file itu menunjukkan langkah terakhir yang sempat berjalan.
 */
class GodotMiniGame {
	static inline var CLS:String = "com/bfexeopt2/codenameenginelegacy/GodotLauncher";

	/** Catat satu baris ke godot_haxe_log.txt (aman: tidak pernah melempar error). */
	public static function log(msg:String):Void {
		trace('[GodotMiniGame] $msg');
		#if (mobile && sys)
		try {
			var out = File.append(MobileUtil.getDirectory() + "godot_haxe_log.txt", false);
			out.writeString(Date.now().toString() + "  " + msg + "\n");
			out.close();
		} catch (e:Dynamic) {}
		#end
	}

	/** Dipanggil sekali saat game dibuka (dari Main): siapkan pencatat log dan simpan log proses sebelumnya. */
	public static function init():Void {
		#if android
		try {
			log("init: game dibuka");
			var setDir:Dynamic = JNI.createStaticMethod(CLS, "setLogDir", "(Ljava/lang/String;)V");
			if (setDir != null) setDir(MobileUtil.getDirectory());
			else log("init: GodotLauncher.setLogDir tidak ditemukan lewat JNI");

			var crash:Dynamic = JNI.createStaticMethod(CLS, "installCrashLogger", "()V");
			if (crash != null) crash();

			var prev:Dynamic = JNI.createStaticMethod(CLS, "dumpPreviousRun", "()V");
			if (prev != null) prev();
		} catch (e:Dynamic) {
			log('init gagal: $e');
		}
		#end
	}

	public static function launch():Bool {
		#if android
		log("launch(): dipanggil dari script");
		try {
			var fn:Dynamic = JNI.createStaticMethod(CLS, "launch", "()V");
			if (fn == null) {
				log("launch(): GodotLauncher.launch tidak ditemukan lewat JNI (class/method hilang dari APK?)");
				return false;
			}
			fn();
			log("launch(): panggilan JNI selesai");
			return true;
		} catch (e:Dynamic) {
			log('launch() gagal: $e');
			return false;
		}
		#else
		trace("GodotMiniGame hanya tersedia di Android");
		return false;
		#end
	}
}
