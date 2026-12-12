import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxCamera;
import flixel.text.FlxText;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import openfl.display.BlendMode;
import openfl.display.Shape;
import flixel.text.FlxTextBorderStyle;


// =====================================================
//  PORT: Codename Engine 0.1.0 - MEKANIK SEPERTI VERSI ASLI
//  Bedanya dengan versi asli cuma dua:
//   1. Semua input cukup SENTUH LAYAR DI MANA SAJA (tidak perlu kena hitbox,
//      tidak perlu klik kanan / tombol SPACE)
//   2. Gagal TIDAK langsung game over, darah berkurang 'enemyDamage'
//
//   1 Barnacles : tap 10x sebelum 6 detik habis
//   2 Hypno     : tap sebelum 4 detik habis
//   3 Sanded    : spam tap untuk menahan tangan
//   4 Amongbob  : tap sebelum dia sampai ujung
//   5 Michael   : JANGAN lihat dia (geser kamera menjauh), tap tidak berguna
//   6 Juan      : spam tap supaya bar tidak habis, dia tidak pergi
//                 sampai mode FNAF selesai
// =====================================================

// ---- PENGATURAN ----
// Skala health Codename: 0 - 2 (0.3 = 15% dari bar penuh)
var enemyDamage:Float = 0.3;
// false = darah minimal tersisa 0.1 (musuh tidak bisa membunuh)
// true  = musuh bisa membuat game over kalau darah sudah sedikit
var enemyCanKill:Bool = false;

var waveSpeed:Float = 4.0;
var waveIntensity:Float = 3.0;
var vignette:FlxSprite;
var blackOverlay:FlxSprite;

var fnafModeEnabled:Bool = false;
var laPandilla:Array<Bool> = [false, false, false, false, false, false, false];
var camMinX:Float = -1600;
var camMaxX:Float = 1600;
var panSpeed:Float = 5.0;
var fogspeed:Float = 3000;
var baseCamX:Float = 0;
var targetCamX:Float = 0;
var tvSprite:FlxSprite;
var tvIcon:FlxSprite;
var tvText:FlxText;
var tvTextOffsetY:Float = 300;
var tvTextOffsetX:Float = 50;
var camFnafUI:FlxCamera;
var iconOffsetX:Float = 375;
var iconOffsetY:Float = 140;
var idfog:Int;
var lastEnemyID:Int = -1;
var fogLayers:Array<Dynamic> = [];

// tap terjadi di frame ini (dihitung sekali per frame)
var tapNow:Bool = false;

// BARNACLES
var barnaclesSprite:FunkinSprite;
var barnaclesActive:Bool = false;
var barnaclesCurrentHits:Int = 0;
var barnaclesMaxHits:Int = 10;
var barnaclesPunchSide:Bool = true;
var barnaclesTimer:Float = 0.0;
var barnaclesMaxTime:Float = 6.0;

// SANDED
var leftHandSprite:FlxSprite;
var rightHandSprite:FlxSprite;
var sandedActive:Bool = false;
var leftHandStartX:Float = -570;
var rightHandStartX:Float = -70;
var leftHandTargetX:Float = 0;
var rightHandTargetX:Float = 0;
var sandedProgress:Float = 0.0;
var sandedDuration:Float = 3.0;
var sandedTapPush:Float = 0.04;   // setiap tap mendorong tangan mundur sebanyak ini
var sandedTimer:FlxTimer = null;
var redOverlaySprite:FlxSprite;

// AMONGBOB
var amongSprite:FunkinSprite;
var amongActive:Bool = false;
var amongProgress:Float = 0.0;
var amongDuration:Float = 5.0;
var amongStartX:Float = -400;
var amongTargetX:Float = 3400;

// MICHAEL
var michaelSprite:FunkinSprite;
var michaelActive:Bool = false;
var michaelTimer:Float = 0.0;
var michaelMaxTime:Float = 2.0;
var michaelPositions:Array<Float> = [-800, 2000];
var michaelLeaveTimer:FlxTimer = null;

// JUAN
var juanSprite:FunkinSprite;
var juanActive:Bool = false;
var juanProgress:Float = 1.0;
var juanDrainTime:Float = 6.0;    // detik sampai bar habis kalau tidak ditap
var juanTapGain:Float = 0.15;     // tambahan bar setiap tap
var juanRefill:Float = 0.6;       // bar diisi lagi setelah gagal (Juan tetap di sana)
var juanBoxSprite:FlxSprite;
var juanBarSprite:FlxSprite;

// HYPNO
var hypnoSprite:FunkinSprite;
var hypnoActive:Bool = false;
var hypnoTimer:Float = 0.0;
var hypnoMaxTime:Float = 4.0;
var hypnoPositions:Array<Float> = [-600, 2600];
var hypnoIndex:Int = 0;


