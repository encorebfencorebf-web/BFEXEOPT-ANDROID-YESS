//Script by Aika and Chezzar
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import Sys;
import sys.FileSystem;
import openfl.display.BitmapData;
import haxe.Json;
import Reflect;
import funkin.savedata.FunkinSave;

var randomSpritesData:Dynamic = null;
var blackOverlay:FlxSprite;

/* [dihapus] */
/* [dihapus] */
/* [dihapus] */
/* [dihapus] */
/* [dihapus] */
var bloomingTween:FlxTween = null;
var curblooming:Float = 1;
var bgBeat:Bool = false;
var bloomToBeat = 4;
var beatInterval:Int = 1;
var msg;
var letters:Bool = false;
var galletaMaria:Bool = false;
var lastSpriteName:String = "";
var lastPositionIndex:Int = -1;
var jumpscare:FlxSprite = null;
var isShiny:Bool = false;
public var curSpeed:Float = 1;

function onSongEnd() {updateSpeed(1);}

function updateSpeed(speed:Float)
    FlxG.timeScale = inst.pitch = vocals.pitch = speed;

// Hapus sprite dengan aman: batalkan tween dulu supaya tidak menyentuh sprite yang sudah di-destroy
function killSprite(spr:FlxSprite) {
    if (spr == null || !spr.exists) return;
    FlxTween.globalManager.cancelTweensOf(spr);
    FlxTween.globalManager.cancelTweensOf(spr.scale);
    remove(spr);
    spr.destroy();
}

function create() {
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */

    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */
    /* [dihapus] */

    /* [dihapus] */
    /* [dihapus] */

    // Parse JSON dengan aman (file hilang / rusak tidak bikin crash)
    var rawJson:String = Assets.getText(Paths.json('config/antibioticos'));
    if (rawJson != null) {
        try {
            randomSpritesData = Json.parse(rawJson);
        } catch (e:Dynamic) {
            trace("antibioticos.json error: " + e);
            randomSpritesData = null;
        }
    }

    /* [dihapus] */

    /* [dihapus] */

    var scoreparacetamol = FunkinSave.getSongHighscore('paracetamol', 'hard');

    if (FlxG.random.int(1, 12) == 1 && scoreparacetamol.score != 0) {
        /* [dihapus] */
        /* [dihapus] */

        msg = new FlxText(0, FlxG.height / 2 - 50, FlxG.width, "YOU GOT PARACETAMOL SHINY!");
        msg.setFormat(null, 48, FlxColor.WHITE, "center");
        msg.scrollFactor.set(0, 0);
        add(msg);
        msg.y -= 400;

        isShiny = true;
    }
}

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
}

