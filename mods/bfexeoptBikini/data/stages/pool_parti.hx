static var subaru:Character;
static var squid:Character;
static var krabity:Character;

var blackOverlay;
var canShake:Bool;
var verySHAKE:Bool;
/* [dihapus] */
/* [dihapus] */
/* [dihapus] */
var dadSineTime:Float = 2;
var dadSineAmount:Float = 160;
var dadSineSpeed:Float = 2;
var bobFly:Bool = false;
var dadBaseY:Float = 0;
var dadBaseX:Float = 0;
var isDownscroll:Bool = camHUD.downscroll;

var camTween:FlxTween;

var skySpeed = 6000;
var motoSpeed = -5000;
var skyLayers = [];
var motoLayers = [];
var skyLoopOffset:Float = -2000;

// [OPT] kelompok objek dibuat sekali di postCreate, lalu dipakai ulang (tidak membuat array/ulang kode tiap event)
var hudObjs = [];
var phase1Objs = [];
var trioObjs = [];
var floatObjs = [];
var floatTimes = [2.2, 2.1, 1.9, 2, 1.8, 2.1, 2, 2, 1.9];   // urutan sama dengan floatObjs
var riseTimes = [3.1, 3, 2.9, 3.2, 3, 3.2, 3.2, 3.2, 3.2];   // urutan sama dengan floatObjs
var floatTweens = [];
var phase2Objs = [];
var phase2LoopObjs = [];
var skyIslandObjs = [];
var phase3Objs = [];

// ===== josejuanlike: aset sudah diperkecil 2x (40% x 40% = 16%) =====
var joseResize:Float = 0.16;     // ukuran aset sekarang dibanding aslinya (0.4 * 0.4)
var joseBaseScale:Float = 0.8;   // skala asli yang dipakai sebelum aset diperkecil