function postCreate() {
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    vignette = new FlxSprite();
    vignette.frames = Paths.getSparrowAtlas('fortnite/vignette');
    vignette.animation.addByPrefix('idle', 'vignette idle', 24, true);
    vignette.animation.play('idle');
    vignette.setGraphicSize(FlxG.width, FlxG.height);
    vignette.updateHitbox();
    vignette.cameras = [camHUD];
    insert(0, vignette);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;
    scoreTxt.alpha = 0;
    accuracyTxt.alpha = 0;
    missesTxt.alpha = 0;

    for (strum in playerStrums.members)
        if (strum != null)
            strum.x += 1000;

    for (strum in cpuStrums.members)
        if (strum != null)
            strum.x -= 1000;

    for (strumLine in strumLines) {
        for (note in strumLine.notes) {
            note.alpha = 0;
        }
    }

    FlxG.mouse.visible = true;
    camFnafUI = new FlxCamera();
    camFnafUI.bgColor = 0x00000000;
    FlxG.cameras.add(camFnafUI, false);

    // ---- TV ----
    tvSprite = new FlxSprite(220, -400);
    tvSprite.loadGraphic(Paths.image('fortnite/TV/TVVV'));
    tvSprite.scale.set(0.4, 0.4);
    tvSprite.updateHitbox();
    tvSprite.scrollFactor.set(0, 0);
    tvSprite.cameras = [camFnafUI];
    add(tvSprite);

    tvIcon = new FlxSprite(tvSprite.x + iconOffsetX, tvSprite.y + iconOffsetY);
    tvIcon.loadGraphic(Paths.image('fortnite/TV/1'));
    tvIcon.scale.set(0.4, 0.4);
    tvIcon.updateHitbox();
    tvIcon.scrollFactor.set(0, 0);
    tvIcon.cameras = [camFnafUI];
    add(tvIcon);

    tvText = new FlxText(tvSprite.x, tvSprite.y + tvTextOffsetY, 500, "");
    tvText.setFormat(null, 32, FlxColor.WHITE, "center", FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
    tvText.borderSize = 2;
    tvText.scrollFactor.set(0, 0);
    tvText.cameras = [camFnafUI];
    tvText.visible = false;
    add(tvText);

    // ---- BARNACLES ----
    barnaclesSprite = new FunkinSprite(850, 200);
    barnaclesSprite.frames = Paths.getSparrowAtlas('fortnite/barnacles');
    barnaclesSprite.animation.addByPrefix('appear', 'barnacles appear', 24, false);
    barnaclesSprite.animation.addByPrefix('stay', 'barnacles stay', 24, true);
    barnaclesSprite.animation.addByPrefix('rightpunch', 'barnacles rightPunch', 24, false);
    barnaclesSprite.animation.addByPrefix('leftpunch', 'barnacles leftPunch', 24, false);
    barnaclesSprite.animation.addByPrefix('leave', 'barnacles leave', 24, false);
    barnaclesSprite.scale.set(0.9, 0.9);
    barnaclesSprite.updateHitbox();
    barnaclesSprite.cameras = [camGame];
    barnaclesSprite.visible = false;

    idfog = members.indexOf(fnaf_front_fog_0);
    if (idfog != -1) {
        insert(idfog, barnaclesSprite);
    } else {
        add(barnaclesSprite);
    }

    barnaclesSprite.animation.finishCallback = function(name:String) {
        if (name == 'appear') {
            barnaclesSprite.animation.play('stay');
            barnaclesTimer = 0.0;
            barnaclesActive = true;
        } else if (name == 'rightpunch' || name == 'leftpunch') {
            if (barnaclesActive) barnaclesSprite.animation.play('stay');
        } else if (name == 'leave') {
            barnaclesSprite.visible = false;
        }
    };

    // ---- SANDED ----
    leftHandSprite = new FlxSprite(leftHandStartX, -200);
    leftHandSprite.loadGraphic(Paths.image('fortnite/mano2'));
    leftHandSprite.cameras = [camFnafUI];
    leftHandSprite.visible = false;
    add(leftHandSprite);

    rightHandSprite = new FlxSprite(rightHandStartX, -200);
    rightHandSprite.loadGraphic(Paths.image('fortnite/mano1'));
    rightHandSprite.cameras = [camFnafUI];
    rightHandSprite.visible = false;
    add(rightHandSprite);

    redOverlaySprite = new FlxSprite(0, 0);
    redOverlaySprite.makeGraphic(FlxG.width * 2, FlxG.height * 2, FlxColor.RED);
    redOverlaySprite.scrollFactor.set(0, 0);
    redOverlaySprite.cameras = [camFnafUI];
    redOverlaySprite.blend = BlendMode.MULTIPLY;
    redOverlaySprite.alpha = 0.0;
    add(redOverlaySprite);

    // ---- AMONGBOB ----
    amongSprite = new FunkinSprite(amongStartX, 890);
    amongSprite.frames = Paths.getSparrowAtlas('fortnite/amongbob');
    amongSprite.animation.addByPrefix('walk', 'amongbob1', 32, true);
    amongSprite.animation.addByPrefix('disappear', 'amongbob2', 24, false);
    amongSprite.scale.set(0.55, 0.55);
    amongSprite.updateHitbox();
    amongSprite.visible = false;
    amongSprite.cameras = [camGame];
    add(amongSprite);

    amongSprite.animation.finishCallback = function(name:String) {
        if (name == 'disappear') {
            amongSprite.y += 50;
            amongSprite.visible = false;
        }
    };

    // ---- MICHAEL ----
    michaelSprite = new FunkinSprite(0, 200);
    michaelSprite.frames = Paths.getSparrowAtlas('fortnite/michael');
    michaelSprite.animation.addByPrefix('appear', 'appear', 24, false);
    michaelSprite.animation.addByPrefix('stay', 'stay', 24, true);
    michaelSprite.animation.addByPrefix('leave', 'leave', 24, false);
    michaelSprite.scale.set(0.9, 0.9);
    michaelSprite.updateHitbox();
    michaelSprite.cameras = [camGame];
    michaelSprite.visible = false;
    add(michaelSprite);

    michaelSprite.animation.finishCallback = function(name:String) {
        if (name == 'appear') {
            michaelSprite.animation.play('stay');
            michaelActive = true;
        } else if (name == 'leave') {
            michaelSprite.visible = false;
        }
    };

    // ---- JUAN ----
    juanSprite = new FunkinSprite(3200, 610);
    juanSprite.frames = Paths.getSparrowAtlas('fortnite/josejuan');
    juanSprite.animation.addByPrefix('idle1', 'bailejuan', 24, true);
    juanSprite.animation.addByPrefix('idle2', 'seriojuan', 24, true);
    juanSprite.scale.set(0.6, 0.6);
    juanSprite.updateHitbox();
    juanSprite.cameras = [camGame];
    juanSprite.visible = false;
    add(juanSprite);

    juanBoxSprite = new FlxSprite(900, 0);
    juanBoxSprite.loadGraphic(Paths.image('fortnite/circle_back'));
    juanBoxSprite.scrollFactor.set(0, 0);
    juanBoxSprite.scale.set(0.7, 0.7);
    juanBoxSprite.updateHitbox();
    juanBoxSprite.cameras = [camFnafUI];
    juanBoxSprite.visible = false;
    add(juanBoxSprite);

    juanBarSprite = new FlxSprite(juanBoxSprite.x + 82, juanBoxSprite.y + 2000);
    juanBarSprite.makeGraphic(64, 64, 0x00000000, true);
    juanBarSprite.scrollFactor.set(0, 0);
    juanBarSprite.cameras = [camFnafUI];
    juanBarSprite.visible = false;
    add(juanBarSprite);

    // ---- HYPNOBOB ----
    hypnoSprite = new FunkinSprite(0, 100);
    hypnoSprite.frames = Paths.getSparrowAtlas('fortnite/hypnobob');
    hypnoSprite.animation.addByPrefix('enter', 'enter', 24, false);
    hypnoSprite.animation.addByPrefix('stay', 'stay', 24, true);
    hypnoSprite.animation.addByPrefix('leave', 'leave', 24, false);
    hypnoSprite.scale.set(0.7, 0.7);
    hypnoSprite.updateHitbox();
    hypnoSprite.cameras = [camGame];
    hypnoSprite.visible = false;
    add(hypnoSprite);

    hypnoSprite.animation.finishCallback = function(name:String) {
        if (name == 'enter') {
            hypnoSprite.animation.play('stay', true);
            hypnoTimer = 0.0;
            hypnoActive = true;
        } else if (name == 'leave') {
            hypnoSprite.visible = false;
        }
    };

    // ---- FOG ----
    var xstart = fnaf_sky.x + 10000;

    fogLayers = [
        { sprites: [fnaf_fog_0, fnaf_fog_1, fnaf_fog_2, fnaf_fog_3], width: 0, speedFactor: 0.03, direction: -1, startX: xstart },
        { sprites: [fnaf_front_fog_0, fnaf_front_fog_1, fnaf_front_fog_2, fnaf_front_fog_3], width: 0, speedFactor: 0.05, direction: 1, startX: xstart }
    ];

    for (layer in fogLayers) {
        layer.width = getWidth(layer.sprites[0]);
        layer.startX = layer.sprites[0].x;

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].x = layer.startX + layer.width * i;
        }
    }
}

