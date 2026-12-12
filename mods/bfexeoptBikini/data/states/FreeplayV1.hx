import BaseFreeplay;
import flixel.FlxG;
import flixel.FlxSprite;

var baseFree:BaseFreeplay;
var whiteBg:FlxSprite;
var bgSprite:FlxSprite;
var boatSprite:FlxSprite;
var unheardSound = null;
var specialMode:Bool = false;

function makeImage(x:Float, y:Float, path:String):FlxSprite {
    var spr = new FlxSprite(x, y).loadGraphic(Paths.image(path));
    spr.scale.set(0.75, 0.75);
    spr.updateHitbox();
    add(spr);
    return spr;
}

function postCreate() {
    // supaya setelah lagu kembali ke freeplay yang ini
    FlxG.save.data.selectedVersion = 0;

    baseFree = new BaseFreeplay(this, 1);
    baseFree.music = "freeplay";
    baseFree.playSong();

    baseFree.songMixes = [
        "infinete" => ["infinete", "infinete-es-mix"]
    ];
    baseFree.songCutscenes = [
        "pool-parti" => "pizza_tower",
        "for-you-someday" => "for-you-someday",
        "Fertility" => "fertility-5",
        "kaka" => "vent-art"
    ];

    // latar putih 1x1 lalu diperbesar, hanya tampil di lagu "unheard"
    whiteBg = new FlxSprite().makeGraphic(1, 1, 0xFFFFFFFF);
    whiteBg.scale.set(FlxG.width, FlxG.height);
    whiteBg.updateHitbox();
    whiteBg.visible = false;
    add(whiteBg);

    bgSprite = makeImage(-95, -430, "states/freeplay/bg");
    boatSprite = makeImage(-100, -430, "states/freeplay/boat");
    makeImage(50, -150, "states/freeplay/sign");

    baseFree.createEyes();
    baseFree.createUI();

    // skor, miss, akurasi di kanan atas
    var texts:Array = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];
    var i:Int = 0;
    for (t in texts) {
        t.setFormat(Paths.font("KrabbyPatty.otf"), 18, 0xFFFFFFFF, "right");
        t.x = -10;
        t.y = 10 + i * 25;
        i++;
    }

    baseFree.onSelectionChanged = onSelectionChanged;
    baseFree.changeSelection(0);

    // tombol bawaan engine
    addDPad("FULL");
    addButton("A_B");
    addDPadCamera();
    addButtonCamera();
}

function update(elapsed:Float) {
    if (baseFree != null) baseFree.update(elapsed);
}

function onSelectionChanged(change:Int) {
    if (change != 0)
        FlxG.sound.play(Paths.sound("chains" + FlxG.random.int(1, 4)), 2);

    var name:String = baseFree.songs[baseFree.curSelected].name.toLowerCase();
    var unheard:Bool = (name == "unheard");
    var fevil:Bool = (name == "f-is-for-fevil");

    whiteBg.visible = unheard;
    bgSprite.visible = !unheard && !fevil;
    boatSprite.visible = !unheard && !fevil;

    if (unheard && unheardSound == null) {
        unheardSound = FlxG.sound.play(Paths.music("unheard_fp"), 0.2, true);
    } else if (!unheard && unheardSound != null) {
        unheardSound.stop();
        unheardSound = null;
    }

    // volume musik hanya diubah saat masuk/keluar lagu khusus
    if (FlxG.sound.music != null) {
        if (unheard || fevil) {
            FlxG.sound.music.volume = 0;
            specialMode = true;
        } else if (specialMode) {
            FlxG.sound.music.volume = 1;
            specialMode = false;
        }
    }
}
