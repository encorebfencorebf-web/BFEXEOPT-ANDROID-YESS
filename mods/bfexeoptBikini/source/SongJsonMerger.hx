import sys.FileSystem;
import sys.io.File;
import haxe.Json;

class SongJsonMerger {
    public static function load(baseGame:String, packs:Array<Dynamic>, relativePath:String):Map<String, Dynamic> {
        var data:Map<String, Dynamic> = [];

        //First parse base mod
        loadFile(data, joinPath(baseGame, relativePath));

        //Then packs. is it getting boring by now???????
        if (packs != null) {
            for (pack in packs) {
                if (pack == null)
                    continue;

                var folder:Dynamic = pack.folder;

                if (folder == null)
                    continue;

                loadFile(data, joinPath(Std.string(folder), relativePath));
            }
        }

        return data;
    }

    static function loadFile(data:Map<String, Dynamic>, path:String):Void {
        if (path == null || !FileSystem.exists(path))
            return;

        var text:String;

        try {
            text = File.getContent(path);
        }
        catch (e:Dynamic) {
            trace("[SongJsonMerger] Failed to read " + path + ": " + Std.string(e));
            return;
        }

        if (text == null || text.length == 0)
            return;

        var parsed:Dynamic;

        try {
            parsed = Json.parse(text);
        } catch (e:Dynamic) {
            trace("[SongJsonMerger] Invalid JSON: " + path);
            return;
        }

        if (parsed == null)
            return;

        for (songName in Reflect.fields(parsed)) {
            var songData:Dynamic = Reflect.field(parsed, songName);

            if (songData == null)
                continue;

            var songId:String = toSongId(songName);

            //Later entries overwrite previous ones if same Id
            data.set(songId, songData);
        }
    }

    public static function toSongId(name:String):String {
        if (name == null)
            return "";

        return name.toLowerCase().split(" ").join("-");
    }

    static function joinPath(folder:String, relativePath:String):String {
        if (StringTools.endsWith(folder, "/"))
            return folder + relativePath;

        return folder + "/" + relativePath;
    }
}
