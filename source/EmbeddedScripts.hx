import haxe.Resource;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;
using StringTools;

class EmbeddedScripts {
    /**
     * Tulis ulang semua script tertanam ke disk.
     * @param base folder dasar tempat mods/ berada (di Android: MobileUtil.getDirectory())
     */
    public static function restore(base:String = ""):Int {
        var idx = Resource.getString("scripts_index");
        if (idx == null) {
            trace("EmbeddedScripts: tidak ada index (build tanpa script tertanam)");
            return 0;
        }
        var count = 0;
        for (line in idx.split("\n")) {
            var p = line.trim().split("|");
            if (p.length != 2) continue;
            var code = Resource.getString(p[1]);
            if (code == null) continue;
            var path = base == "" ? p[0] : Path.join([base, p[0]]);
            try {
                mkdirs(Path.directory(path));
                // lewati kalau isinya sudah sama (hemat waktu)
                if (!FileSystem.exists(path) || File.getContent(path) != code)
                    File.saveContent(path, code);
                count++;
            } catch (e:Dynamic) {
                trace('EmbeddedScripts: gagal menulis $path: $e');
            }
        }
        trace('EmbeddedScripts: $count script dipulihkan di "$base"');
        return count;
    }

    static function mkdirs(dir:String):Void {
        if (dir == null || dir == "" || FileSystem.exists(dir)) return;
        mkdirs(Path.directory(dir));
        FileSystem.createDirectory(dir);
    }
}
