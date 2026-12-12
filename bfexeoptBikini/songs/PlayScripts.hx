// Thanks Nex for msot of this script :3 - Chezzar  (versi ringan)
import flixel.math.FlxRect;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.ui.FlxBar.FlxBarFillDirection;
import flixel.ui.FlxBar;
import flixel.util.FlxAxes;
import funkin.game.HealthIcon;
import flixel.FlxSprite;
import funkin.game.PlayState;
import funkin.savedata.FunkinSave;

public var sonicMode:Bool = false;

// true  = teks skor digambar langsung di ukuran kecil (ringan)
// false = cara lama: digambar besar (75/90) lalu diperkecil 0.2x (berat, sedikit lebih halus)
var teksRingan:Bool = true;

static var healthColors = [0xFF000000, 0xFF000000];
var newBar:FlxSprite;
var _barRect:FlxRect = new FlxRect();

var xPos = 390;

public var cinematicTOP:FlxSprite;
public var cinematicLOWER:FlxSprite;

public var timeBar:FlxBar;
public var timePassedTxt:FunkinText;
public var totalTimeTxt:FunkinText;

public var angle:Float = 0;

public var rankTxt:FunkinText;

public var camMoveOffset:Float = 15;
public var camAngleOffset:Float = .3;

var stopPlayTweens:Bool = false;
var sudahGameOver:Bool = false;

// Kolam (pool) untuk rating & teks ms di sonicMode: dipakai ulang, bukan dibuat baru tiap note
var ratingPool:Array<FlxSprite> = [];
var msPool:Array<FunkinText> = [];

function onEvent(eventEvent)
{
    if (sonicMode) return;

    if (eventEvent.event.name == "Stop Play Tweens")
        stopPlayTweens = eventEvent.event.params[0];
}

// Tidak diubah dari aslinya (catatan: timeString & timeStringHelper tidak didefinisikan di script ini)
public function clockFormat(milliseconds:Float):String {
    if (sonicMode) return;
    return timeString += timeStringHelper;
}

function create() {
    Note.swagWidth = 112;
    PauseSubState.script = "data/states/pauseMenu.hx";
}

function postCreate() {
    if (sonicMode) return;
    minDigitDisplay = -1;

    healthBar.visible = true;
    healthBarBG.antialiasing = true;
    doIconBop = true;

    comboGroup.setPosition(FlxG.width / 2 - 57, 120);

    for (txt in [accuracyTxt, missesTxt, scoreTxt, timePassedTxt, totalTimeTxt]) {
        if (txt == null) continue;

        var besar:Int = txt == totalTimeTxt ? 90 : 75;

        if (teksRingan) {
            // Hasil ukuran di layar sama (75 x 0.2 = 15), tapi bitmap-nya 25x lebih kecil
            // dan jauh lebih cepat digambar ulang tiap skor berubah.
            txt.setFormat(Paths.font("KrabbyPatty.otf"), Std.int(besar * 0.2), 0xFFFFFF, txt == timePassedTxt);
            txt.borderStyle = FlxTextBorderStyle.OUTLINE;
            txt.borderColor = FlxColor.BLACK;
            txt.borderSize = 1.4;
            txt.antialiasing = true;
            txt.fieldWidth *= 0.4; // = 2 x 0.2, supaya posisi sama seperti dulu
        } else {
            txt.setFormat(Paths.font("KrabbyPatty.otf"), besar, 0xFFFFFF, txt == timePassedTxt);
            txt.borderStyle = FlxTextBorderStyle.OUTLINE;
            txt.borderColor = FlxColor.BLACK;
            txt.borderSize = 7;
            txt.scale.set(0.2, 0.2);
            txt.antialiasing = true;
            txt.fieldWidth *= 2;
        }
        txt.updateHitbox();

        txt.x = xPos;
        xPos += txt.width + 10;
        add(txt);
    }
}

function onCameraMove(event) {
    if (sonicMode) return;
    if (event.strumLine?.characters[0] != null && !stopPlayTweens) {
        var suffix = event.strumLine.animSuffix;
        switch (event.strumLine.characters[0].animation.name) {
            case "singLEFT" + suffix: event.position.x -= camMoveOffset; angle = -camAngleOffset;
            case "singDOWN" + suffix: event.position.y += camMoveOffset; angle = -camAngleOffset / 2;
            case "singUP" + suffix: event.position.y -= camMoveOffset; angle = camAngleOffset / 2;
            case "singRIGHT" + suffix: event.position.x += camMoveOffset; angle = camAngleOffset;
            default: angle = 0;
        }
    }
}

function onNoteHit(event) {
    if (sonicMode) return;
    event.ratingScale = 0.5;
}

function onPlayerHit(event)
{
    if (!sonicMode) return;

    var name:String = switch (event.rating) {
        case "good": "good";
        case "bad": "bad";
        case "shit": "shit";
        default: "sick";
    };

    spawnSonicRating(name, FlxG.width * 0.4, FlxG.height * 0.35);
}

