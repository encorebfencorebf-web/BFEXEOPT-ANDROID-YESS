import haxe.Resource;
using StringTools;

class EmbeddedScripts {
    static var map:Map<String, String>;

    static function init():Void {
        if (map != null) return;
        map = new Map();
        var idx = Resource.getString("scripts_index");
        if (idx == null) return;
        for (line in idx.split("\n")) {
            var p = line.trim().split("|");
            if (p.length == 2) map.set(p[0], p[1]);
        }
    }

    /** Return isi script tertanam, atau null kalau tidak ada. */
    public static function get(path:String):Null<String> {
        init();
        path = path.replace("\\", "/");
        var i = path.indexOf("mods/");
        if (i < 0) return null;
        var id = map.get(path.substr(i));
        return id == null ? null : Resource.getString(id);
    }
}
