import haxe.Json;
import haxe.ds.StringMap;
import openfl.utils.Assets;
import funkin.backend.MusicBeatState;

var script = importScript("data/scripts/in-state-cutscene");
var done:Bool = false;

// baca JSON di data/config/ lalu ubah jadi Map (nama lagu -> data)
function loadSongJson(fileName:String) {
    var map = new StringMap();
    var path:String = Paths.file("data/config/" + fileName + ".json");

    if (!Assets.exists(path)) {
        trace("startup: file tidak ditemukan: " + path);
        return map;
    }

    try {
        var json:Dynamic = Json.parse(Assets.getText(path));
        for (key in Reflect.fields(json))
            map.set(key.toLowerCase(), Reflect.field(json, key));
    } catch (e:Dynamic) {
        trace("startup: gagal membaca " + path + " : " + e);
    }
    return map;
}

function goTitle() {
    if (done) return;
    done = true;
    MusicBeatState.skipTransOut = true;
    FlxG.switchState(new ModState("BHTitleState"));
}

function create() {
    // data dimuat dulu, sebelum video diputar
    FlxG.save.data.loadedTcards = loadSongJson("tcards");
    FlxG.save.data.loadedSongDescs = loadSongJson("pauseDesc");
    FlxG.save.flush();

    if (script == null) {
        goTitle();
        return;
    }

    script.call("startVideo", ["warning_bh", function() {
        goTitle();
    }, "mp4"]);
}

// tombol A untuk skip cutscene
function postCreate() {
    addButton("A");
    addButtonCamera();
}

function update(elapsed:Float) {
    if (controls.ACCEPT) goTitle();
}
