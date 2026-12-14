import openfl.filters.ShaderFilter;
import openfl.display.BlendMode;

var dadBaseY:Float = 0;
var dadBaseX:Float = 0;
var bfBaseY:Float = 0;
var bfBaseX:Float = 0;
var dadSineTime:Float = 2;
var dadSineAmount:Float = 60;
var dadSineSpeed:Float = 4;
var bobFly:Bool = false;
var bfFly:Bool = false;
var camAngle:Float = 0;
var targetAngle:Float = 0;

var blackOverlay;
var panelCam = new FlxCamera();
var freezeCam:Bool = false;

var spaceSpeed = 5000;
var spaceLayers = [];
var spaceLoopOffset:Float = -2000;

// ===== transition (PNG "trans"): aset sudah diperkecil ke 40% =====
// Scale TIDAK diubah di script (atur di stage). Scale berporos di tengah gambar,
// jadi Y harus digeser ke bawah setengah selisih tinggi frame supaya posisi tampilnya sama seperti aset asli.
var transResize:Float = 0.4;
var transYFix:Float = 0;
var transStartY:Float = -2000;   // posisi awal asli
var transEndY:Float = 1000;      // posisi akhir asli

// ===== kualitas otomatis untuk bagian luar angkasa (HP spek rendah) =====
// Kalau FPS rata-rata turun di bawah target, layer yang paling tidak penting dimatikan satu per satu.
// Hanya turun, tidak pernah naik lagi (supaya tidak kedap-kedip). Matikan dengan autoQuality = false.
var autoQuality:Bool = true;
var qualityTargetFps:Float = 80;
var qualityLevel:Int = 0;
var fpsTimer:Float = 0;
var fpsFrames:Int = 0;
var lowFpsStreak:Int = 0;

// [OPT] kelompok objek dibuat sekali di postCreate, lalu dipakai ulang
var panelObjs = [];
var hudObjs = [];
var spaceObjs = [];
var shineObjs = [];
var hideObjs = [];

var gfPrevx:Float;
var gfPrevy:Float;

function postCreate() {
    /* [dihapus] */
    /* [dihapus] */
    dadBaseY = dad.y;
    dadBaseX = dad.x;
    bfBaseY = boyfriend.y - 240;
    bfBaseX = boyfriend.x;
    FlxG.cameras.remove(camHUD, false);
    FlxG.cameras.add(panelCam, false);
    FlxG.cameras.add(camHUD, false);
    panelCam.zoom = 0.9;
    panelCam.bgColor = FlxColor.TRANSPARENT;

    // "white" di XML sudah berupa <box> (1x1 yang diperbesar), jadi tidak perlu diubah lagi
    white.screenCenter();
    /* [dihapus] */

    // [OPT] 1x1 lalu diperbesar sampai menutup layar
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    panelObjs = [introPanel, keepupPanel, laughPanel, bobTransform, bfTransform, tartarSauce, white];
    for (i in 0...panelObjs.length)
        panelObjs[i].cameras = [panelCam];

    hudObjs = [strumLines, healthBar, healthBarBG, iconP1, iconP2, scoreTxt, missesTxt, accuracyTxt];

    spaceObjs = [
        spaceBg1, spaceBg2,
        stars1, stars2, stars3, stars4, stars5, stars6,
        stars7, stars8, stars9, stars10, stars11, stars12,
        galaxy1, galaxy2, galaxy3, galaxy4
    ];
    shineObjs = [shine1, shine2];
    hideObjs = [emerald, cave, floor, patrisio, foreground, boyfriend];

    // [OPT] sprite latar yang tidak beranimasi tidak perlu di-update tiap frame (posisi digerakkan manual oleh script)
    freezeStatic(spaceObjs);
    freezeStatic(shineObjs);
    freezeStatic([emerald, cave, floor, patrisio, foreground]);

    // transition: koreksi posisi Y karena aset diperkecil
    transYFix = (transition.frameHeight / transResize - transition.frameHeight) / 2;

    // index layer: 0 = bg, 1-2 = bintang kecepatan 0.1 (kolom kiri/kanan), 3-4 = 0.15, 5-6 = 0.2, 7-8 = galaksi, 9 = shine
    spaceLayers = [
        { sprites: [spaceBg1, spaceBg2], height: 0, speedFactor: 0.5, enabled: true },
        { sprites: [stars1, stars4], height: 0, speedFactor: 0.1, enabled: true },
        { sprites: [stars7, stars10], height: 0, speedFactor: 0.1, enabled: true },
        { sprites: [stars2, stars5], height: 0, speedFactor: 0.15, enabled: true },
        { sprites: [stars8, stars11], height: 0, speedFactor: 0.15, enabled: true },
        { sprites: [stars3, stars6], height: 0, speedFactor: 0.2, enabled: true },
        { sprites: [stars9, stars12], height: 0, speedFactor: 0.2, enabled: true },
        { sprites: [galaxy1, galaxy3], height: 0, speedFactor: 0.25, enabled: true },
        { sprites: [galaxy2, galaxy4], height: 0, speedFactor: 0.3, enabled: true },
        { sprites: [shine1, shine2], height: 0, speedFactor: 0.4, enabled: true }
    ];

    for (layer in spaceLayers) {

        layer.height = getHeight(layer.sprites[0]);

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].y = layer.sprites[0].y + layer.height * i;
        }
    }
}