function getWidth(spr) {
    return spr.frameWidth * spr.scale.x;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });

        case 20:
            for (strum in playerStrums.members)
                if (strum != null)
                    strum.alpha = 0;

        case 48:
            if (strumLines.members[1] != null) {
                for (note in strumLines.members[1].notes) {
                    FlxTween.tween(note, {alpha: 1}, 1);
                }
            }
            for (strum in playerStrums.members)
                if (strum != null)
                    strum.x -= 1000;
            fadeInStrumline(1, 1.0);

        case 260:
            FlxTween.tween(vignette, {alpha: 0}, 1);

        case 288:
            FlxTween.tween(healthBar, {alpha: 1}, 1);
            FlxTween.tween(healthBarBG, {alpha: 1}, 1);
            FlxTween.tween(iconP1, {alpha: 1}, 1);
            FlxTween.tween(iconP2, {alpha: 1}, 1);
            FlxTween.tween(scoreTxt, {alpha: 1}, 1);
            FlxTween.tween(accuracyTxt, {alpha: 1}, 1);
            FlxTween.tween(missesTxt, {alpha: 1}, 1);
            for (strum in cpuStrums.members)
                if (strum != null)
                    strum.x += 1000;
            vignette.alpha = 1;
            moon.alpha = 1;
            dad.x = -1803;
            dad.y = 106;
            boyfriend.x += 50;

        case 1584:
            boyfriend.y += 4000;
            dad.y += 4000;
            sky.alpha = 0;
            moon.alpha = 0;
            clouds.alpha = 0;
            behindgrass.alpha = 0;
            trigoback.alpha = 0;
            trigofront.alpha = 0;
            floor.alpha = 0;

            fnaf_sky.alpha = 1;
            fnaf_fog_0.alpha = 1;
            fnaf_fog_1.alpha = 1;
            fnaf_fog_2.alpha = 1;
            fnaf_fog_3.alpha = 1;
            fnaf_fence.alpha = 1;
            fnaf_front_fog_0.alpha = 1;
            fnaf_front_fog_1.alpha = 1;
            fnaf_front_fog_2.alpha = 1;
            fnaf_front_fog_3.alpha = 1;

            gf.cameraOffset.y = 25;
            gf.x = 520;
            gf.y = 230;

        case 1632:
            baseCamX = camGame.scroll.x;
            targetCamX = baseCamX;
            fnafModeEnabled = true;

        case 1648:
            if (FlxG.save.data.mech == false) triggerEnemy(1);
        case 1712:
            if (FlxG.save.data.mech == false) triggerEnemy(2);
        case 1776:
            if (FlxG.save.data.mech == false) triggerEnemy(5);
        case 1840:
            if (FlxG.save.data.mech == false) triggerEnemy(3);
        case 1888:
            if (FlxG.save.data.mech == false) triggerEnemy(6);
        case 1952:
            if (FlxG.save.data.mech == false) triggerEnemy(4);
        case 1984:
            if (FlxG.save.data.mech == false) triggerEnemy();
        case 2016:
            if (FlxG.save.data.mech == false) triggerEnemy();
        case 2048:
            if (FlxG.save.data.mech == false) triggerEnemy();
        case 2080:
            if (FlxG.save.data.mech == false) triggerEnemy();
        case 2112:
            if (FlxG.save.data.mech == false) triggerEnemy();

        case 2144:
            fnafModeEnabled = false;
            fnaf_sky.alpha = 0;
            fnaf_fog_0.alpha = 0;
            fnaf_fog_1.alpha = 0;
            fnaf_fog_2.alpha = 0;
            fnaf_fog_3.alpha = 0;
            fnaf_fence.alpha = 0;
            fnaf_front_fog_0.alpha = 0;
            fnaf_front_fog_1.alpha = 0;
            fnaf_front_fog_2.alpha = 0;
            fnaf_front_fog_3.alpha = 0;

            boyfriend.y -= 4000;
            dad.y -= 4000;
            dad.alpha = 0;
            sky_day.alpha = 1;
            sun_day.alpha = 1;
            clouds_day.alpha = 1;
            behindgrass_day.alpha = 1;
            trigoback_day.alpha = 1;
            trigofront_day.alpha = 1;
            floor_day.alpha = 1;
            zardyfly.alpha = 1;
            billy.alpha = 1;
            billy.angle = 180;
            billy.flipX = true;
            gf.cameraOffset.y = 0;
            gf.x = -1767;
            gf.y = -239;

        case 2176:
            var vuelaZardy:Float = 350;
            var vuelotiempo:Float = 1.2;

            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.alpha = 0;
            iconP2.alpha = 0;
            scoreTxt.alpha = 0;
            accuracyTxt.alpha = 0;
            missesTxt.alpha = 0;

            FlxTween.tween(zardyfly, {
                y: zardyfly.y - vuelaZardy,
                angle: zardyfly.angle + 1800
            }, vuelotiempo, {
                ease: FlxEase.cubeOut,
                onComplete: function(twn:FlxTween) {
                    zardyfly.visible = false;
                }
            });

            FlxTween.tween(zardyfly.scale, {
                x: 0.1,
                y: 0.1
            }, vuelotiempo, {
                ease: FlxEase.cubeOut
            });

            FlxTween.tween(zardyfly, {
                alpha: 0.0
            }, 0.3, {
                startDelay: 0.9,
                ease: FlxEase.cubeIn
            });

        case 2680:
            dad.alpha = 1;

        case 2688:
            FlxTween.tween(healthBar, {alpha: 1}, 1);
            FlxTween.tween(healthBarBG, {alpha: 1}, 1);
            FlxTween.tween(iconP1, {alpha: 1}, 1);
            FlxTween.tween(iconP2, {alpha: 1}, 1);
            FlxTween.tween(scoreTxt, {alpha: 1}, 1);
            FlxTween.tween(accuracyTxt, {alpha: 1}, 1);
            FlxTween.tween(missesTxt, {alpha: 1}, 1);

        case 2704:
            FlxTween.tween(billy, { y: -755 }, 2.0, {
                ease: FlxEase.sineOut
            });

        case 2984:
            sky_day.alpha = 0;
            sun_day.alpha = 0;
            clouds_day.alpha = 0;
            behindgrass_day.alpha = 0;
            trigoback_day.alpha = 0;
            trigofront_day.alpha = 0;
            floor_day.alpha = 0;

            sky_afternoon.alpha = 1;
            sun_afternoon.alpha = 1;
            clouds_afternoon.alpha = 1;
            behindgrass_afternoon.alpha = 1;
            trigoback_afternoon.alpha = 1;
            trigofront_afternoon.alpha = 1;
            floor_afternoon.alpha = 1;
            spider1.alpha = 1;
            spider2.alpha = 1;
            spider3.alpha = 1;
            spider4.alpha = 1;

        case 3624:
            saveSongScore();
        case 3631:
            FlxG.switchState(new ModState("AfterFortniteState"));
    }
}



