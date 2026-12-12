import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.FlxSprite;

var beatMod:Int = 4;
var blackOverlay:FlxSprite;
var canShake:Bool = true;
var txt:FunkinText;
var origincucaracha:Float;

// ==================================================
//  ATUR POSISI GF DI SINI (angka langsung, bukan hitungan)
//  X: kecil = kiri, besar = kanan
//  Y: kecil (minus besar) = naik, besar = turun
// ==================================================
var GF1_X:Float = 0;       // posisi 1: awal lagu
var GF1_Y:Float = -3200;
var GF2_X:Float = 1043;    // posisi 2: step 544
var GF2_Y:Float = -130;
var GF3_X:Float = 0;       // posisi 3: step 1200 & 1600 (tween)
var GF3_Y:Float = -2660;
var GF3_FROM_BELOW:Float = 800;  // GF mulai dari sekian piksel di bawah posisi 3

var gfDefX:Float;   var gfDefY:Float;     // posisi asli dari stage (tidak dipakai lagi)
var gfStartX:Float; var gfStartY:Float;   // awal lagu & step 1056
var gfMidX:Float;   var gfMidY:Float;     // step 544 - 1056
var gfEndX:Float;   var gfEndY:Float;     // step 1056 ke atas (posisi ketiga)

// offset kamera (hanya Y)
var camOffsetY:Float = 0;
var camBaseY:Float = 0;
var camBaseReady:Bool = false;

var hudTexts:Array<Dynamic> = [];
var PI_DIV:Float = Math.PI;

function create() {
    txt = new FunkinText(10, FlxG.height - 40, 0, "too-slow - Hard | KE 1.5.4");
    txt.setFormat(Paths.font("Camera.ttf"), 15, FlxColor.WHITE, true);
    txt.borderStyle = FlxTextBorderStyle.OUTLINE;
    txt.borderColor = FlxColor.BLACK;
    txt.borderSize = 0.5;
    txt.antialiasing = true;
    txt.scrollFactor.set(0, 0);
    txt.cameras = [camHUD];
    txt.alpha = 0;
    add(txt);
}

function postCreate() {
    // ===== Posisi GF =====
    gfDefX = gf.x;
    gfDefY = gf.y;

    gfStartX = GF1_X;  gfStartY = GF1_Y;
    gfMidX = GF2_X;    gfMidY = GF2_Y;
    gfEndX = GF3_X;    gfEndY = GF3_Y;

    gf.setPosition(gfStartX, gfStartY);   // posisi awal lagu
    trace("GF posisi 1: " + gfStartX + ", " + gfStartY);

    gf.origin.set(gf.width / 2, -600);
    camZooming = true;
    camGame.zoom = 2;
    camOffsetY = 1300;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    hello.cameras = [camHUD];
    hello.screenCenter();

    origincucaracha = cucaracha_bob.x;
    cucaracha_bob.x -= 2000;
    cucaracha_bob.playAnim("walk");

    // HUD text: variabel yang tidak ada di engine dilewati (anti-crash)
    hudTexts = [];
    for (n in ["accuracyTxt", "missesTxt", "scoreTxt", "timePassedTxt", "totalTimeTxt", "rankTxt"]) {
        var t = null;
        try { t = Reflect.getProperty(PlayState.instance, n); } catch (e:Dynamic) {}
        if (t != null) hudTexts.push(t);
    }
}

function onCameraMove(event) {
    camBaseY = event.position.y;
    camBaseReady = true;
    event.position.y += camOffsetY;
}

function update(elapsed:Float) {
    if (camBaseReady) camFollow.y = camBaseY + camOffsetY;

    if (canShake) {
        gf.angle = Math.sin((Conductor.songPosition / Conductor.crochet) * PI_DIV / beatMod) * 3;
    } else if (gf.angle != 0) {
        gf.angle = 0;
    }
}

function onDadHit() {
    if (canShake) camGame.shake(0.005, 0.1);
}

function setBackground(visible:Bool) {
    var a:Float = visible ? 1 : 0;
    pilares.alpha = a;
    bosque.alpha = a;
    suelo.alpha = a;
    roca.alpha = a;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            camZooming = false;
            FlxTween.tween(camGame, {zoom: 0.5}, 8.5, {ease: FlxEase.quadInOut});
            FlxTween.tween(blackOverlay, {alpha: 0}, 4);

        case 68:
            camZooming = true;

        case 132:
            FlxTween.num(camOffsetY, 0, 1.5, {ease: FlxEase.quadInOut}, function(v:Float) {
                camOffsetY = v;
            });
            FlxTween.tween(cucaracha_bob, {x: origincucaracha}, 199, {
                onComplete: function(twn:FlxTween) {
                    cucaracha_bob.playAnim("idle");
                }
            });

        case 140:
            camZooming = true;
            FlxTween.tween(camGame, {zoom: 0.6}, 0.45, {ease: FlxEase.expoIn});

        case 144:
            beatMod = 2;

        case 276:
            animao.alpha = 1;
            FlxTween.tween(animao, {alpha: 0.4}, 0.4, {ease: FlxEase.quadOut});

        case 544:
            animao.alpha = 0;
            setBackground(false);
            too_slow.alpha = 1;
            canShake = false;
            gf.setPosition(gfMidX, gfMidY);   // posisi kedua
            trace("GF posisi 2: " + gf.x + ", " + gf.y);

            txt.alpha = 1;
            if (hudTexts != null)
                for (t in hudTexts) {
                    t.setFormat(Paths.font("Camera.ttf"), t.size, t.color, true);
                    t.borderStyle = FlxTextBorderStyle.OUTLINE;
                    t.borderColor = FlxColor.BLACK;
                    t.borderSize = 1;
                    t.y += 10;
                }

        case 1052:
            hello.alpha = 1;
            txt.alpha = 0;

        case 1056:
            animao.alpha = 0;
            setBackground(true);
            hello.alpha = 0;
            too_slow.alpha = 0;
            canShake = true;
            // GF disiapkan di bawah posisi ketiga, lalu muncul lewat tween di step 1200 / 1600
            FlxTween.cancelTweensOf(gf);
            gf.setPosition(gfEndX, gfEndY + GF3_FROM_BELOW);

        case 1200 | 1600:
            animao.alpha = 1;

        case 1328:
            animao.alpha = 1;
            FlxTween.tween(animao, {alpha: 0.4}, 0.2, {ease: FlxEase.quadOut});
    }
}