function postCreate()
{
    camZooming = true;
    canShake = false;

    // [OPT] 1x1 lalu diperbesar sampai menutup layar (sama seperti makeGraphic 1280x720)
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(FlxG.width, FlxG.height);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    // josejuanlike: skala dikali 1/0.16 (0.8 -> 5.0) supaya ukuran tampilnya sama dengan aset asli
    var joseScale:Float = joseBaseScale / joseResize;
    josejuanlike.cameras = [camHUD];
    josejuanlike.scrollFactor.set(0, 0);
    josejuanlike.scale.set(joseScale, joseScale);

    // skala berporos di tengah gambar, jadi X tetap di tengah.
    // Y harus digeser setengah selisih tinggi frame (tinggi asli = tinggi sekarang / 0.16)
    var joseYFix:Float = (josejuanlike.frameHeight / joseResize - josejuanlike.frameHeight) / 2;

    if (isDownscroll) {
        josejuanlike.screenCenter(0x01);
        josejuanlike.y = -580 + joseYFix;
    } 
    else {
        josejuanlike.angle = 0;
        josejuanlike.flipY = false;
        josejuanlike.screenCenter(0x01);
        josejuanlike.y = 180 + joseYFix;
    }

    // kelompok objek
    hudObjs = [healthBar, healthBarBG, iconP1, iconP2, scoreTxt, missesTxt, accuracyTxt];
    phase1Objs = [phase1_0, phase1_1, phase1_2, phase1_4, phase1_5, phase1_6, phase1_7, cartel];
    trioObjs = [kenny, bobTriste, spongebud, spongelord, bros_pl, triste_pl, bud_pl, lord_pl];
    floatObjs = [dvd, doll, ketchup, temu, mermaid, usa, gnomo, crisbobalpoolparty, sanded];
    phase2Objs = [phase2_0, phase2_1, phase2_2];
    phase2LoopObjs = [phase2_01, phase2_02, phase2_11, phase2_12, phase2_21, phase2_22];
    skyIslandObjs = [cielo, isla, plataformas, luz];
    phase3Objs = [
        phase3_0, phase3_01, phase3_1, phase3_11, phase3_2, phase3_21,
        phase3_3, phase3_31, phase3_4, phase3_41, phase3_4_5, phase3_4_51,
        phase3_5, phase3_51, phase3_6, phase3_61, phase3_7, phase3_71, moto
    ];

    gf.visible = false;
    barnacles.alpha = 0;
    Field.alpha = 0;
    Satan.alpha = 0;
    sp_plataforma.alpha = 0;
    sw_plataforma.alpha = 0;

    setAlphaAll(trioObjs, 0);
    setAlphaAll(floatObjs, 0);
    setAlphaAll(skyIslandObjs, 0);

    skyLayers = [
        { sprites: [phase2_01, phase2_02], height: 0, speedFactor: 0.3 },
        { sprites: [phase2_11, phase2_12], height: 0, speedFactor: 0.4 },
        { sprites: [phase2_21, phase2_22], height: 0, speedFactor: 0.5 }
    ];

    motoLayers = [
        { sprites: [phase3_0, phase3_01], width: 0, speedFactor: 0.1, startX: phase3_0.x },
        { sprites: [phase3_1, phase3_11], width: 0, speedFactor: 0.15, startX: phase3_0.x },
        { sprites: [phase3_2, phase3_21], width: 0, speedFactor: 0.2, startX: phase3_0.x },
        { sprites: [phase3_3, phase3_31], width: 0, speedFactor: 0.25, startX: phase3_0.x },
        { sprites: [phase3_4, phase3_41], width: 0, speedFactor: 0.25, startX: phase3_0.x },
        { sprites: [phase3_4_5, phase3_4_51], width: 0, speedFactor: 0.25, startX: phase3_0.x },
        { sprites: [phase3_5, phase3_51], width: 0, speedFactor: 0.4, startX: phase3_0.x },
        { sprites: [phase3_6, phase3_61], width: 0, speedFactor: 0.8, startX: phase3_0.x },
        { sprites: [phase3_7, phase3_71], width: 0, speedFactor: 0.8, startX: phase3_0.x }
    ];

    for (layer in skyLayers) {

        layer.height = getHeight(layer.sprites[0]);

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].y = layer.sprites[0].y + layer.height * i;
        }
    }

    for (layer in motoLayers) {

        layer.width = getWidth(layer.sprites[0]);

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].x = layer.startX + layer.width * i;
        }
    }

   subaru = new Character(boyfriend.x - 38, boyfriend.y + 83, "subaru_phase4", true);
   subaru.alpha = 0;
   add(subaru);

   krabity = new Character(boyfriend.x - 38, boyfriend.y + 83, "krabitipatiti_phase4", true);
   krabity.alpha = 0;
   add(krabity);

   squid = new Character(boyfriend.x - 38, boyfriend.y + 83, "squidwirdy_phase4", true);
   squid.alpha = 0;
   add(squid);

   /* [dihapus] */

   ogStrumX = [];
    for (strum in playerStrums.members) {
        ogStrumX.push(strum.x);
    }

}

// ===== HELPER (menggantikan baris yang diulang-ulang) =====
function setAlphaAll(list, a:Float) {
    for (i in 0...list.length)
        list[i].alpha = a;
}

function addYAll(list, d:Float) {
    for (i in 0...list.length)
        list[i].y += d;
}

function tweenYAll(list, d:Float, time:Float, ease) {
    for (i in 0...list.length) {
        var o = list[i];
        FlxTween.tween(o, {y: o.y + d}, time, {ease: ease});
    }
}

function tweenXAll(list, d:Float, time:Float, ease) {
    for (i in 0...list.length) {
        var o = list[i];
        FlxTween.tween(o, {x: o.x + d}, time, {ease: ease});
    }
}

function hudVisibility(val:Bool, time:Float){
    var a:Float = val ? 1 : 0;
    for (i in 0...hudObjs.length)
        FlxTween.tween(hudObjs[i], {alpha: a}, time);
}