// =====================================================
//  INPUT & DAMAGE
// =====================================================

// True kalau layar baru saja disentuh / diklik, di mana saja
function screenTapped():Bool {
    if (FlxG.mouse.justPressed || FlxG.mouse.justPressedRight) return true;
    for (t in FlxG.touches.list) {
        if (t != null && t.justPressed) return true;
    }
    return false;
}

// Gagal: darah berkurang, tidak langsung game over
function hurtPlayer() {
    health -= enemyDamage;
    if (!enemyCanKill && health < 0.1) health = 0.1;
    camGame.flash(0x88FF0000, 0.3);
    FlxG.camera.shake(0.01, 0.25);
}

function retreatSanded() {
    FlxTween.tween(leftHandSprite, {x: leftHandStartX}, 0.5, {
        ease: FlxEase.cubeOut,
        onComplete: function(twn:FlxTween) { leftHandSprite.visible = false; }
    });
    FlxTween.tween(rightHandSprite, {x: rightHandStartX}, 0.5, {
        ease: FlxEase.cubeOut,
        onComplete: function(twn:FlxTween) { rightHandSprite.visible = false; }
    });
    FlxTween.tween(redOverlaySprite, {alpha: 0.0}, 0.5);
}


// =====================================================
//  UPDATE
// =====================================================

