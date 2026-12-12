package funkin.backend.utils;

#if android
import lime.system.JNI;
#end

/**
 * Membuka mini game Godot (Android saja).
 * Dari HScript:  import funkin.backend.utils.GodotMiniGame;
 *                GodotMiniGame.launch();
 */
class GodotMiniGame {
	public static function launch():Void {
		#if android
		var fn:Dynamic = JNI.createStaticMethod(
			"com/bfexeopt2/codenameenginelegacy/GodotLauncher",
			"launch", "()V");
		fn();
		#else
		trace("GodotMiniGame hanya tersedia di Android");
		#end
	}
}