// ===== HELPER =====
function setAlphaAll(list, a:Float) {
    for (i in 0...list.length)
        list[i].alpha = a;
}

function hudVisibility(val:Bool) {
    for (i in 0...hudObjs.length)
        hudObjs[i].visible = val;
}

// sprite tanpa animasi: matikan update per frame
function freezeStatic(list) {
    for (i in 0...list.length) {
        var s = list[i];
        if (s.animation == null || s.animation.curAnim == null) {
            s.active = false;
            s.moves = false;
        }
    }
}

// efek panel: layar putih/komik keluar ke bawah (dipakai berulang)
function panelExit(time:Float) {
    FlxTween.tween(panelCam, { alpha: 0 }, 0.3);
    FlxTween.tween(panelCam.scroll, { y: 500 }, time, {ease: FlxEase.quadIn});
}

// [OPT] kamera panel hanya dirender saat ada panel yang benar-benar terlihat
// (sebelumnya kamera ekstra ini dirender penuh tiap frame, termasuk sepanjang bagian luar angkasa)
function updatePanelCam() {
    var need:Bool = panelCam.alpha > 0 && (
        introPanel.alpha > 0 || keepupPanel.alpha > 0 || laughPanel.alpha > 0 ||
        bobTransform.alpha > 0 || bfTransform.alpha > 0 || tartarSauce.alpha > 0 ||
        white.alpha > 0 || panelCam.bgColor != FlxColor.TRANSPARENT
    );

    if (panelCam.visible != need)
        panelCam.visible = need;
}

function disableLayer(idx:Int) {
    var layer = spaceLayers[idx];
    layer.enabled = false;

    for (i in 0...layer.sprites.length)
        layer.sprites[i].visible = false;
}

function setQuality(level:Int) {
    qualityLevel = level;

    // level 1: matikan efek shine (alpha cuma 0.25, hampir tidak terasa)
    if (level >= 1)
        disableLayer(9);

    // level 2: matikan satu dari tiga lapisan bintang (kecepatan 0.15), kepadatan bintang berkurang sepertiga
    // (kolom kiri dan kanan sama-sama dimatikan, jadi tidak ada sisi layar yang kosong)
    if (level >= 2) {
        disableLayer(3);
        disableLayer(4);
    }
}

