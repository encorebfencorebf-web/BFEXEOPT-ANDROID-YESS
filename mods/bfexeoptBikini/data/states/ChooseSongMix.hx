import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import funkin.menus.FreeplayState.FreeplaySonglist;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.group.FlxGroup;

var canSelect:Bool = false;
var unselectedScale:Float = 0.15;
var selectedScale:Float = 0.18;

var coverSprites:Array<FlxSprite> = [];
var curSelected:Int = 1;
var mixTitle:FlxText;
var bgOverlay:FlxSprite;

var songs:Array<Dynamic>;
var mixList:Array<String> = [];
var songData:Dynamic = null;
var signSprite;
var group:FlxSpriteGroup = new FlxSpriteGroup();

function create() {
    if (FlxG.save.data.mixList != null) {
        mixList = FlxG.save.data.mixList;
        songData = FlxG.save.data.songData;
    }

    trace("Mixes loaded: " + mixList);

    // RINGAN: 1x1 pixel hitam diperbesar selebar layar (bukan bitmap 1280x720).
    // BlendMode.MULTIPLY dihapus: hitam di-multiply = hitam biasa, hasilnya sama.
    bgOverlay = new FlxSprite();
    bgOverlay.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
    bgOverlay.scale.set(FlxG.width, FlxG.height);
    bgOverlay.updateHitbox();
    bgOverlay.color = FlxColor.BLACK;
    bgOverlay.scrollFactor.set(0, 0);
    bgOverlay.active = false;
    bgOverlay.alpha = 0;
    FlxTween.tween(bgOverlay, {alpha: 0.7}, 0.3);
    add(bgOverlay);

    signSprite = new FlxSprite(0, 0);
    signSprite.loadGraphic(Paths.image('states/freeplay/sign2'));
    signSprite.scale.set(0.53, 0.53);
    signSprite.updateHitbox();
    signSprite.screenCenter();
    signSprite.y = -2000;
    add(signSprite);

    if (mixList == null || mixList.length == 0) {
        close();
        return;
    }

    mixTitle = new FlxText(0, -FlxG.height * 2, FlxG.width, "SELECT VERSION");
    mixTitle.setFormat(Paths.font("KrabbyPatty.otf"), 60, 0xFFFFFFFF, "center");
    mixTitle.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 3);
    add(mixTitle);
    FlxTween.tween(mixTitle, {y: 130}, 1, {ease: FlxEase.expoOut});

    var spacing:Float = FlxG.width / (mixList.length + 1);

    for (i in 0...mixList.length) {
        var cover = new FlxSprite(spacing * (i + 1), -FlxG.height * 2);
        cover.loadGraphic(Paths.image('menus/covers/' + mixList[i]));
        cover.antialiasing = true;
        cover.scale.set(unselectedScale, unselectedScale);
        cover.updateHitbox();

        var targetY:Float = (FlxG.height / 2) - (cover.height / 2) + 50;
        cover.x -= (cover.width / 2);
        cover.ID = i;
        cover.alpha = 0;

        FlxTween.tween(cover, {y: targetY, alpha: 0.7}, 1, {ease: FlxEase.expoOut});

        coverSprites.push(cover);
        add(cover);
        group.add(cover);
    }

    new FlxTimer().start((mixList.length * 0.1) + 1, function(tmr:FlxTimer) {
        canSelect = true;
        curSelected = -1;
        changeSelection(1);
    });

    songs = FreeplaySonglist.get().songs;
    group.add(mixTitle);
    group.x = -10; // cukup sekali, dulu di-set tiap frame
    FlxTween.tween(signSprite, {y: -190}, 1, {ease: FlxEase.expoOut});
}

// ---------- TOMBOL MOBILE ----------
function postCreate() {
    addDPad("LEFT_RIGHT");
    addButton("A_B");      // A = pilih versi, B = kembali
    addDPadCamera();
    addButtonCamera();
}

function update(elapsed:Float) {
    if (!canSelect) return;

    // controls.* supaya tombol di layar juga terbaca (FlxG.keys hanya keyboard)
    if (controls.LEFT_P) changeSelection(-1);
    if (controls.RIGHT_P) changeSelection(1);

    if (controls.ACCEPT) {
        if (songData != null) {
            canSelect = false;
            if (FlxG.sound.music != null) FlxG.sound.music.stop();
            PlayState.loadSong(mixList[curSelected], songData.difficulties[0]);
            FlxG.switchState(new ModState("StartCredits"));
        }
    } else if (controls.BACK) {
        canSelect = false;
        if (FlxG.sound.music != null) FlxG.sound.music.resume();
        close();
    }
}

function changeSelection(change:Int) {
    curSelected += change;
    if (curSelected < 0) curSelected = mixList.length - 1;
    if (curSelected >= mixList.length) curSelected = 0;

    var selectedMixName:String = Std.string(mixList[curSelected]);

    for (sprite in coverSprites) {
        var dipilih:Bool = sprite.ID == curSelected;
        FlxTween.cancelTweensOf(sprite.scale);
        FlxTween.cancelTweensOf(sprite, ["alpha"]);
        var targetScale:Float = dipilih ? selectedScale : unselectedScale;
        FlxTween.tween(sprite.scale, {x: targetScale, y: targetScale}, 0.5, {ease: FlxEase.expoOut});
        FlxTween.tween(sprite, {alpha: dipilih ? 1.0 : 0.7}, 0.2, {ease: FlxEase.quadOut});
    }

    for (s in songs) {
        if (s.name == selectedMixName) {
            songData = s;
            break;
        }
    }

    mixTitle.text = selectedMixName.toUpperCase().split('-').join(' ');
}
