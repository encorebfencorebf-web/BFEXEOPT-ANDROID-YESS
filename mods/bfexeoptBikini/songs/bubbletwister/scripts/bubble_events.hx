// Script by Chezzar (versi ringan, tanpa shader)
import funkin.backend.utils.WindowUtils;

public var nick:FlxSprite;

var blackOverlay:FlxSprite;
var blackBG:FlxSprite;
var goodbye:FlxSprite;

var gfBaseY:Float = -500;
var floatTime:Float = 0;
var startMoving:Bool = false;
var goodbyeShown:Bool = false;

function create() {
    nick = new FlxSprite();
    nick.loadGraphic(Paths.image('logos/nick'));
    nick.scale.set(0.12, 0.12);
    nick.updateHitbox();
    nick.alpha = 0.8;
    nick.scrollFactor.set(0, 0);
    nick.active = false;
    nick.cameras = [camHUD];
    nick.x = FlxG.width - nick.width - 30;
    nick.y = FlxG.height - nick.height - 30;
    add(nick);
}

// Kotak hitam ringan: 1 pixel diperbesar
function kotakHitam(x:Float, y:Float, w:Float, h:Float):FlxSprite {
    var s = new FlxSprite(x, y);
    s.makeGraphic(1, 1, FlxColor.BLACK);
    s.scale.set(w, h);
    s.updateHitbox();
    s.scrollFactor.set(0, 0);
    s.active = false;
    return s;
}

// Pengganti whiteShader TANPA shader:
// warna asli dikali 0 lalu ditambah 255 = siluet putih, alpha tetap.
function jadiPutih(s:FlxSprite) {
    if (s != null) s.setColorTransform(0, 0, 0, 1, 255, 255, 255, 0);
}

function warnaNormal(s:FlxSprite) {
    if (s != null) s.setColorTransform(1, 1, 1, 1, 0, 0, 0, 0);
}

function postCreate() {
    gf.visible = false;
    WindowUtils.winTitle = window.title = "SUBARU COME BACK";

    blackOverlay = kotakHitam(0, 0, FlxG.width, FlxG.height);
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    // Gambar goodbye dimuat di AWAL (tersembunyi), tidak lagi di step 3000.
    // Kalau step 3000 terlewat, dulu goodbye tidak pernah dibuat -> tidak muncul.
    if (!Assets.exists(Paths.image('goodbye')))
        trace("PERINGATAN: gambar 'images/goodbye.png' tidak ditemukan!");

    goodbye = new FlxSprite();
    goodbye.loadGraphic(Paths.image('goodbye'));
    goodbye.scale.set(0.67, 0.67);
    goodbye.updateHitbox();
    goodbye.scrollFactor.set(0, 0);
    goodbye.active = false;
    goodbye.cameras = [camHUD];
    goodbye.screenCenter();
    goodbye.visible = false;
    add(goodbye); // ditambah setelah blackOverlay -> selalu di atasnya
}

function onSongStart() {
    FlxTween.tween(blackOverlay, {alpha: 0}, 2, {
        onComplete: function(twn:FlxTween) {
            blackOverlay.visible = false; // dipakai lagi di step 3036
        }
    });
}

function onSongEnd() {
    WindowUtils.winTitle = window.title = "BIKINI HORRORS";
}

function update(elapsed:Float) {
    if (!startMoving) return;

    floatTime += elapsed;
    gf.y = gfBaseY + Math.sin(floatTime * 3.14159265) * 20;
}

function stepHit(step:Int) {
    // Pakai ">=" + penanda, bukan "case 3036" persis.
    // Kalau step 3036 terlewat karena lag, goodbye tetap muncul.
    if (step >= 3036 && !goodbyeShown) {
        goodbyeShown = true;
        startMoving = false;
        FlxTween.cancelTweensOf(blackOverlay);
        blackOverlay.alpha = 1;
        blackOverlay.visible = true;
        goodbye.visible = true;
        return;
    }

    switch (step) {
        case 1112:
            blackBG = kotakHitam(-FlxG.width, -FlxG.height, FlxG.width * 3, FlxG.height * 3);
            blackBG.cameras = [camGame];

            var idx = members.indexOf(dad);
            if (idx > -1) insert(idx, blackBG);
            else add(blackBG);

            // Dulu: CustomShader("whiteShader") -> compile shader = lag spike
            jadiPutih(boyfriend);
            jadiPutih(dad);
            jadiPutih(gf);

            gf.y = -1000;
            FlxTween.tween(gf, {y: -500}, 18);

        case 1304:
            FlxTween.cancelTweensOf(gf);
            gfBaseY = -500;

            if (blackBG != null) {
                remove(blackBG, true);
                blackBG.destroy();
                blackBG = null;
            }

            warnaNormal(boyfriend);
            warnaNormal(dad);
            warnaNormal(gf);

            startMoving = true;
    }
}