function update(elapsed:Float) {
    var cs:Int = curStep;

    updatePanelCam();

    // [OPT] waktu sinus dihitung sekali untuk dad dan bf (sebelumnya bf membeku kalau bobFly mati)
    if (bobFly || bfFly)
        dadSineTime += elapsed * dadSineSpeed;

    if (bobFly && dad.visible) {
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
        dad.x = dadBaseX + Math.cos(dadSineTime / 2) * 1.5 * dadSineAmount;
        dad.angle = Math.cos(dadSineTime / 2) * dadSineAmount / 50;
    }

    if (bfFly) {
        var bt:Float = dadSineTime / 1.2 + Math.PI / 2;
        var bc:Float = Math.cos(bt / 2);
        boyfriend.y = bfBaseY + Math.sin(bt) * (dadSineAmount / 1.2);
        boyfriend.x = bfBaseX + bc * (dadSineAmount / 1.2);
        boyfriend.angle = bc * dadSineAmount / 60;
    }

    // [OPT] lerp tidak bergantung FPS, dan berhenti menghitung begitu sudah sampai target
    if (camAngle != targetAngle) {
        var diff:Float = targetAngle - camAngle;

        if (Math.abs(diff) < 0.01)
            camAngle = targetAngle;
        else
            camAngle += diff * (1 - Math.pow(0.95, elapsed * 60));

        camGame.angle = camAngle;
    }

    // [OPT] layer luar angkasa hanya digerakkan saat memang terlihat
    if (cs >= 1631 && cs < 2712) {
        for (i in 0...spaceLayers.length) {
            if (spaceLayers[i].enabled)
                moveLayerVertical(spaceLayers[i], elapsed);
        }

        // kualitas otomatis: cek FPS rata-rata tiap 1 detik, turun satu level kalau 2 detik berturut-turut di bawah target
        if (autoQuality && qualityLevel < 2) {
            fpsTimer += elapsed;
            fpsFrames++;

            if (fpsTimer >= 1) {
                var fps:Float = fpsFrames / fpsTimer;
                var limit:Float = Math.min(qualityTargetFps, FlxG.drawFramerate * 0.9);

                fpsTimer = 0;
                fpsFrames = 0;

                if (fps < limit)
                    lowFpsStreak++;
                else
                    lowFpsStreak = 0;

                if (lowFpsStreak >= 2) {
                    lowFpsStreak = 0;
                    setQuality(qualityLevel + 1);
                }
            }
        }
    }
}