// [OPT] sebelumnya floatV3(false) justru membuat 9 tween baru dan tween lama tidak pernah berhenti.
// Sekarang true = mulai, false = hentikan tween yang berjalan.
function floatV3(enable:Bool) {
    if (enable) {
        if (floatTweens.length > 0) return;
        for (i in 0...floatObjs.length) {
            var o = floatObjs[i];
            floatTweens.push(FlxTween.tween(o, {y: o.y + 30}, floatTimes[i], {
                ease: FlxEase.sineInOut,
                type: FlxTween.PINGPONG
            }));
        }
    } else {
        for (i in 0...floatTweens.length)
            floatTweens[i].cancel();
        floatTweens = [];
    }
}

function chaosTween() {
    var randomAngle:Float = FlxG.random.float(-2, 2);
    var randomTime:Float = FlxG.random.float(0.4, 1);

    camTween = FlxTween.tween(camGame, {angle: randomAngle}, randomTime, {
        ease: FlxEase.sineInOut,
        onComplete: function(twn:FlxTween) {
            chaosTween();
        }
    });
}

function update(elapsed:Float) {
    var cs:Int = curStep;

    // [OPT] layer hanya digerakkan saat memang terlihat (sebelumnya jalan terus sejak awal lagu walau alpha 0)
    if (cs >= 2096 && cs < 2352) {
        for (i in 0...skyLayers.length)
            moveLayerVertical(skyLayers[i], elapsed);
    }

    if (cs >= 2896 && cs < 4000) {
        for (i in 0...motoLayers.length)
            moveLayerHorizontal(motoLayers[i], elapsed, motoSpeed);
    }

    /* [dihapus] */

    if (bobFly) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
        dad.x = dadBaseX + Math.cos(dadSineTime / 2) * 1.5 * dadSineAmount;
        dad.angle = Math.cos(dadSineTime / 2) * dadSineAmount / 50;
    }
}

function onDadHit() {
    // [OPT] kedua cabang dulu identik, jadi disederhanakan
    if (canShake == true)
        FlxG.camera.shake(0.004, 0.1);
}


