import haxe.Json;
import openfl.utils.Assets;
import flixel.text.FlxText;
import flixel.util.FlxAxes;
import flixel.FlxG;
import flixel.util.FlxTimer;

var bgSprite:FlxSprite;
var guater:FlxSprite;
var portrait:FlxSprite;
var fade:FlxSprite;
var done:Bool = false;

function goNext() {
    if (done) return;
    done = true;

    if (FlxG.save.data.cutsceneToPlay != null && FlxG.save.data.cutsceneToPlay != "") {
        if (FlxG.sound.music != null) FlxG.sound.music.stop();
        FlxG.switchState(new ModState("EnterSongCutscene"));
        return;
    }
    FlxG.switchState(new PlayState());
}

// "Miles De Likes", "miles_de_likes", "miles-de-likes" dianggap sama
function normalize(s:String):String {
    return StringTools.replace(StringTools.replace(s.toLowerCase(), " ", "-"), "_", "-");
}

// Nama file JSON credits di data/config/ (tanpa .json). Kalau beda, tambahkan di sini.
var jsonNames:Array<String> = ["tcards", "tcard", "credits", "songCredits"];

function findData(songName:String):Dynamic {
    for (fileName in jsonNames) {
        var path:String = Paths.file('data/config/' + fileName + '.json');
        if (!Assets.exists(path)) continue;

        try {
            var all:Dynamic = Json.parse(Assets.getText(path));
            for (key in Reflect.fields(all)) {
                if (normalize(key) == normalize(songName)) return Reflect.field(all, key);
            }
            trace("StartCredits: '" + songName + "' tidak ada di " + path);
        } catch (e:Dynamic) {
            trace("StartCredits: gagal membaca " + path + " : " + e);
        }
        return null;
    }
    trace("StartCredits: file JSON credits tidak ditemukan di data/config/");
    return null;
}

function createSection(label:String, field:Array<String>) {
    var t = new FlxText(0, 0, 0, label);
    t.setFormat(Paths.font("KrabbyPatty.otf"), 45, 0x4646fa, "center");
    t.updateHitbox();

    var n = new FlxText(0, 0, 0, field.join("\n"));
    // huruf mengecil kalau namanya banyak supaya muat di layar
    var nameSize:Int = Std.int(Math.min(80, 480 / field.length));
    n.setFormat(Paths.font("KrabbyPatty.otf"), nameSize, 0x4646fa, "center");
    n.updateHitbox();

    var gap:Float = 20;
    t.y = (FlxG.height / 2) - ((t.height + gap + n.height) / 2);
    n.y = t.y + t.height + gap;

    t.screenCenter(FlxAxes.X);
    t.x -= 50;
    n.x = t.x + (t.width / 2) - (n.width / 2) + 35;

    t.angle = -10;
    n.angle = -10;
    t.alpha = 0;
    n.alpha = 0;

    add(t);
    add(n);
    return {title: t, names: n};
}

function fadeSection(sec:Dynamic, value:Float, delay:Float) {
    FlxTween.tween(sec.title, {alpha: value}, 0.4, {startDelay: delay});
    FlxTween.tween(sec.names, {alpha: value}, 0.4, {startDelay: delay});
}

function endCredits(delay:Float) {
    FlxTween.tween(fade, {alpha: 1}, 0.6, {startDelay: delay, onComplete: function(_) {
        new FlxTimer().start(0.5, function(tmr:FlxTimer) {
            goNext();
        });
    }});
}

function create() {
    var songName:String = PlayState.SONG.meta.name.toLowerCase();
    var data:Dynamic = findData(songName);


    bgSprite = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/bg'));
    bgSprite.screenCenter();
    add(bgSprite);

        guater = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/guater'));
    guater.scale.set(1.75, 1.75); // dulu 0.7, PNG sekarang 40% -> 0.7 / 0.4
    guater.alpha = 0.3;
    guater.updateHitbox();
    guater.screenCenter();
    guater.active = false;        // gambar diam, tidak perlu di-update tiap frame
    add(guater);

    var sections:Array<Dynamic> = [];
    if (data != null) {
        var list = [
            ["MUSIC", data.musicians],
            ["ART", data.artists],
            ["CODING", data.coders],
            ["CHART", data.charters]
        ];
        for (item in list) {
            if (item[1] != null && item[1].length > 0)
                sections.push(createSection(item[0], item[1]));
        }
    }

    if (Assets.exists(Paths.image('tcards/' + songName))) {
        portrait = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/' + songName));
        portrait.screenCenter();
        add(portrait);
    } else {
        trace("StartCredits: gambar tcards/" + songName + " tidak ditemukan");
    }

    fade = new FlxSprite(0, 0).makeGraphic(FlxG.width, FlxG.height, 0xFF000000);
    add(fade);

    FlxG.sound.playMusic(Paths.music('intros/' + songName), 1.0, false);

    FlxTween.tween(fade, {alpha: 0}, 0.6, {onComplete: function(_) {
        // Tanpa data credits: title card tetap tampil, lalu masuk lagu
        if (sections.length == 0) {
            endCredits(3.0);
            return;
        }

        FlxTween.tween(fade, {alpha: 1}, 0.5, {startDelay: 1.5, onComplete: function(_) {
            if (portrait != null) portrait.visible = false;
            sections[0].title.alpha = 1;
            sections[0].names.alpha = 1;

            FlxTween.tween(fade, {alpha: 0}, 0.4, {onComplete: function(_) {
                var outTime:Float = 1.8;
                fadeSection(sections[0], 0, outTime);

                for (i in 1...sections.length) {
                    var inTime:Float = outTime + 0.4;
                    outTime = inTime + 2.2;
                    fadeSection(sections[i], 1, inTime);
                    // timer terpisah supaya tween masuk dan keluar tidak bentrok
                    hideLater(sections[i], outTime);
                }

                endCredits(outTime + 0.4);
            }});
        }});
    }});
    
    addButton("A");
    addDPadCamera();
    addButtonCamera();
}

function hideLater(sec:Dynamic, delay:Float) {
    new FlxTimer().start(delay, function(tmr:FlxTimer) {
        fadeSection(sec, 0, 0);
    });
}

function update(elapsed:Float) {
    if (controls.ACCEPT || FlxG.keys.justPressed.ENTER || FlxG.keys.justPressed.SPACE) {
        goNext();
    }
}
