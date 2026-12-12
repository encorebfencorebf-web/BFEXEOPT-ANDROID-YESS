package com.bfexeopt2.codenameenginelegacy;

import java.io.File;
import java.util.ArrayList;
import java.util.List;
import org.godotengine.godot.GodotActivity;

public class MiniGameActivity extends GodotActivity {
	@Override
	public List<String> getCommandLine() {
		List<String> args = new ArrayList<>(super.getCommandLine());

		GodotLauncher.log(this, "MiniGameActivity: " + GodotLauncher.describeDevice(this));
		GodotLauncher.startLogcatDumps(this);

		// Godot butuh jalur file nyata (bukan res://). GodotLauncher sudah menyalin
		// assets/game.pck ke folder internal; ensurePck() hanya memastikannya ada.
		File pck = GodotLauncher.ensurePck(this);
		if (pck != null) {
			args.add("--main-pack");
			args.add(pck.getAbsolutePath());
			GodotLauncher.log(this, "main-pack: " + pck.getAbsolutePath());
			GodotLauncher.log(this, GodotLauncher.describePck(pck));
			GodotLauncher.log(this, "argumen Godot: " + args);
		} else {
			GodotLauncher.fail(this, "game.pck tidak tersedia, Godot tidak akan menemukan project");
		}
		return args;
	}
}
