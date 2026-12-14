package com.bfexeopt2.codenameenginelegacy;

import java.util.ArrayList;
import java.util.List;
import org.godotengine.godot.GodotActivity;

public class MiniGameActivity extends GodotActivity {
	@Override
	public List<String> getCommandLine() {
		// Library Godot dari Maven tidak mengizinkan --main-pack (path override dimatikan).
		// Project dibaca langsung dari assets APK (file hasil ekstrak pck), jadi tanpa argumen tambahan.
		List<String> args = new ArrayList<>(super.getCommandLine());
		GodotLauncher.log(this, "MiniGameActivity: " + GodotLauncher.describeDevice(this));
		GodotLauncher.startLogcatDumps(this);
		GodotLauncher.log(this, "argumen Godot: " + args);
		return args;
	}
}