function update(elapsed:Float) {
    var time = Conductor.songPosition / 1000;
    trigofront.skew.x = Math.sin(time * waveSpeed) * waveIntensity;
    trigoback.skew.x = Math.sin(time * waveSpeed - 100) * waveIntensity;
    trigofront_day.skew.x = Math.sin(time * waveSpeed) * waveIntensity;
    trigoback_day.skew.x = Math.sin(time * waveSpeed - 100) * waveIntensity;
    trigofront_afternoon.skew.x = Math.sin(time * waveSpeed) * waveIntensity;
    trigoback_afternoon.skew.x = Math.sin(time * waveSpeed - 100) * waveIntensity;

    tvIcon.x = tvSprite.x + iconOffsetX;
    tvIcon.y = tvSprite.y + iconOffsetY;
    if (tvText != null) {
        tvText.x = tvSprite.x + (tvSprite.width / 2) - (tvText.width / 2) + tvTextOffsetX;
        tvText.y = tvSprite.y + tvTextOffsetY;
    }

    if (!fnafModeEnabled) {
        tvSprite.visible = false;
        tvIcon.visible = false;
        if (tvText != null) tvText.visible = false;
        juanBoxSprite.visible = false;
        juanBarSprite.visible = false;
        redOverlaySprite.alpha = 0.0;

        barnaclesSprite.visible = false;
        barnaclesActive = false;

        leftHandSprite.visible = false;
        rightHandSprite.visible = false;
        sandedActive = false;

        amongSprite.visible = false;
        amongActive = false;

        michaelSprite.visible = false;
        michaelActive = false;

        juanSprite.visible = false;
        juanActive = false;

        hypnoSprite.visible = false;
        hypnoActive = false;

        return;
    }

    tapNow = screenTapped();

    // ---- SANDED: spam tap untuk menahan tangan ----
    if (sandedActive) {
        if (tapNow || FlxG.keys.justPressed.SPACE) {
            sandedProgress -= sandedTapPush;
            if (sandedProgress < 0) sandedProgress = 0;
        }

        sandedProgress += (elapsed / sandedDuration);

        leftHandSprite.x = FlxMath.lerp(leftHandStartX, leftHandTargetX, sandedProgress);
        rightHandSprite.x = FlxMath.lerp(rightHandStartX, rightHandTargetX, sandedProgress);

        if (sandedProgress > 0.5) {
            redOverlaySprite.alpha = (sandedProgress - 0.5) * 2.0;
        } else {
            redOverlaySprite.alpha = 0.0;
        }

        if (sandedProgress >= 1.0) {
            sandedActive = false;
            if (sandedTimer != null) sandedTimer.cancel();
            retreatSanded();
            hurtPlayer();
        }
    }

    // ---- BARNACLES: tap 10x sebelum waktu habis ----
    if (barnaclesActive) {
        barnaclesTimer += elapsed;

        if (tapNow) hitBarnacles();

        if (barnaclesActive && barnaclesTimer >= barnaclesMaxTime) {
            barnaclesActive = false;
            barnaclesSprite.animation.play('leave', true);
            hurtPlayer();
        }
    }

    // ---- AMONGBOB: tap sebelum dia sampai ujung ----
    if (amongActive) {
        amongProgress += (elapsed / amongDuration);
        amongSprite.x = FlxMath.lerp(amongStartX, amongTargetX, amongProgress);

        if (tapNow) {
            FlxG.sound.play(Paths.sound('la_pandilla/among'), 1.1);
            amongActive = false;
            amongSprite.y -= 50;
            amongSprite.animation.play('disappear', true);
        } else if (amongProgress >= 1.0) {
            amongActive = false;
            amongSprite.visible = false;
            hurtPlayer();
        }
    }

    // ---- MICHAEL: jangan lihat dia (tap tidak berpengaruh) ----
    if (michaelActive) {
        var screenLeft:Float = camGame.scroll.x;
        var screenRight:Float = camGame.scroll.x + FlxG.width;

        var toleranceLeft:Float = 1300;
        var toleranceRight:Float = -700;
        var isLookingAtMichael:Bool = (michaelSprite.x >= screenLeft - toleranceLeft && michaelSprite.x <= screenRight + toleranceRight);

        if (isLookingAtMichael) {
            michaelTimer += elapsed;
            redOverlaySprite.alpha = (michaelTimer / michaelMaxTime);

            if (michaelTimer >= michaelMaxTime) {
                michaelActive = false;
                michaelTimer = 0.0;
                redOverlaySprite.alpha = 0.0;
                if (michaelLeaveTimer != null) michaelLeaveTimer.cancel();
                michaelSprite.animation.play('leave', true);
                hurtPlayer();
            }
        } else {
            michaelTimer -= elapsed * 2;
            if (michaelTimer < 0) michaelTimer = 0;
            redOverlaySprite.alpha = 0.0;
        }
    }

    // ---- JUAN: spam tap, dia tidak pergi sampai mode FNAF selesai ----
    if (juanActive) {
        juanProgress -= (elapsed / juanDrainTime);
        if (juanProgress < 0) juanProgress = 0;

        if (tapNow) {
            juanProgress += juanTapGain;
            if (juanProgress > 1.0) juanProgress = 1.0;
        }

        updateJuanRadialBar();

        if (juanProgress <= 0.15) {
            juanSprite.animation.play('idle2', false);
        } else {
            juanSprite.animation.play('idle1', false);
        }

        if (juanProgress <= 0.0) {
            hurtPlayer();
            juanProgress = juanRefill;
        }
    } else {
        juanBoxSprite.visible = false;
        juanBarSprite.visible = false;
        juanSprite.visible = false;
    }

    // ---- HYPNO: tap sebelum waktu habis ----
    if (hypnoActive) {
        hypnoTimer += elapsed;

        if (tapNow) {
            hypnoActive = false;
            hypnoSprite.animation.play('leave', true);
            camGame.flash(FlxColor.WHITE, 0.5);
            var randomLeave:Int = FlxG.random.int(1, 5);
            FlxG.sound.play(Paths.sound('la_pandilla/hypno/L_' + randomLeave), 1);
        } else if (hypnoTimer >= hypnoMaxTime) {
            hypnoActive = false;
            hypnoSprite.animation.play('leave', true);
            hurtPlayer();
        }
    }

    updateFnafCamera(elapsed);

    if (curStep >= 1584 && curStep <= 2144) {
        for (layer in fogLayers) {
            moveLayerHorizontal(layer, elapsed, fogspeed);
        }
    }
}