// Ambil teks ms dari kolam; buat baru hanya kalau semua sedang dipakai
function ambilMsText():FunkinText {
    for (t in msPool) if (!t.exists) { t.revive(); return t; }

    var t = new FunkinText(0, 0, 0, "");
    t.setFormat(Paths.font("Camera.ttf"), 30, 0x00FFFF, true);
    t.borderStyle = FlxTextBorderStyle.OUTLINE;
    t.borderColor = FlxColor.BLACK;
    t.borderSize = 0.5;
    t.antialiasing = true;
    t.scrollFactor.set(0, 0);
    t.cameras = [camGame];
    add(t);
    msPool.push(t);
    return t;
}

function spawnHitMsText(x:Float, y:Float)
{
    // Batas Int maksimal ~2,1 miliar; angka 9999999999999 yang lama bisa error/overflow
    var txt = ambilMsText();
    txt.text = FlxG.random.int(-100000, 999999999) + "ms";
    txt.setPosition(x, y);
    txt.alpha = 1;

    FlxTween.cancelTweensOf(txt);
    FlxTween.tween(txt, {y: y - 40, alpha: 0}, 0.6, {
        ease: FlxEase.quadOut,
        onComplete: (_) -> txt.kill() // kill = siap dipakai ulang (dulu destroy tanpa remove)
    });
}

function ambilRating():FlxSprite {
    for (s in ratingPool) if (!s.exists) { s.revive(); return s; }

    var s = new FlxSprite();
    s.cameras = [camGame];
    s.antialiasing = true;
    s.scale.set(0.8, 0.8);
    add(s);
    ratingPool.push(s);
    return s;
}

function spawnSonicRating(name:String, x:Float, y:Float)
{
    var spr = ambilRating();
    spr.loadGraphic(Paths.image("game/score/kade_" + name)); // dari cache, tidak memuat ulang
    spr.setPosition(x + 800, y - 50);
    spr.velocity.set(FlxG.random.float(-20, 20), -60);
    spr.acceleration.y = 200;
    spr.alpha = 1;

    FlxTween.cancelTweensOf(spr);
    FlxTween.tween(spr, {alpha: 0}, 0.4, {
        startDelay: 0.3,
        onComplete: (_) -> spr.kill()
    });

    spawnHitMsText(spr.x - 700, spr.y + 60);
}

// Fungsi dibuat sekali, bukan closure baru setiap frame
function sembunyikan(spr) {
    if (spr.visible) spr.visible = false;
}

function aturCombo(spr) {
    if (spr.camera != camHUD) spr.camera = camHUD;
    if (spr.acceleration.y == 0) return;

    spr.acceleration.y = 0;
    spr.velocity.set(0, 0);

    FlxTween.cancelTweensOf(spr);

    var s1:Float = spr.scale.x * FlxG.random.float(0.7, 0.9);
    FlxTween.tween(spr, {'scale.x': s1, 'scale.y': s1}, FlxG.random.float(.075, .125), {ease: FlxEase.circInOut, onComplete: (_) -> {
        var s2:Float = spr.scale.x * .4;
        FlxTween.tween(spr, {'scale.x': s2, 'scale.y': s2, alpha: 0}, .355, {ease: FlxEase.circInOut, onComplete: (_) -> spr.kill()});
    }});
}

function postUpdate() {
    if (sonicMode) {
        comboGroup.forEachAlive(sembunyikan);
        return;
    }

    comboGroup.forEachAlive(aturCombo);

    if (!stopPlayTweens)
        camGame.angle = CoolUtil.fpsLerp(camGame.angle, angle, 1 / 10);

    // Dulu gameOver() dipanggil terus setiap frame setelah gagal
    if (sudahGameOver) return;

    if ((FlxG.save.data.fc == true && PlayState.instance.misses > 0)
        || (FlxG.save.data.pm == true && PlayState.instance.accuracy >= 0 && PlayState.instance.accuracy < 1.0)) {
        sudahGameOver = true;
        gameOver();
    }
}

override function onSongEnd()
{
    if (FlxG.save.data.clearedSongs == null)
    {
        FlxG.save.data.clearedSongs = [
            "guater-game",
            "f-is-for-fevil",
            "sunderwater",
            "catch-and-fish",
            "bubbletwister"
        ];
    }

    var currentSongName:String = PlayState.SONG.meta.name.toLowerCase();

    if (!FlxG.save.data.clearedSongs.contains(currentSongName))
    {
        FlxG.save.data.clearedSongs.push(currentSongName);
        FlxG.save.flush();
    }
}

// Used to set score in songs that end in a custom state :sob:
public function saveSongScore():Void
{
    if (PlayState.SONG == null || PlayState.SONG.meta == null) {
        trace("Somehow no song data was found to save. How.");
        return;
    }

    var scoreData = {
        score: PlayState.instance.songScore,
        accuracy: PlayState.instance.accuracy,
        misses: PlayState.instance.misses,
        hits: PlayState.instance.hits,
        date: Date.now().toString()
    };

    if (FlxG.save.data.clearedSongs == null) FlxG.save.data.clearedSongs = [];

    var currentSongName:String = PlayState.SONG.meta.name.toLowerCase();
    if (!FlxG.save.data.clearedSongs.contains(currentSongName))
    {
        FlxG.save.data.clearedSongs.push(currentSongName);
        FlxG.save.flush();
    }

    FunkinSave.setSongHighscore(PlayState.SONG.meta.name, PlayState.difficulty, PlayState.variation, scoreData);
    FunkinSave.flush();
}

function destroy() {
    ratingPool = [];
    msPool = [];
}
