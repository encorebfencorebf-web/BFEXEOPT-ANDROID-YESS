package funkin.backend.utils;

#if android
import lime.system.JNI;
#end

/**
 * Membuka mini game Godot (Android saja).
 * Mengembalikan true kalau Godot benar-benar dibuka, false kalau tidak (platform lain).
 */
class GodotMiniGame {
	public static function launch():Bool {
		#if android
		var fn:Dynamic = JNI.createStaticMethod(
			"com/bfexeopt2/codenameenginelegacy/GodotLauncher",
			"launch", "()V");
		fn();
		return true;
		#else
		trace("GodotMiniGame hanya tersedia di Android");
		return false;
		#end
	}
}