function stepHit(curStep:Int) {
    // [OPT] satu switch menggantikan puluhan "if (curStep == ...)" yang dicek tiap step
    switch (curStep) {

        case 1:
            camHUD.alpha = 1;
            hudVisibility(false);
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.4, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });
            introPanel.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.8 }, 0.7, {ease: FlxEase.quadOut});
            panelCam.scroll.y = -200;
            FlxTween.tween(panelCam.scroll, { y: -420 }, 0.7, {ease: FlxEase.quadOut});

        case 20:
            FlxTween.tween(panelCam, { zoom: 0.75 }, 0.5, {ease: FlxEase.quadInOut});
            FlxTween.tween(panelCam.scroll, { y: 300 }, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam.scroll, { x: 0 }, 1, {ease: FlxEase.quadInOut});

        case 34:
            FlxTween.tween(panelCam, { zoom: 0.9 }, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam.scroll, { y: 450 }, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam.scroll, { x: 160 }, 1, {ease: FlxEase.expoInOut});

        case 54:
            FlxTween.tween(introPanel, { alpha: 0 }, 0.5);
            FlxTween.tween(panelCam.scroll, { y: 900 }, 0.5, {ease: FlxEase.quadIn});

        case 56:
            camHUD.alpha = 0;
            hudVisibility(true);
            FlxTween.tween(camHUD, { alpha: 1 }, 0.5);

        case 64:
            bobFly = true;

        case 312:
            panelCam.zoom = 0.7;
            FlxTween.tween(camHUD, { alpha: 0 }, 0.2);
            FlxTween.tween(keepupPanel, { alpha: 1 }, 0.3);
            keepupPanel.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.6 }, 1, {ease: FlxEase.expoOut});
            panelCam.scroll.y = -700;
            panelCam.scroll.x = -600;
            FlxTween.tween(panelCam.scroll, { y: -120 }, 1, {ease: FlxEase.expoOut});

        case 328:
            FlxTween.tween(panelCam.scroll, { x: 300 }, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam.scroll, { y: 200 }, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam, { zoom: 0.5 }, 1, {ease: FlxEase.expoInOut});

        //BFEXEOPT
        case 339:
            FlxTween.tween(panelCam.scroll, { y: 1900 }, 1, {ease: FlxEase.expoInOut});

        case 344:
            FlxTween.tween(camHUD, { alpha: 1 }, 0.3);
            FlxTween.tween(keepupPanel, { alpha: 0 }, 0.3);

        case 686:
            white.alpha = 1;
            panelCam.alpha = 0;
            panelCam.zoom = 0.6;
            FlxTween.tween(panelCam, { alpha: 1 }, 0.3);
            laughPanel.alpha = 1;
            laughPanel.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.3 }, 1, {ease: FlxEase.expoOut});
            panelCam.scroll.y = -400;
            panelCam.scroll.x = -65;
            FlxTween.tween(panelCam.scroll, { y: 0 }, 1, {ease: FlxEase.expoOut});

        case 703:
            white.alpha = 1;
            laughPanel.alpha = 1;
            panelExit(0.5);

        case 720:
            panelCam.bgColor = FlxColor.TRANSPARENT;
            white.alpha = 0;
            panelCam.alpha = 1;
            laughPanel.alpha = 0;

        case 992:
            targetAngle = 10;

        case 1056:
            targetAngle = -10;

        case 1088:
            targetAngle = 0;

        case 1156:
            panelCam.zoom = 0.8;
            FlxTween.tween(bobTransform, { alpha: 1 }, 0.3);
            bobTransform.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.9 }, 0.5, {ease: FlxEase.expoOut});
            panelCam.scroll.y = 0;
            panelCam.scroll.x = -310;
            FlxTween.tween(panelCam.scroll, { y: -115 }, 1, {ease: FlxEase.expoOut});
            dadBaseX -= 200;

        case 1170:
            FlxTween.tween(panelCam.scroll, { x: 290 }, 1, {ease: FlxEase.expoInOut});

        case 1178:
            panelCam.bgColor = FlxColor.WHITE;
            panelCam.shake(0.02, 0.3);
            FlxTween.tween(panelCam, { zoom: 0.8 }, 0.5, {ease: FlxEase.backOut});

        case 1184:
            panelExit(0.5);

        case 1192:
            bobTransform.alpha = 0;
            panelCam.bgColor = FlxColor.TRANSPARENT;
            panelCam.alpha = 1;

        case 1296:
            white.alpha = 1;
            panelCam.alpha = 0;
            panelCam.bgColor = FlxColor.WHITE;
            bfTransform.alpha = 1;
            panelCam.zoom = 0.9;
            FlxTween.tween(panelCam, { alpha: 1 }, 0.2);
            bfTransform.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.8 }, 0.5, {ease: FlxEase.expoOut});
            panelCam.scroll.y = 200;
            panelCam.scroll.x = -350;
            FlxTween.tween(panelCam.scroll, { y: 30 }, 1, {ease: FlxEase.expoOut});

        case 1300:
            gf.y += -200;
            FlxTween.tween(panelCam.scroll, { x: 100 }, 0.6, {ease: FlxEase.expoInOut});
            FlxTween.tween(panelCam, { zoom: 0.9 }, 0.6, {ease: FlxEase.expoInOut});

        case 1308:
            panelCam.shake(0.01, 0.7);

        case 1314:
            bfFly = true;
            panelExit(0.5);

        case 1320:
            panelCam.bgColor = FlxColor.TRANSPARENT;
            bfTransform.alpha = 0;
            panelCam.alpha = 1;
            white.alpha = 0;

        case 1349:
            white.alpha = 1;
            panelCam.alpha = 0;
            panelCam.bgColor = FlxColor.WHITE;
            tartarSauce.alpha = 1;
            panelCam.zoom = 0.9;
            FlxTween.tween(panelCam, { alpha: 1 }, 0.2);
            tartarSauce.screenCenter();
            FlxTween.tween(panelCam, { zoom: 0.85 }, 1, {ease: FlxEase.expoOut});
            panelCam.scroll.y = 300;
            panelCam.scroll.x = 0;
            FlxTween.tween(panelCam.scroll, { y: -50 }, 1, {ease: FlxEase.expoOut});

        case 1368:
            panelExit(0.5);

        case 1378:
            panelCam.bgColor = FlxColor.TRANSPARENT;
            tartarSauce.alpha = 0;
            panelCam.alpha = 1;
            white.alpha = 0;

        case 1384:
            dadSineSpeed = 6;
            dadSineAmount = 150;

        case 1622:
            // posisi Y sudah dikoreksi transYFix (aset trans diperkecil 40%)
            transition.alpha = 1;
            transition.y = transStartY + transYFix;
            FlxTween.tween(transition, { y: transEndY + transYFix }, 1.5, {ease: FlxEase.quadInOut});
            FlxTween.num(dadBaseY, -1200, 0.7, {ease: FlxEase.backIn}, function(v:Float) { dadBaseY = v; });
            FlxTween.num(bfBaseY, -900, 0.7, {ease: FlxEase.backIn}, function(v:Float) { bfBaseY = v; });

        case 1631:
            setAlphaAll(spaceObjs, 1);
            setAlphaAll(shineObjs, 0.25);
            foreground.alpha = 0;
            luno.alpha = 1;
            gf.y = -1350;
            gf.x -= 200;

            // mulai hitung FPS dari nol (hitch saat pergantian bagian tidak dihitung)
            fpsTimer = 0;
            fpsFrames = 0;
            lowFpsStreak = 0;

        case 1857:
            FlxTween.tween(luno, { y: 1000 }, 2);

        case 1878:
            gf.x += 200;
            FlxTween.tween(camGame, { zoom: 2.5 }, 0.8, {
                ease: FlxEase.expoIn,
                onComplete: function(twn:FlxTween) {
                    FlxTween.tween(camGame, { zoom: 0.6 }, 0.7, {ease: FlxEase.expoOut});
                }
            });

        case 1888:
            targetAngle = 0;
            bfFly = false;
            dad.visible = false;
            boyfriend.x = 0;
            boyfriend.y = 0;
            freezeCam = true;
            gfPrevx = gf.x;
            gfPrevy = gf.y;
            gf.y = -160;
            gf.x = -350;

        case 2144:
            bfFly = true;
            dad.visible = true;
            freezeCam = false;
            gf.y = gfPrevy;
            gf.x = gfPrevx;

        case 2272:   // 2144 + 128
            targetAngle = 10;

        case 2336:   // 2208 + 128
            targetAngle = -10;

        case 2368:   // 2240 + 128
            targetAngle = 0;

        case 2400:   // 2272 + 128
            dadSineSpeed = 5;
            dadSineAmount = 50;

        case 2712:   // 2584 + 128
            bobFly = false;
            setAlphaAll(hideObjs, 0);
            setAlphaAll(spaceObjs, 0);
            setAlphaAll(shineObjs, 0);
            luno.alpha = 0;
    }
}

