import flixel.math.FlxRect;
import flixel.math.FlxMath;

var customHUDCamera:FlxCamera;

var customBar:FlxSprite;
var customFill:FlxSprite;
var customBG:FlxSprite;
var customBarUlti:FlxSprite;

var ulti:FlxSprite;
var ultiFill:FlxSprite;
var ultiBG:FlxSprite;
var fire:FlxSprite;

var ultiProgress:Float = 0.0;
var ultiDuration:Float = 396;
public var isTimerLocked:Bool = false;

var hudAlive:Bool = true;
var lastPercent:Float = -1;
var lastUlti:Float = -1;

// buat sprite HUD: gambar, kamera, skala, posisi
function makeHud(x:Float, y:Float, path:String) {
    var s = new FlxSprite(x, y);
    s.loadGraphic(Paths.image(path));
    s.cameras = [customHUDCamera];
    s.scale.set(0.85, 0.85);
    s.updateHitbox();
    add(s);
    return s;
}

function postCreate() {
    customHUDCamera = new FlxCamera();
    customHUDCamera.bgColor = 0x00000000;
    customHUDCamera.zoom = camHUD.zoom;
    FlxG.cameras.add(customHUDCamera, false);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;

    scoreTxt.cameras = [customHUDCamera];
    missesTxt.cameras = [customHUDCamera];
    accuracyTxt.cameras = [customHUDCamera];

    fire = new FlxSprite(7, -110);
    fire.frames = Paths.getSparrowAtlas('game/healthbar/tot/fire');
    fire.animation.addByPrefix('idle', 'idle', 24, true);
    fire.cameras = [customHUDCamera];
    fire.scale.set(0.85, 0.85);
    fire.updateHitbox();
    fire.animation.play('idle');
    add(fire);

    customBG = makeHud(70, 20, "game/healthbar/tot/healthBarFondo");
    customFill = makeHud(238, 95, "game/healthbar/tot/healthBarFill");
    customBar = makeHud(70, 20, "game/healthbar/tot/healthBar");

    ultiBG = makeHud(290, 155, "game/healthbar/ulti/ultiFondo");
    ultiFill = makeHud(292, 156, "game/healthbar/ulti/ultiFill");
    ulti = makeHud(290, 155, "game/healthbar/ulti/ulti");

    customBarUlti = makeHud(70, 20, "game/healthbar/tot/healthBarUlti");

    // semua disembunyikan dulu, dimunculkan lewat showHUD
    for (s in [fire, customBG, customFill, customBar, ultiBG, ultiFill, ulti, customBarUlti, scoreTxt, missesTxt, accuracyTxt])
        s.alpha = 0;
}

function update(elapsed) {
    if (!hudAlive) return;

    // clipRect hanya dibuat ulang kalau nilainya berubah
    var percent:Float = FlxMath.bound(health / maxHealth, 0, 1);
    if (percent != lastPercent) {
        lastPercent = percent;
        customFill.clipRect = new FlxRect(0, 0, customFill.frameWidth * percent, customFill.frameHeight);
    }

    if (ultiProgress < 1.0 && isTimerLocked)
        ultiProgress = FlxMath.bound(ultiProgress + elapsed / ultiDuration, 0, 1);

    if (ultiProgress != lastUlti) {
        lastUlti = ultiProgress;
        ultiFill.clipRect = new FlxRect(0, 0, ultiFill.frameWidth * ultiProgress, ultiFill.frameHeight);
    }

    if (ultiProgress == 1.0) {
        customBar.alpha = 0;
        customBarUlti.alpha = 1;
        fire.alpha = 1;
    }
}

function stepHit(step:Int) {
    if (curStep == 504 || curStep == 4560)
        showHUD(0.7);

    if (curStep == 5392) {
        hudAlive = false; // hentikan update sebelum sprite dihancurkan

        for (s in [customBar, customFill, customBG, ulti, ultiFill, ultiBG, fire, customBarUlti]) {
            remove(s);
            s.destroy();
        }

        scoreTxt.alpha = 0;
        missesTxt.alpha = 0;
        accuracyTxt.alpha = 0;
    }
}

function showHUD(duration:Float) {
    var ease = FlxEase.quadInOut;

    for (s in [scoreTxt, accuracyTxt, missesTxt, customBar, customFill, customBG, ultiBG, ultiFill, ulti])
        FlxTween.tween(s, {alpha: 1}, duration, {ease: ease});

    for (group in [playerStrums, cpuStrums])
        for (strum in group.members)
            if (strum != null)
                FlxTween.tween(strum, {alpha: 1}, duration, {ease: ease});

    for (strumLine in strumLines)
        for (note in strumLine.notes)
            FlxTween.tween(note, {alpha: 1}, duration, {ease: ease});
}