function stepHit(step:Int) {
    // [OPT] satu switch menggantikan puluhan "if (curStep == ...)" yang dicek tiap step
    switch (step) {

        case 1:
            blackOverlay.alpha = 0;

        case 500:
            kenny.y = 1300;
            bobTriste.y = 1345;
            spongebud.y = 1313;
            spongelord.y = 1309;
            bros_pl.y = 1340;
            triste_pl.y = 1163;
            bud_pl.y = 1168;
            lord_pl.y = 1272;

        case 512:
            canShake = true;
            sp_plataforma.alpha = 1;
            sw_plataforma.alpha = 1;
            setAlphaAll(trioObjs, 1);

            tweenYAll(phase1Objs, 1300, 1.4, FlxEase.quadOut);

            tweenXAll([boyfriend, sw_plataforma], 300, 1.6, FlxEase.quintOut);
            tweenXAll([sp_mano, underguater_lover, dad, sp_plataforma], -300, 1.6, FlxEase.quintOut);

        case 768:
            tweenYAll([kenny, bros_pl], -1100, 1.8, FlxEase.quadOut);

        case 896:
            tweenYAll([bobTriste, triste_pl], -1100, 1.8, FlxEase.quadOut);

        case 1024:
            tweenYAll([spongebud, bud_pl], -1100, 1.8, FlxEase.quadOut);

        case 1152:
            tweenYAll([spongelord, lord_pl], -1100, 1.8, FlxEase.quadOut);

        case 1296:
            FlxTween.tween(camGame.scroll, {y: camGame.scroll.y - 1600}, 1.5, {ease: FlxEase.quintIn});
            hudVisibility(false, 0.7);

        case 1308:
            canShake = false;

        case 1311:
            addYAll([dad, gf, Field, Satan, barnacles], 1100);
            addYAll(floatObjs, 1100);

            dad.x = -100;

            Field.alpha = 1;
            Satan.alpha = 1;

        case 1312:
            hudVisibility(true, 0.7);

            boyfriend.x = 1418;

            tweenYAll([dad, Field], -1100, 1.8, FlxEase.quadOut);

            sp_plataforma.alpha = 0;
            sw_plataforma.alpha = 0;

            gf.visible = true;

            barnacles.alpha = 1;
            setAlphaAll(phase2Objs, 1);
            setAlphaAll(floatObjs, 1);

            setAlphaAll(phase1Objs, 0);
            sp_mano.alpha = 0;
            underguater_lover.alpha = 0;
            setAlphaAll(trioObjs, 0);

            health = 1;

            var center = FlxG.width / 2;
            tweenPlayerStrumlineCustom(center, [
                -300,
                -150,
                150,
                300
            ], 1, FlxEase.quadOut);

        case 1440:
            tweenYAll([gf, Satan], -1100, 1.8, FlxEase.quadOut);

        case 1550:
            tweenYAll([barnacles], -1100, 1.8, FlxEase.quadOut);

        case 1568:
            for (i in 0...floatObjs.length) {
                var o = floatObjs[i];
                FlxTween.tween(o, {y: o.y - 1100}, riseTimes[i], {ease: FlxEase.quintOut});
            }

        case 1600:
            floatV3(true);

        case 2084:
            floatV3(false);

            tweenYAll(floatObjs, 1100, 2, FlxEase.quadIn);
            tweenYAll([barnacles], 1100, 2, FlxEase.quadIn);
            tweenYAll(phase2Objs, 700, 2, FlxEase.quadIn);

        case 2088:
            FlxTween.tween(camera, {zoom: camera.zoom + 1.5}, 0.8, {ease: FlxEase.quintIn});
            //game.alpha = 1;

        case 2096:
            chaosTween();

            setAlphaAll(phase2LoopObjs, 1);

            FlxG.camera.shake(0.003, 100000);

            setAlphaAll(floatObjs, 0);

        case 2344:
            FlxTween.tween(camGame.scroll, {y: camGame.scroll.y - 500}, 0.88, {ease: FlxEase.quadIn});

        case 2352:
            FlxG.camera.shake(0, 0, null, true); 

            if (camTween != null) {
                camTween.cancel();
                FlxTween.tween(camGame, {angle: 0}, 0.5, {ease: FlxEase.cubeOut});
            }

            Field.alpha = 0;
            Satan.alpha = 0;

            setAlphaAll(phase2LoopObjs, 0);
            setAlphaAll(skyIslandObjs, 1);

        case 2752:
            tweenYAll([gf, plataformas, dad], -2000, 4, FlxEase.quadInOut);

        case 2896:
            setAlphaAll(phase2Objs, 0);
            setAlphaAll(skyIslandObjs, 0);
            barnacles.alpha = 0;

            dad.y += 2400;
            dad.x = -900;
            gf.y += 2000;
            gf.x = 100;
            gf.alpha = 0;
            boyfriend.y -= 200;

            setAlphaAll(phase3Objs, 1);

            resetPlayerStrumline(0.03);

        case 2990:
            FlxTween.tween(dad, {x: 100}, 4, {ease: FlxEase.cubeOut});

        case 3648:
            josejuanlike.alpha = 1;
            josejuanlike.playAnim("josejuan", false);

        case 4000:
            setAlphaAll(phase3Objs, 0);

            bgChains.alpha = 1;
            chains.alpha = 1;
            phase4_shine.alpha = 1;
            boyfriend.x -= 1500;
            boyfriend.y -= 600;
            dad.alpha = 0;
            var center = FlxG.width / 2;

            tweenPlayerStrumlineCustom(center, [
                -300,
                -150,
                150,
                300
            ], 1, FlxEase.quadOut);

        case 4704:
            bgChains.alpha = 0;
            chains.alpha = 0;
            phase4_shine.alpha = 0;
            dad.alpha = 1;
            dad.y += 325;
            dad.x -= 200;
            boyfriend.alpha = 0;
            bgPacma.alpha = 1;
            swPacma.alpha = 1;

            resetPlayerStrumline(0.03);

        case 4737:
            boyfriend.alpha = 1;
            boyfriend.x += 1000;
            boyfriend.y += 400;
            dad.x -= 800;
            dad.y -= 1600;
            dadBaseX = dad.x;
            dadBaseY = dad.y;
            bobFly = true;
            bgPacma.alpha = 0;
            swPacma.alpha = 0;
            phase4Platform.alpha = 1;

            subaru.alpha = 1;
            subaru.x = boyfriend.x - 170;
            subaru.y = boyfriend.y - 270;

            squid.alpha = 1;
            squid.x = boyfriend.x - 15;
            squid.y = boyfriend.y - 600;

            krabity.alpha = 1;
            krabity.x = boyfriend.x + 500;
            krabity.y = boyfriend.y - 300;

            var targetIndex = members.indexOf(phase4Platform) + 1;
            remove(subaru, true);
            insert(targetIndex, subaru);

            remove(krabity, true);
            insert(targetIndex, krabity);

            remove(squid, true);
            insert(targetIndex, squid);

            /* [dihapus] */

        case 5201:
            /* [dihapus] */
            FlxTween.num(0, 0.3, 1, null, function(v:Float) {
                /* [dihapus] */
            });

            FlxTween.num(1, 1.4, 1, null, function(v:Float) {
                /* [dihapus] */
            });

        case 5218:
            /* [dihapus] */
            /* [dihapus] */

        case 5250:
            canShake = true;
    }
}