function fadeInStrumline(id:Int, duration:Float = 1) {
    var line = strumLines.members[id];
    if (line == null) return;

    line.visible = true;

    for (strum in line.members) {
        if (strum == null) continue;

        strum.visible = true;
        strum.alpha = 0;

        FlxTween.tween(strum, { alpha: 1 }, duration, {
            ease: FlxEase.quadOut
        });
    }
}

function fadeOutStrumline(id:Int, val:Float = 0, duration:Float = 1) {
    var line = strumLines.members[id];
    if (line == null) return;

    for (strum in line.members) {
        if (strum == null) continue;

        FlxTween.tween(strum, { alpha: val }, duration, {
            ease: FlxEase.quadOut
        });
    }
}

function updateJuanRadialBar() {
    var size:Int = 58;
    var bmd = juanBarSprite.pixels;
    bmd.fillRect(bmd.rect, 0x00000000);

    var shape = new Shape();
    var g = shape.graphics;
    var fillColor = (juanProgress <= 0.15) ? 0xFFFF0000 : 0xFF00FF00;
    g.beginFill(fillColor);

    var radius:Float = size / 2;
    var cx:Float = radius;
    var cy:Float = radius;
    var angle:Float = juanProgress * 360;

    g.moveTo(cx, cy);
    var steps:Int = Std.int(Math.abs(angle));
    if (steps < 1) steps = 1;
    for (i in 0...(steps + 1)) {
        var rad = ((-90 + (angle * (i / steps))) * Math.PI) / 180;
        g.lineTo(cx + Math.cos(rad) * radius, cy + Math.sin(rad) * radius);
    }
    g.lineTo(cx, cy);
    g.endFill();

    bmd.draw(shape);
    juanBarSprite.dirty = true;
}