//Codego epspacio

function getHeight(spr) {
    return spr.frameHeight * spr.scale.y;
}

// [OPT] satu loop (dulu dua + iterator), nilai konstan dihitung sekali per layer
function moveLayerVertical(layer, elapsed:Float) {
    var sprites = layer.sprites;
    var n:Int = sprites.length;
    var h:Float = layer.height;
    var speed:Float = spaceSpeed * layer.speedFactor;
    var dy:Float = speed * elapsed;
    var wrap:Float = h * n;
    var lowLimit:Float = -2 * h - spaceLoopOffset;
    var highLimit:Float = FlxG.height + h + spaceLoopOffset;

    for (i in 0...n) {
        var spr = sprites[i];
        spr.y += dy;

        if (speed < 0) {
            if (spr.y < lowLimit)
                spr.y += wrap;
        } else if (spr.y > highLimit) {
            spr.y -= wrap;
        }
    }
}

function setSpaceSpeed(value, time) {
    value = Std.parseFloat(value);
    time = Std.parseFloat(time);

    // [FIX] sebelumnya FlxTween.quadOut (tidak ada), seharusnya FlxEase.quadOut
    FlxTween.num(spaceSpeed, value, time, { ease: FlxEase.quadOut }, function(v:Float) {
        spaceSpeed = v;
    });
}
