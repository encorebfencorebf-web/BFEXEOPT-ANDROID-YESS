// Script by Chezzar and Meiart
var blackOverlay;
public var nick:FlxSprite;

var fadeStep:Int = 120;   // step saat hitam awal + faker mulai memudar
var fadeTime:Float = 1;   // lama fade (detik)
var fadeStarted:Bool = false;

var dadBaseX:Float = 0;
var dadSineTime:Float = 2;
var dadSineAmount:Float = 60;
var dadSineSpeed:Float = 4;
var maracca:Bool = false;

function create() {
    nick = new FlxSprite();
    nick.loadGraphic(Paths.image('logos/nick'));
    nick.scale.set(0.12, 0.12);
    nick.updateHitbox();
    nick.alpha = 0.8;
    nick.scrollFactor.set(0, 0);
    nick.cameras = [camHUD];
    nick.x = FlxG.width - nick.width - 30;
    nick.y = FlxG.height - nick.height - 30;
    add(nick);
}

function postCreate() {
    blackOverlay = new FlxSprite(-3000, -3000);
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(8000, 8000);   // besar supaya menutupi seluruh stage
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    // tidak pakai camHUD, jadi default ke camGame

    // sisipkan tepat di bawah gf (karakter digambar setelahnya)
    var idx = members.indexOf(gf);
    if (idx < 0) idx = members.indexOf(dad);
    if (idx >= 0) insert(idx, blackOverlay);
    else add(blackOverlay);

    camardo.alpha = 0;
    algas.alpha = 0;
}

function startFade() {
    if (fadeStarted || blackOverlay == null) return;
    fadeStarted = true;

    FlxTween.tween(faker, {alpha: 0}, fadeTime);

    FlxTween.tween(blackOverlay, {alpha: 0}, fadeTime, {
        onComplete: function(twn:FlxTween) {
            remove(blackOverlay);
            blackOverlay.destroy();
            blackOverlay = null;
        }
    });
}

function update(elapsed:Float) {
    if (maracca) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.x = dadBaseX + Math.cos(dadSineTime / 2) * 1.5 * dadSineAmount;
    }
}

function stepHit() {
    if (curStep == fadeStep) startFade();

    if (curStep == 80) dad.scale.x = 1.5;
    if (curStep == 82) dad.scale.x = 2;
    if (curStep == 84) dad.scale.x = 2.5;
    if (curStep == 86) dad.scale.x = 10;
    if (curStep == 87) dad.scale.x = 1;

    if (curStep == 96) {
        FlxTween.tween(camardo, {alpha: 1}, 3.7);
        FlxTween.tween(algas, {alpha: 1}, 3.7);
    }

    if (curStep == 112)
        FlxTween.tween(dad, {y: dad.y - 2500}, 2, {ease: FlxEase.quintIn});

    if (curStep == 128)
        dad.y = 262;

    if (curStep == 320)
        FlxTween.color(dad, 7, FlxColor.WHITE, 0xFF303492);

    if (curStep == 384)
        FlxTween.color(dad, 0.2, 0xFF303492, FlxColor.WHITE);

    if (curStep == 632)
        FlxTween.tween(dad, {x: dad.x - 2000}, 0.15);

    if (curStep == 636)
        FlxTween.tween(dad, {x: dad.x + 2000}, 0.15);

    if (curStep == 896)
        FlxTween.tween(cielo, {alpha: 0}, 3);

    if (curStep == 952) {
        for (o in [fondo3, fondo2, fondo, terreno, camardo, algas, boyfriend, gf])
            FlxTween.tween(o, {alpha: 0}, 0.6);
    }

    if (curStep == 960) {
        // batalkan tween step 952 supaya tidak menimpa alpha = 1
        for (o in [boyfriend, gf, cielo, fondo, fondo2, fondo3, terreno, camardo, algas]) {
            FlxTween.cancelTweensOf(o);
            o.alpha = 1;
        }
        dadBaseX = dad.x;
        maracca = true;
    }

    if (curStep == 1088) {
        dadSineTime = 5;
        dadSineAmount = 960;
        dadSineSpeed = 3;
    }

    if (curStep == 1226) {
        maracca = false;
        dad.x = -87;
    }
}