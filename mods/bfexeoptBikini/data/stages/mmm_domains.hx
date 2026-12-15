import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

// true = animasi melayang background aktif, false = mati (paling ringan)
var BG_TWEENS:Bool = true;

// true = sprite "white" diganti jadi gambar 1x1 lalu di-scale (RAM hampir 0)
// kalau "white" ternyata bukan warna putih polos, ubah jadi false
var SOLID_WHITE:Bool = true;

var blackOverlay:FlxSprite;
var gfStartY:Float;
var gfStart2Y:Float;
var gfBounceTween:FlxTween = null;
var canFade:Bool = true;

// fade BF tanpa membuat tween baru di setiap note
var bfFading:Bool = false;

// Ubah sprite warna polos jadi 1x1 piksel, ukuran & posisi tampilan tetap sama.
function toSolid(spr:FlxSprite, color:Int) {
    if (spr == null) return;
    var w:Float = spr.frameWidth * spr.scale.x;
    var h:Float = spr.frameHeight * spr.scale.y;
    var cx:Float = spr.x - spr.offset.x + spr.origin.x;
    var cy:Float = spr.y - spr.offset.y + spr.origin.y;

    spr.makeGraphic(1, 1, color);
    spr.antialiasing = false;
    spr.scale.set(w, h);
    spr.updateHitbox();
    spr.setPosition(cx - w / 2, cy - h / 2);
}

function floatY(obj, amount:Float, time:Float) {
    FlxTween.tween(obj, {y: obj.y - amount}, time, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});
}

function postCreate() {
    if (BG_TWEENS) {
        // (aslinya obj1 memakai obj2.y, dipertahankan)
        FlxTween.tween(obj1, {y: obj2.y - 60}, 6, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});
        floatY(obj3, 30, 2);
        floatY(obj4, 50, 4);
        FlxTween.tween(obj8, {x: obj8.x - 50}, 4, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});
    }

    if (SOLID_WHITE) toSolid(white, FlxColor.WHITE);

    // Overlay hitam 1x1 lalu di-scale
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(FlxG.width, FlxG.height);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    gfStartY = gf.y;
    gf.y += 1500;
    gfStart2Y = gf.y;
}

function onPlayerHit(event) {
    if (!canFade) return;
    boyfriend.alpha = 1;
    bfFading = true;
}

function update(elapsed:Float) {
    if (!bfFading) return;
    boyfriend.alpha -= elapsed * 2;      // 1 -> 0 dalam 0.5 detik, sama seperti sebelumnya
    if (boyfriend.alpha <= 0) {
        boyfriend.alpha = 0;
        bfFading = false;
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 911:
            FlxTween.tween(gf, {y: gfStartY}, 2.3, {ease: FlxEase.sineOut});

        case 928:
            if (gfBounceTween == null)
                gfBounceTween = FlxTween.tween(gf, {y: gf.y - 80}, 4, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});

        case 1296:
            FlxTween.tween(gf, {y: gfStart2Y}, 2.3, {ease: FlxEase.sineIn});

        case 1297:
            if (gfBounceTween != null) {
                gfBounceTween.cancel();
                gfBounceTween = null;
            }

        case 1575:
            canFade = false;
            white.alpha = 1;
            obj8.alpha = 0;
            obj9.alpha = 0;
            static_warrior.alpha = 0;

        case 1766:
            canFade = true;
            white.alpha = 0;
            static_warrior.alpha = 1;

        case 1768:
            obj2_dark.alpha = 0;
            obj2.alpha = 1;
            obj1.alpha = 0.9;
            obj8.alpha = 1;
            obj9.alpha = 1;
            obj3.alpha = 1;

        case 2320:
            saveSongScore();
            if (FlxG.save.data.unlockedV2 == false)
                FlxG.switchState(new ModState("AfterMegaMortal"));
    }
}

function onSongStart() {
    if (blackOverlay == null) return;
    FlxTween.tween(blackOverlay, {alpha: 0}, 2, {
        onComplete: function(twn:FlxTween) {
            remove(blackOverlay);
            blackOverlay.destroy();
            blackOverlay = null;
        }
    });
}
