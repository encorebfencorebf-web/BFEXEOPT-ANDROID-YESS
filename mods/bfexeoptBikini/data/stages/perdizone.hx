import Math;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.math.FlxMath;
import lime.system.System;

// ===== State =====
var blackOverlay:FlxSprite = null;
var zoneText:FlxText = null;

var dayLayers = [];
var nightLayers = [];
var motoLayers = [];
var daySpeed:Float = -3000;

// 0 = tidak ada layer bergerak, 1 = siang, 2 = malam, 3 = moto
var scrollMode:Int = 0;

var spikeActive:Bool = false;
var timer:Float = 0;

var goombaMoving:Bool = false;
var goombaTimer:Float = 0;
var initialGoombaY:Float = 0;

var dadFloating:Bool = false;
var dadTimer:Float = 0;
var initialDadY:Float = 0;

// ===== Grup sprite (dibuat saat dipanggil, tidak disimpan terus-menerus) =====
function marioGroup()
    return [sky1, r_spikeball, l_spikeball, platforms, rightblock, leftblock, leftspike, rightspike, ground];

function dayGroup()
    return [starbot_sky, starbot_clouds1_0, starbot_clouds1_1, starbot_clouds2_0, starbot_clouds2_1,
            starbot_sun, starbot_clouds3_0, starbot_clouds3_1, starbot_sunlight,
            starbot_background0, starbot_background1, starbot_backglow, starbot_legs,
            starbot_frontground0, starbot_frontground1];

function nightGroup()
    return [blue_starbot_sky, blue_starbot_clouds1_0, blue_starbot_clouds1_1, blue_starbot_clouds2_0, blue_starbot_clouds2_1,
            blue_starbot_sun, blue_starbot_clouds3_0, blue_starbot_clouds3_1, blue_starbot_sunlight,
            blue_starbot_background0, blue_starbot_background1, blue_starbot_backglow, blue_starbot_legs,
            blue_starbot_frontground0, blue_starbot_frontground1];

function finalGroup()
    return [finalsky, finalplatform1, finalplatform2, finalplatform3, finalplatform4, finalfloor];

// Tampilkan / sembunyikan satu grup. Sprite yang disembunyikan tidak digambar dan tidak di-update.
function setGroup(list:Array<Dynamic>, on:Bool) {
    for (s in list) {
        if (s != null) {
            s.alpha = on ? 1 : 0;
            s.visible = on;
            s.active = on;
        }
    }
}

function showZone(txt:String, px:Float) {
    if (zoneText == null) return;
    FlxTween.globalManager.cancelTweensOf(zoneText);
    zoneText.text = txt;
    zoneText.x = px;
    zoneText.alpha = 1;
    FlxTween.tween(zoneText, {alpha: 0}, 2);
}

function slideAway(spr:FlxSprite, offset:Float, time:Float) {
    if (spr == null) return;
    spr.alpha = 1;
    FlxTween.tween(spr, {x: spr.x + offset}, time, {
        onComplete: function(twn:FlxTween) {
            spr.alpha = 0;
        }
    });
}

// ===== Layer scrolling =====
function makeLayer(sprites:Array<Dynamic>, speed:Float, isSign:Bool) {
    return {sprites: sprites, width: 0.0, speedFactor: speed, startX: 0.0, isSign: isSign, loopCount: 0};
}