//UG32T TE AMO

function getHeight(spr) {
    return spr.frameHeight * spr.scale.y;
}

function getWidth(spr) {
    return spr.frameWidth * spr.scale.x;
}

// [OPT] satu loop (dulu dua), tanpa iterator, nilai konstan dihitung sekali
function moveLayerVertical(layer, elapsed) {
    var sprites = layer.sprites;
    var n:Int = sprites.length;
    var h:Float = layer.height;
    var speed:Float = skySpeed * layer.speedFactor;
    var dy:Float = speed * elapsed;
    var wrap:Float = h * n;
    var lowLimit:Float = -2 * h - skyLoopOffset;
    var highLimit:Float = FlxG.height + h + skyLoopOffset;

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

function moveLayerHorizontal(layer, elapsed, speed) {
    var sprites = layer.sprites;
    var n:Int = sprites.length;
    var w:Float = layer.width;
    var totalSpeed:Float = speed * layer.speedFactor;
    var dx:Float = totalSpeed * elapsed;
    var wrap:Float = w * n;
    var minX:Float = layer.startX - w;
    var maxX:Float = layer.startX + wrap;

    for (i in 0...n) {
        var spr = sprites[i];
        spr.x += dx;

        if (totalSpeed < 0) {
            if (spr.x < minX)
                spr.x += wrap;
        } else if (spr.x >= maxX) {
            spr.x -= wrap;
        }
    }
}

function setskySpeed(value, time) {
    value = Std.parseFloat(value);
    time = Std.parseFloat(time);

    FlxTween.num(skySpeed, value, time, { ease: FlxTween.quadOut }, function(v:Float) {
        skySpeed = v;
    });
}

function tweenPlayerStrumlineCustom(
    centerX:Float,
    offsets:Array<Float>,
    duration:Float = 0.5,
    ease = FlxEase.expoOut
) {
    var firstStrum = playerStrums.members[0];
    if (firstStrum == null) return;

    var leftEdge:Float = Math.POSITIVE_INFINITY;
    var rightEdge:Float = Math.NEGATIVE_INFINITY;

    for (i in 0...offsets.length) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;

        var left = offsets[i];
        var right = offsets[i] + strum.width;

        if (left < leftEdge) leftEdge = left;
        if (right > rightEdge) rightEdge = right;
    }

    var visualCenter = (leftEdge + rightEdge) / 2;
    var correction = centerX - visualCenter;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null || offsets[i] == null) continue;

        FlxTween.tween(strum, {
            x: offsets[i] + correction
        }, duration, { ease: ease });
    }
}

function resetPlayerStrumline(duration:Float = 0.5, ease = FlxEase.expoOut) {
    if (ogStrumX.length < 4) return;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;

        FlxTween.tween(strum, {
            x: ogStrumX[i]
        }, duration, { ease: ease });
    }
}


function resetStrumXByID(id:Int, duration:Float = 0.2) {
    if (ogStrumX[id] == null) return;

    tweenStrumByID(id, ogStrumX[id], -1, duration);
}