function flashLuzroja() {
    luzroja.alpha = 1;
    FlxTween.tween(luzroja, {alpha: 0}, 0.5, {ease: FlxEase.quadOut});
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 64:
            blackblack.alpha = 0;
            bgBeat = true;
            bloomToBeat = 5;
            beatInterval = 2;

        case 256:
            bgBeat = true;
            bloomToBeat = 5;
            beatInterval = 1;

        case 192, 384:
            bgBeat = false;
            /* [dihapus] */
            /* [dihapus] */
            /* [dihapus] */

        case 1187:
            perla.alpha = 1;
            FlxTween.tween(perla, {y: -40}, 3, {ease: FlxEase.quadOut});

        case 1224:
            perla.alpha = 0;

        case 1227:
            paracetamol.alpha = 0;
            suelo.alpha = 1;

            // Wallpaper (hanya ada di Windows). Dibungkus try/catch + cek null supaya tidak crash
            var appData:String = Sys.getEnv("AppData");
            var userPath:String = (appData != null) ? appData + "\\Microsoft\\Windows\\Themes\\TranscodedWallpaper" : "";
            var wallpaperOK:Bool = false;

            if (userPath != "" && FileSystem.exists(userPath) && FlxG.save.data.priv == false) {
                try {
                    var bgBitmap:BitmapData = BitmapData.fromFile(userPath);
                    if (bgBitmap != null) {
                        laptop.loadGraphic(bgBitmap);

                        laptop.scale.set(
                            (1280 / laptop.frameWidth) * 2.55,
                            (720 / laptop.frameHeight) * 2.55
                        );

                        laptop.x -= 1100;
                        laptop.y -= 350;

                        laptop.updateHitbox();
                        wallpaperOK = true;
                    }
                } catch (e:Dynamic) {
                    trace("Wallpaper gagal dimuat: " + e);
                }
            }

            if (!wallpaperOK) {
                laptop.x -= 550;
                laptop.y -= 250;
                laptop.loadGraphic(Paths.image('stages/paracetamol/laptop_default'));
            }

            laptop.scrollFactor.set(0, 0);
            bar.scrollFactor.set(0, 0);
            laptop.alpha = 1;
            laptop.color = 0xFF0000;
            /* [dihapus] */
            bar.alpha = 1;
            bar.cameras = [camHUD];

        // 1232 dulu ditulis dua kali (case kedua tidak pernah jalan), sekarang digabung
        case 1232:
            boyfriend.y = 800;
            boyfriend.x = 1800;
            dad.y = 480;
            dad.x = 500;
            boyfriend.cameraOffset.x += 400;
            boyfriend.cameraOffset.y += 50;
            flashLuzroja();

        case 1244, 1256, 1268, 1280, 1292, 1304, 1316:
            flashLuzroja();

        case 1328:
            galletaMaria = true;
            dad.cameraOffset.y -= 150;

        case 1428:
            /* [dihapus] */
            bgBeat = true;

        case 1536:
            galletaMaria = false;

        case 1552:
            bgBeat = false;
            FlxTween.tween(bar, {alpha: 0}, 1, {ease: FlxEase.quadOut});
            FlxTween.num(0.0, 1.0, 2.5, {ease: FlxEase.linear}, function(v:Float) {
                /* [dihapus] */
            });

        case 1640:
            dad.y = 200;
            apendicitis.alpha = 1;
            apendicitis.scrollFactor.set(0, 0);
            letters = true;

        case 1896:
            FlxTween.tween(apendicitis, {alpha: 0}, 1, {ease: FlxEase.quadOut});
            p1.alpha = 1;
            p2.alpha = 1;
            p3.alpha = 1;
            p4.alpha = 1;

        case 1904:
            letters = false;

        case 2032:
            FlxTween.tween(p1, {y: -500}, 3, {ease: FlxEase.sineOut});
            FlxTween.tween(luzroja, {alpha: 0.7}, 0.8, {type: FlxTween.PINGPONG, ease: FlxEase.sineInOut});

        case 2064:
            FlxTween.tween(p2, {y: -450}, 3, {ease: FlxEase.sineOut});

        case 2096:
            FlxTween.tween(p3, {y: -150}, 3, {ease: FlxEase.sineOut});

        case 2128:
            FlxTween.tween(p4, {y: -50}, 3, {ease: FlxEase.sineOut});

        case 2160:
            FlxTween.globalManager.cancelTweensOf(luzroja);
            luzroja.alpha = 0;
            /* [dihapus] */
            /* [dihapus] */

        case 2192:
            /* [dihapus] */

        case 2224:
            /* [dihapus] */
            /* [dihapus] */

        case 2240:
            /* [dihapus] */
            /* [dihapus] */

        case 2256:
            /* [dihapus] */

        case 2272:
            /* [dihapus] */

        case 2292:
            /* [dihapus] */

        case 2296:
            /* [dihapus] */
            /* [dihapus] */

        case 2300:
            /* [dihapus] */

        case 2304:
            /* [dihapus] */
            /* [dihapus] */

        case 2308:
            /* [dihapus] */

        case 2312:
            /* [dihapus] */
            /* [dihapus] */

        case 2316:
            /* [dihapus] */

        case 2320:
            /* [dihapus] */
            /* [dihapus] */

        case 2333:
            /* [dihapus] */
            /* [dihapus] */

        case 2344:
            /* [dihapus] */

        case 2328:
            /* [dihapus] */

        case 2352:
            /* [dihapus] */

        case 2356:
            /* [dihapus] */
            /* [dihapus] */

        case 2360:
            /* [dihapus] */

        case 2364:
            /* [dihapus] */
            /* [dihapus] */

        case 2368:
            /* [dihapus] */

        case 2372:
            /* [dihapus] */
            /* [dihapus] */

        case 2376:
            /* [dihapus] */

        case 2380:
            /* [dihapus] */
            /* [dihapus] */

        // gambar jumpscare dimuat lebih awal (tidak terlihat) supaya tidak patah saat muncul
        case 2384:
            if (jumpscare == null) {
                jumpscare = new FlxSprite().loadGraphic(Paths.image('stages/paracetamol/parajump'));
                jumpscare.scrollFactor.set(0, 0);
                jumpscare.setGraphicSize(FlxG.width, FlxG.height);
                jumpscare.updateHitbox();
                jumpscare.screenCenter();
                jumpscare.alpha = 0;
                jumpscare.cameras = [camHUD];
                add(jumpscare);
            }

        case 2390:
            /* [dihapus] */
            if (jumpscare != null) jumpscare.alpha = 1;
            FlxG.camera.shake(0.008, 1000);

        case 2392:
            if (jumpscare != null) {
                remove(jumpscare);
                jumpscare.destroy();
                jumpscare = null;
            }
            FlxG.camera.shake(0, 0, null, true);

        case 2416:
            dad.y += 150;

        case 2431:
            p1.alpha = 0;
            p2.alpha = 0;
            p3.alpha = 0;
            p4.alpha = 0;
            pmove.alpha = 1;
            pmove.playAnim("move");

        case 2688:
            suelo.alpha = 0;
            pmove.alpha = 0;
            paracetamol.alpha = 1;
            laptop.alpha = 0;
            dad.x = 100;
            dad.y = 0;
            boyfriend.x = 1600;
            boyfriend.y = 580;
            dad.cameraOffset.y = -50;

        case 2768:
            boyfriend.cameraOffset.x = -500;
            boyfriend.cameraOffset.y = -300;

        case 2832:
            blackblack.alpha = 1;
            boyfriend.visible = false;
            dad.visible = false;
            paracetamol.alpha = 0;

        case 2855:
            curSpeed = 1;
    }
}