// Kamera FNAF mengikuti posisi jari / mouse (dipakai untuk menghindari Michael)
function updateFnafCamera(elapsed:Float) {
    var screenWidth:Float = FlxG.width;
    var pointerX:Float = FlxG.mouse.screenX;
    for (t in FlxG.touches.list) {
        if (t != null && t.pressed) {
            pointerX = t.screenX;
            break;
        }
    }

    var normalizedOffset:Float = (pointerX - (screenWidth / 2)) / (screenWidth / 2);
    normalizedOffset = FlxMath.bound(normalizedOffset, -1.0, 1.0);
    var mouseFactor:Float = (normalizedOffset + 1) / 2;

    targetCamX = baseCamX + FlxMath.lerp(camMinX, camMaxX, mouseFactor);
    camGame.scroll.x = FlxMath.lerp(camGame.scroll.x, targetCamX, elapsed * panSpeed);
}


// =====================================================
//  SPAWN MUSUH
// =====================================================

function triggerEnemy(enemyID:Int = -1) {
    if (enemyID == null || enemyID < 1 || enemyID > 6) {
        do {
            enemyID = FlxG.random.int(1, 5);
        } while (enemyID == lastEnemyID);
    }

    lastEnemyID = enemyID;

    var isFirstTime:Bool = !laPandilla[enemyID];

    if (isFirstTime) {
        laPandilla[enemyID] = true;

        tvIcon.loadGraphic(Paths.image('fortnite/TV/' + enemyID));
        tvIcon.scale.set(0.4, 0.4);
        tvIcon.updateHitbox();

        tvText.text = getEnemyInstruction(enemyID);

        tvSprite.visible = true;
        tvIcon.visible = true;
        tvText.visible = true;

        FlxTween.cancelTweensOf(tvSprite);

        FlxG.sound.play(Paths.sound('tv_vine'), 3);
        FlxTween.tween(tvSprite, {y: 0}, 0.5, {
            ease: FlxEase.cubeOut,
            onComplete: function(twn:FlxTween) {
                activateEnemyLogic(enemyID);

                new FlxTimer().start(2.0, function(tmr:FlxTimer) {
                    FlxTween.tween(tvSprite, {y: -400}, 0.5, {
                        ease: FlxEase.cubeIn,
                        onComplete: function(twn:FlxTween) {
                            tvText.visible = false;
                        }
                    });
                });
            }
        });
    } else {
        activateEnemyLogic(enemyID);
    }
}

function getEnemyInstruction(enemyID:Int):String {
    switch (enemyID) {
        case 1: return "TAP 10 TIMES!";
        case 2: return "TAP TO FLASH!";
        case 3: return "SPAM TAP!";
        case 4: return "TAP IT!";
        case 5: return "DON'T LOOK!";
        case 6: return "QUE NO PARE LA FIESTA\nSPAM TAP!";
        default: return "";
    }
}

function activateEnemyLogic(enemyID:Int) {
    switch (enemyID) {
        case 1: runBarnacles();
        case 2: runHypno();
        case 3: runSanded();
        case 4: runAmong();
        case 5: runMichael();
        case 6: runJuan();
    }
}

function runBarnacles() {
    barnaclesCurrentHits = 0;
    barnaclesPunchSide = true;
    barnaclesTimer = 0.0;
    barnaclesActive = false; // aktif setelah animasi 'appear' selesai
    barnaclesSprite.visible = true;
    barnaclesSprite.animation.play('appear', true);
}

