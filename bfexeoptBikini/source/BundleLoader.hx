import haxe.Json;
import haxe.ds.StringMap;
import sys.FileSystem;
import sys.io.File;
import openfl.utils.Assets;

/*
Versi untuk Codename Engine legacy 0.1.0:
fungsi static di class script tidak bisa dipanggil (Null Function Pointer),
jadi semua dibuat non-static. Pemakaian:
    var loader = new BundleLoader();
    var bundles = loader.loadBundles(modPath, FlxG.save.data.packList);
*/

class BundleLoader {
    public function new() {}

    public function loadBundles(baseModFolder:String, packs:Dynamic):Map<String, Dynamic> {
        var bundles:Map<String, Dynamic> = new StringMap();

        // 1. bundles.json dari mod utama
        var loaded:Bool = false;
        var basePath:String = baseModFolder + "/data/config/bundles.json";

        try {
            if (FileSystem.exists(basePath)) {
                loadText(File.getContent(basePath), basePath, bundles);
                loaded = true;
            }
        } catch (e:Dynamic) {
            trace("[BundleLoader] Gagal baca " + basePath + ": " + Std.string(e));
        }

        // cadangan lewat Assets kalau path file langsung tidak ketemu (Android)
        if (!loaded) {
            try {
                var assetPath:String = Paths.file("data/config/bundles.json");
                if (Assets.exists(assetPath)) {
                    loadText(Assets.getText(assetPath), assetPath, bundles);
                    loaded = true;
                }
            } catch (e:Dynamic) {
                trace("[BundleLoader] Gagal baca via Assets: " + Std.string(e));
            }
        }

        if (!loaded) trace("[BundleLoader] bundles.json tidak ditemukan (" + basePath + ")");

        // 2. bundles.json dari pack
        if (packs != null) {
            for (pack in packs) {
                if (pack == null) continue;

                var path:String = Std.string(pack.folder) + "/data/config/bundles.json";

                try {
                    if (FileSystem.exists(path)) loadText(File.getContent(path), path, bundles);
                } catch (e:Dynamic) {
                    trace("[BundleLoader] Gagal baca " + path + ": " + Std.string(e));
                }
            }
        }

        return bundles;
    }

    public function loadText(text:String, source:String, bundles:Map<String, Dynamic>):Void {
        if (text == null || text.length == 0) return;

        var parsed:Dynamic = null;
        try {
            parsed = Json.parse(text);
        } catch (e:Dynamic) {
            trace("[BundleLoader] JSON tidak valid di " + source + ": " + Std.string(e));
            return;
        }

        for (bundleName in Reflect.fields(parsed)) {
            var bundleObj:Dynamic = Reflect.field(parsed, bundleName);
            if (bundleObj == null) continue;

            var rawSongs:Dynamic = Reflect.field(bundleObj, "songs");
            var shopkeeperName:String = Reflect.field(bundleObj, "shopkeeper");

            var parsedSongs:Array<String> = [];
            if (rawSongs != null) {
                for (songName in rawSongs) {
                    var songId:String = toSongId(Std.string(songName));
                    if (songId != "" && !parsedSongs.contains(songId)) parsedSongs.push(songId);
                }
            }

            if (!bundles.exists(bundleName)) {
                bundles.set(bundleName, {songs: [], shopkeeper: shopkeeperName});
            }

            var targetBundle = bundles.get(bundleName);

            for (s in parsedSongs) {
                if (!targetBundle.songs.contains(s)) targetBundle.songs.push(s);
            }

            if (shopkeeperName != null) targetBundle.shopkeeper = shopkeeperName;
        }
    }

    public function toSongId(name:String):String {
        return name.toLowerCase().split(" ").join("-");
    }
}
