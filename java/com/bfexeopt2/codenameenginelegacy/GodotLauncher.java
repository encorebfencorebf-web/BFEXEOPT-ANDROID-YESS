package com.bfexeopt2.codenameenginelegacy;

import android.app.Activity;
import android.content.Intent;
import org.haxe.extension.Extension;

public class GodotLauncher {
	public static void launch() {
		Activity a = Extension.mainActivity;
		if (a == null) return;
		a.startActivity(new Intent(a, MiniGameActivity.class));
	}
}