function onSongStart() {
    if (blackOverlay != null) {
        FlxTween.tween(blackOverlay, {alpha: 0}, 1.5, {
            onComplete: function(twn:FlxTween) {
                if (blackOverlay != null) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                    blackOverlay = null;
                }
            }
        });
    }

    if (msg != null) {
        FlxG.sound.play(Paths.sound("paracetamol_shiny"));
        FlxTween.tween(msg, {alpha: 0}, 5, {
            onComplete: function(twn:FlxTween) {
                if (msg != null) {
                    remove(msg);
                    msg.destroy();
                    msg = null;
                }
            }
        });
    }

    if (isShiny) {
        var hudIndex:Int = FlxG.cameras.list.indexOf(camHUD);

        if (hudIndex > 0) {
            var camVideo = FlxG.cameras.list[hudIndex - 1];

            if (camVideo != camGame) {
                /* [dihapus] */
            }
        }
    }
}

function spawnRandomSprite() {
    // Jangan spawn kalau data JSON tidak valid
    if (randomSpritesData == null || randomSpritesData.sprites == null || randomSpritesData.positions == null) return;

    var spriteNames:Array<String> = Reflect.fields(randomSpritesData.sprites);
    if (spriteNames.length == 0) return;

    var positions:Array<Dynamic> = randomSpritesData.positions;
    if (positions.length == 0) return;

    var randomSpriteName:String;
    do {
        randomSpriteName = FlxG.random.getObject(spriteNames);
    } while (spriteNames.length > 1 && randomSpriteName == lastSpriteName);
    lastSpriteName = randomSpriteName;

    var spriteData = Reflect.field(randomSpritesData.sprites, randomSpriteName);

    var randomPosIndex:Int;
    do {
        randomPosIndex = FlxG.random.int(0, positions.length - 1);
    } while (positions.length > 1 && randomPosIndex == lastPositionIndex);
    lastPositionIndex = randomPosIndex;

    var randomPos = positions[randomPosIndex];
    var spr = new FlxSprite();
    var path:String = "stages/paracetamol/antibioticos/" + randomSpriteName;
    var isAquello:Bool = randomSpriteName == "aquello";

    if (spriteData.has_anim == true) {
        // Tanpa cache: tiap sprite memegang atlas sendiri, jadi destroy() tidak merusak sprite lain
        spr.frames = Paths.getSparrowAtlas(path);
        spr.animation.addByPrefix("idle", "idle", 24, true);
        spr.animation.play("idle");
    } else {
        spr.loadGraphic(Paths.image(path));
    }

    if (isAquello) {
        spr.x = -10000;
        spr.y = 100;
    } else {
        spr.x = randomPos.x;
        spr.y = randomPos.y;
    }

    var finalScale:Float = spriteData.scale != null ? spriteData.scale : 1;

    // origin 0,0: sprite membesar dari pojok kiri atas, hasilnya sama seperti updateHitbox()
    spr.origin.set(0, 0);
    spr.offset.set(0, 0);
    spr.scale.set(0.05, 0.05);
    spr.alpha = 0;

    insert(members.indexOf(laptop) + 1, spr);

    // popup
    FlxTween.tween(spr, {alpha: 1}, 0.08);
    FlxTween.tween(spr.scale, {x: finalScale * 1.15, y: finalScale * 1.15}, 0.12, {
        ease: FlxEase.quadOut,
        onComplete: function(_) {
            if (spr != null && spr.exists)
                FlxTween.tween(spr.scale, {x: finalScale, y: finalScale}, 0.08, {ease: FlxEase.quadInOut});
        }
    });

    if (isAquello) {
        FlxTween.tween(spr, {x: 10000}, 2, {
            startDelay: 1.5,
            ease: FlxEase.quadIn,
            onComplete: function(_) {
                killSprite(spr);
            }
        });
    } else {
        FlxTween.tween(spr.scale, {x: finalScale * 1.1, y: finalScale * 1.1}, 0.08, {
            startDelay: 2,
            ease: FlxEase.quadOut,
            onComplete: function(_) {
                if (spr == null || !spr.exists) return;

                FlxTween.tween(spr.scale, {x: 0.05, y: 0.05}, 0.12, {
                    ease: FlxEase.quadIn,
                    onComplete: function(_) {
                        killSprite(spr);
                    }
                });
                FlxTween.tween(spr, {alpha: 0}, 0.12);
            }
        });
    }
}

function beatHit(curBeat:Int) {
    if (bgBeat && curBeat % beatInterval == 0) {
        if (bloomingTween != null) bloomingTween.cancel();

        setBlooming(bloomToBeat);

        bloomingTween = FlxTween.num(bloomToBeat, 1, 0.5, {ease: FlxEase.quadOut}, function(val:Float) {
            setBlooming(val);
        });
    }

    if (letters && curBeat % 2 == 0)
        apendicitis.playAnim("letters");

    if (galletaMaria && FlxG.random.bool(30))
        spawnRandomSprite();
}

function setBlooming(blooming_effect:Float) {
    /* [dihapus] */
    /* [dihapus] */
    curblooming = blooming_effect;
}

function update(elapsed:Float) {
    if (curSpeed < 0.1) curSpeed = 0.1;
    else if (curSpeed > 2) curSpeed = 2;
}

function destroy() {
    FlxG.timeScale = 1;
    FlxG.sound.muted = false;
}