function hitBarnacles() {
    barnaclesCurrentHits++;

    var randomHit:Int = FlxG.random.int(1, 3);
    FlxG.sound.play(Paths.sound('la_pandilla/barnacles/H_' + randomHit), 1.3);

    if (barnaclesPunchSide) {
        barnaclesSprite.animation.play('rightpunch', true);
    } else {
        barnaclesSprite.animation.play('leftpunch', true);
    }
    barnaclesPunchSide = !barnaclesPunchSide;

    if (barnaclesCurrentHits >= barnaclesMaxHits) {
        barnaclesActive = false;
        barnaclesSprite.animation.play('leave', true);
        var randomLeave:Int = FlxG.random.int(1, 7);
        FlxG.sound.play(Paths.sound('la_pandilla/barnacles/L_' + randomLeave), 1.3);
    }
}

function runSanded() {
    sandedProgress = 0.0;
    sandedActive = true;

    leftHandTargetX = leftHandStartX + 400;
    rightHandTargetX = rightHandStartX - 400;

    leftHandSprite.x = leftHandStartX;
    rightHandSprite.x = rightHandStartX;
    leftHandSprite.visible = true;
    rightHandSprite.visible = true;
    redOverlaySprite.alpha = 0.0;

    var randomAppear:Int = FlxG.random.int(1, 2);
    FlxG.sound.play(Paths.sound('la_pandilla/sanded/A_' + randomAppear), 1.1);

    // bertahan sampai waktu habis = Sanded pergi
    if (sandedTimer != null) sandedTimer.cancel();
    sandedTimer = new FlxTimer().start(sandedDuration, function(tmr:FlxTimer) {
        if (sandedActive) {
            sandedActive = false;
            var randomLeave:Int = FlxG.random.int(1, 3);
            FlxG.sound.play(Paths.sound('la_pandilla/sanded/L_' + randomLeave), 1.1);
            retreatSanded();
        }
    });
}

function runAmong() {
    amongProgress = 0.0;
    amongActive = true;

    amongSprite.x = amongStartX;
    amongSprite.visible = true;
    amongSprite.animation.play('walk', true);
}

function runMichael() {
    michaelTimer = 0.0;
    michaelActive = false; // aktif setelah animasi 'appear' selesai

    var chosenX:Float = michaelPositions[FlxG.random.int(0, michaelPositions.length - 1)];
    michaelSprite.x = chosenX;
    michaelSprite.visible = true;
    michaelSprite.animation.play('appear', true);

    if (michaelLeaveTimer != null) michaelLeaveTimer.cancel();
    michaelLeaveTimer = new FlxTimer().start(4.0, function(tmr:FlxTimer) {
        if (michaelActive) {
            michaelActive = false;
            michaelSprite.animation.play('leave', true);
            redOverlaySprite.alpha = 0.0;
        }
    });
}

function runJuan() {
    juanProgress = 1.0;
    juanActive = true;

    var startX:Float = 3000;
    var targetX:Float = 2200;

    juanSprite.x = startX;
    juanSprite.visible = true;
    juanSprite.animation.play('idle1', true);

    FlxG.sound.play(Paths.sound('la_pandilla/jose_juan'), 2);
    FlxTween.cancelTweensOf(juanSprite);
    FlxTween.tween(juanSprite, {x: targetX}, 0.8, {
        ease: FlxEase.cubeOut
    });

    juanBoxSprite.visible = true;
    juanBoxSprite.y = -150;
    FlxTween.cancelTweensOf(juanBoxSprite);
    FlxTween.tween(juanBoxSprite, {y: 0}, 0.8, {
        ease: FlxEase.cubeOut
    });

    juanBarSprite.visible = true;
    juanBarSprite.y = juanBoxSprite.y + 60;
    FlxTween.cancelTweensOf(juanBarSprite);
    FlxTween.tween(juanBarSprite, {y: 60}, 0.8, {
        ease: FlxEase.cubeOut
    });
}

function runHypno() {
    hypnoTimer = 0.0;
    hypnoActive = false; // aktif setelah animasi 'enter' selesai

    var randomAppear:Int = FlxG.random.int(1, 3);
    FlxG.sound.play(Paths.sound('la_pandilla/hypno/A_' + randomAppear), 1.1);

    hypnoIndex = FlxG.random.int(0, hypnoPositions.length - 1);
    hypnoSprite.x = hypnoPositions[hypnoIndex];
    hypnoSprite.visible = true;
    hypnoSprite.animation.play('enter', true);

    hypnoSprite.angle = (hypnoIndex == 0) ? 135 : -135;
}

function moveLayerHorizontal(layer, elapsed, speed) {
    var w = layer.width;
    var n = layer.sprites.length;
    var totalSpeed = speed * layer.speedFactor * layer.direction;

    for (spr in layer.sprites) {
        spr.x += totalSpeed * elapsed;
    }

    for (spr in layer.sprites) {
        if (totalSpeed < 0) {
            if (spr.x + w < layer.startX) {
                spr.x += w * n;
            }
        } else {
            if (spr.x >= layer.startX + (w * n)) {
                spr.x -= w * n;
            }
        }
    }
}