function initLayers(list:Array<Dynamic>) {
    for (layer in list) {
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

function moveLayerHorizontal(layer, elapsed:Float, speed:Float) {
    var w = layer.width;
    var n = layer.sprites.length;
    var totalSpeed = speed * layer.speedFactor;

    for (spr in layer.sprites) {
        spr.x += totalSpeed * elapsed;

        if (spr.x + w < layer.startX) {
            spr.x += w * n;

            if (layer.isSign == true) {
                layer.loopCount++;
                spr.alpha = (layer.loopCount % 3 == 0) ? 1 : 0;
            }
        }
    }
}

// ===== Setup =====
function postCreate() {
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    // Satu teks dipakai ulang untuk semua notifikasi zona
    // (tanpa FlxTextBorderStyle karena tidak dikenali di Codename 0.1.0)
    zoneText = new FlxText(-80, 50, 600, "", 32);
    zoneText.setFormat(null, 32, FlxColor.RED, "center");
    zoneText.scrollFactor.set(0, 0);
    zoneText.cameras = [camHUD];
    zoneText.alpha = 0;
    add(zoneText);

    if (goomba != null) initialGoombaY = goomba.y;

    dayLayers = [
        makeLayer([starbot_clouds1_0, starbot_clouds1_1], 0.03, false),
        makeLayer([starbot_clouds2_0, starbot_clouds2_1], 0.05, false),
        makeLayer([starbot_clouds3_0, starbot_clouds3_1], 0.1, false),
        makeLayer([starbot_background0, starbot_background1], 0.3, false),
        makeLayer([starbot_frontground0, starbot_frontground1], 0.4, false)
    ];

    nightLayers = [
        makeLayer([blue_starbot_clouds1_0, blue_starbot_clouds1_1], 0.03, false),
        makeLayer([blue_starbot_clouds2_0, blue_starbot_clouds2_1], 0.05, false),
        makeLayer([blue_starbot_clouds3_0, blue_starbot_clouds3_1], 0.1, false),
        makeLayer([blue_starbot_background0, blue_starbot_background1], 0.3, false),
        makeLayer([blue_starbot_frontground0, blue_starbot_frontground1], 0.4, false)
    ];

    motoLayers = [
        makeLayer([moto_ground_0, moto_ground_1], 0.4, false),
        makeLayer([moto_sign_0, moto_sign_1], 0.4, true)
    ];

    initLayers(dayLayers);
    initLayers(nightLayers);
    initLayers(motoLayers);
}

// ===== Timeline =====
function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, {alpha: 0}, 0.5, {
                onComplete: function(twn:FlxTween) {
                    if (blackOverlay != null) {
                        remove(blackOverlay);
                        blackOverlay.destroy();
                        blackOverlay = null;
                    }
                }
            });

        case 20:
            showZone("MARIOZONE LOADED", -80);

        case 300:
            zonefondo.alpha = 0;
            zonefondo.visible = false;
            setGroup(marioGroup(), true);
            spikeActive = true;
            dad.x -= 1300;
            dad.y -= 130;
            boyfriend.x -= 200;
            boyfriend.y += 255;

        case 560:
            if (goomba != null) {
                goombaMoving = true;
                goombaTimer = 0;
                initialGoombaY = goomba.y;

                FlxTween.tween(goomba, {x: -3200}, 20, {
                    ease: FlxEase.sineInOut,
                    onComplete: function(twn:FlxTween) {
                        goombaMoving = false;
                        goomba.alpha = 0;
                    }
                });
            }

        case 832:
            spikeActive = false;
            setGroup(marioGroup(), false);
            setGroup(dayGroup(), true);
            if (starbot_vignette != null) starbot_vignette.alpha = 1;
            scrollMode = 1;

            boyfriend.y -= 210;
            boyfriend.x += 505;
            dad.y -= 250;

            showZone("STARBOTZONE LOADED", -40);

            dadFloating = true;
            dadTimer = 0;
            initialDadY = dad.y;

        case 1344:
            var offset:Float = 4200.0;
            slideAway(miguel_1, offset, 15);
            slideAway(miguel_2, offset, 15);
            slideAway(miguel_3, offset, 15);

        case 1632:
            setGroup(dayGroup(), false);
            setGroup(nightGroup(), true);
            scrollMode = 2;

        case 2176:
            dadFloating = false;
            dad.y = initialDadY;

        case 2282:
            scrollMode = 0;
            setGroup(nightGroup(), false);
            setGroup(finalGroup(), true);

            gf.x += 100;
            boyfriend.x -= 390;
            boyfriend.y -= 210;
            dad.y -= 570;
            dad.x += 300;

        case 3184:
            setGroup(finalGroup(), false);
            boyfriend.x += 10000;
            gf.x -= 10000;

        case 3440:
            boyfriend.x -= 10000;
            gf.x += 10000;
            dad.x = 12000;

        case 3472:
            boyfriend.x -= 103;
            boyfriend.y -= 40;
            moto_sign_0.x = moto_ground_0.x;
            moto_sign_1.x = moto_ground_1.x;
            moto_bg.alpha = 1;
            bg_star.alpha = 0.6;
            moto_sign_0.alpha = 0;
            moto_sign_1.alpha = 0;
            moto_ground_0.alpha = 1;
            moto_ground_1.alpha = 1;
            moto.alpha = 1;
            glitch.alpha = 1;
            scrollMode = 3;

            // Sembunyikan HUD
            try {
                healthBar.alpha = 0;
                healthBarBG.alpha = 0;
                iconP1.alpha = 0;
                iconP2.alpha = 0;
                scoreTxt.alpha = 0;
                accuracyTxt.alpha = 0;
                missesTxt.alpha = 0;
            } catch (e:Dynamic) {
                trace("Gagal menyembunyikan HUD: " + e);
            }

            showZone("MARIO MOTO LOADED", -80);

        case 3805:
            try {
                saveSongScore();
            } catch (e:Dynamic) {
                trace("saveSongScore tidak tersedia: " + e);
            }

        case 3812:
            try {
                System.openURL("https://yosoyaika.itch.io/starbot-zone");
            } catch (e:Dynamic) {
                trace("Gagal membuka URL: " + e);
            }
    }
}

// ===== Per frame (hanya kerja yang aktif) =====
function update(elapsed:Float) {
    if (spikeActive) {
        timer += elapsed * 2.0;

        if (r_spikeball != null) {
            var r_targetY:Float = r_spikeball.y + (Math.sin(timer + 20) * 30);
            r_spikeball.y = FlxMath.lerp(r_spikeball.y, r_targetY, elapsed * 6);
        }
        if (l_spikeball != null) {
            var l_targetY:Float = l_spikeball.y - (Math.sin(timer) * 30);
            l_spikeball.y = FlxMath.lerp(l_spikeball.y, l_targetY, elapsed * 6);
        }
    }

    if (dadFloating && dad != null) {
        dadTimer += elapsed;
        dad.y = initialDadY + Math.sin(dadTimer * 2) * 40;
    }

    if (goombaMoving && goomba != null) {
        goombaTimer += elapsed;
        goomba.y = initialGoombaY + Math.sin(goombaTimer * 2) * 35;
    }

    if (scrollMode == 1) {
        for (layer in dayLayers) moveLayerHorizontal(layer, elapsed, daySpeed);
    } else if (scrollMode == 2) {
        for (layer in nightLayers) moveLayerHorizontal(layer, elapsed, daySpeed);
    } else if (scrollMode == 3) {
        for (layer in motoLayers) moveLayerHorizontal(layer, elapsed, daySpeed);
    }
}
