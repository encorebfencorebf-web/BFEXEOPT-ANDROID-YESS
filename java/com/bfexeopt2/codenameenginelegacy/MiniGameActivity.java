package com.bfexeopt2.codenameenginelegacy;

import java.util.ArrayList;
import java.util.List;
import org.godotengine.godot.GodotActivity;

public class MiniGameActivity extends GodotActivity {
	@Override
	public List<String> getCommandLine() {
		List<String> args = new ArrayList<>(super.getCommandLine());
		args.add("--main-pack");
		args.add("res://game.pck"); // file ada di assets APK
		return args;
	}
}
