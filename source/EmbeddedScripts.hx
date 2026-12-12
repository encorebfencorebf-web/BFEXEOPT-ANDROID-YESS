import haxe.Resource;
import sys.FileSystem;
import sys.io.File;
using StringTools;

class EmbeddedScripts {
    /**
     * Tulis ulang semua script tertanam ke disk (path relatif terhadap cwd).
     * Dipanggil sesudah Sys.setCwd() dan MobileUtil.copyMods().
     */
    public static function restore():Int {
        var idx = Resource.getString("scripts_index");
        if (idx == null) {
            trace("EmbeddedScripts: tidak ada index (build tanpa script tertanam)");
            return 0;
        }
        var count = 0;
        for (line in idx.split("\n")) {
            var p = line.trim().split("|");
            if (p.length != 2) continue;
            var path = p[0];
            var code = Resource.getString(p[1]);
            if (code == null) continue;
            try {
                mkdirs(haxe.io.Path.directory(path));
                // lewati kalau isinya sudah sama (hemat waktu)
                if (!FileSystem.exists(path) || File.getContent(path) != code)
                    File.saveContent(path, code);
                count++;
            } catch (e:Dynamic) {
                trace('EmbeddedScripts: gagal menulis $path: $e');
            }
        }
        trace('EmbeddedScripts: $count script dipulihkan');
        return count;
    }

    static function mkdirs(dir:String):Void {
        if (dir == null || dir == "" || FileSystem.exists(dir)) return;
        mkdirs(haxe.io.Path.directory(dir));
        FileSystem.createDirectory(dir);
    }
}
