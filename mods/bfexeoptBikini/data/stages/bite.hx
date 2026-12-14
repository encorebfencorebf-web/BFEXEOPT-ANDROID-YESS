import flixel.util.FlxGradient;
import flixel.util.FlxStringUtil;

// faktor resize spritesheet (0.4 = 40%). Ubah ke 1 kalau gambarnya belum di-resize.
var RESIZE:Float = 0.4;

var bar:FlxCamera;
var youtubeBar:FlxSprite;
var youtubeTrack:FlxSprite;
var youtubeGradient:FlxSprite;
var youtubePause:FlxSprite;
var youtubeSkip:FlxSprite;
var youtubeVolume:FlxSprite;
var youtubeTime:FunkinText;
var josejuanlike:FlxSprite;
var blackOverlay:FlxSprite;

var member0OriginalX:Float;
var boyfriendOriginalX:Float;
var leftDoorDown:Bool = false;
var rightDoorDown:Bool = false;
var leftDoorMoving:Bool = false;
var rightDoorMoving:Bool = false;

// cache karakter supaya tidak lookup berulang
var char0;
var char2;
var char3;
var char4;

// progress bar & waktu
var songLen:Float = 0;
var totalStr:String = "";
var lastSec:Int = -1;
var barWidth:Float = 1226;

// Kunci kamera selama karakter digeser
var camLocked:Bool = false;
var camLockX:Float = 0;
var camLockY:Float = 0;

function lockCamera() {
    try {
        camLockX = camFollow.x;
        camLockY = camFollow.y;
        camLocked = true;
    } catch (e:Dynamic) {
        trace("lockCamera gagal: " + e);
    }
}

function unlockCamera() {
    camLocked = false;
}

function onCameraMove(event) {
    if (camLocked) event.cancel();
}

// Perbesar sprite hasil resize + kompensasi posisi (rumus sama seperti script Python):
// scale = scale_lama / RESIZE
// x = x_lama + (W_asli - W_resize) / 2
// y = y_lama + (H_asli - H_resize) / 2
function fixResize(spr:FlxSprite, baseScale:Float, baseX:Float, baseY:Float) {
    var w:Float = spr.frameWidth;
    var h:Float = spr.frameHeight;
    spr.scale.set(baseScale / RESIZE, baseScale / RESIZE);
    spr.x = baseX + (w / RESIZE - w) / 2;
    spr.y = baseY + (h / RESIZE - h) / 2;
}

function setChar(c, show:Bool) {
    c.alpha = show ? 1 : 0;
    c.visible = show;
}

function postCreate() {
    char0 = strumLines.members[0].characters[0];
    char2 = strumLines.members[2].characters[0];
    char3 = strumLines.members[3].characters[0];
    char4 = strumLines.members[4].characters[0];

    member0OriginalX = char0.x;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    // spritesheet yang sudah di-resize: scale 0.8 -> 0.8 / 0.4 = 2
    josejuanlike = new FlxSprite();
    josejuanlike.frames = Paths.getSparrowAtlas('josejuanlike');
    josejuanlike.animation.addByPrefix('josejuan', 'josejuan', 24, false);
    josejuanlike.cameras = [camHUD];
    josejuanlike.scrollFactor.set(0, 0);
    fixResize(josejuanlike, 0.8, 0, camHUD.downscroll ? -580 : 180);
    josejuanlike.screenCenter(FlxAxes.X);
    josejuanlike.alpha = 0;
    josejuanlike.visible = false;
    add(josejuanlike);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;
    scoreTxt.alpha = 0;
    accuracyTxt.alpha = 0;
    missesTxt.alpha = 0;

    bar = new FlxCamera(0, 0, FlxG.width, FlxG.height);
    bar.bgColor = 0x00000000;
    FlxG.cameras.add(bar, false);

    youtubeGradient = FlxGradient.createGradientFlxSprite(FlxG.width, 100, [0x00000000, 0xA4000000], 1, 90);
    youtubeGradient.setPosition(0, 620);
    youtubeGradient.cameras = [bar];
    add(youtubeGradient);

    var barX:Float = (FlxG.width - barWidth) / 2;

    // track & bar dibuat dari sprite 1x1 (lebih ringan dari FlxBar)
    youtubeTrack = new FlxSprite(barX, 675).makeGraphic(1, 1, 0x50FFFFFF);
    youtubeTrack.origin.set(0, 0);
    youtubeTrack.scale.set(barWidth, 3);
    youtubeTrack.cameras = [bar];
    add(youtubeTrack);

    youtubeBar = new FlxSprite(barX, 675).makeGraphic(1, 1, 0xFFFF0000);
    youtubeBar.origin.set(0, 0);
    youtubeBar.scale.set(0, 3);
    youtubeBar.cameras = [bar];
    add(youtubeBar);

    // ikon: scale 0.65 -> 0.65 / 0.4 = 1.625
    youtubePause = new FlxSprite().loadGraphic(Paths.image('china/pause'));
    fixResize(youtubePause, 0.65, 0, 650);
    youtubePause.cameras = [bar];
    add(youtubePause);

    youtubeSkip = new FlxSprite().loadGraphic(Paths.image('china/skip'));
    fixResize(youtubeSkip, 0.65, 60, 650);
    youtubeSkip.cameras = [bar];
    add(youtubeSkip);

    youtubeVolume = new FlxSprite().loadGraphic(Paths.image('china/volume'));
    fixResize(youtubeVolume, 0.65, 120, 650);
    youtubeVolume.cameras = [bar];
    add(youtubeVolume);

    songLen = inst.length;
    totalStr = FlxStringUtil.formatTime(songLen / 1000);

    youtubeTime = new FunkinText(210, 687, 0, "", 20, false);
    youtubeTime.text = '0:00 / ' + totalStr;
    youtubeTime.font = Paths.font('Roboto-Regular.ttf');
    youtubeTime.cameras = [bar];
    add(youtubeTime);

    // karakter disembunyikan (alpha 0 + visible false supaya tidak digambar)
    setChar(char0, false);
    setChar(char2, false);
    setChar(char3, false);
    setChar(char4, false);
    setChar(strumLines.members[5].characters[0], false);
    setChar(strumLines.members[6].characters[0], false);

    bite_door_l.visible = false;
    bite_door_r.visible = false;
}

function postUpdate(elapsed:Float) {
    if (camLocked) {
        camFollow.x = camLockX;
        camFollow.y = camLockY;
    }

    if (songLen <= 0) return;

    var pos:Float = FlxMath.bound(Conductor.songPosition, 0, songLen);
    youtubeBar.scale.x = barWidth * (pos / songLen);

    // teks hanya diperbarui saat detik berganti
    var sec:Int = Std.int(pos / 1000);
    if (sec != lastSec) {
        lastSec = sec;
        youtubeTime.text = FlxStringUtil.formatTime(sec) + ' / ' + totalStr;
    }
}

function opencloseDoor(side:String) {
    var duration:Float = (Conductor.stepCrochet / 1000) * 4;

    switch (side.toLowerCase()) {
        case "left":
            if (leftDoorMoving) return;

            leftDoorMoving = true;
            bite_door_l.visible = true;
            var leftTargetY:Float = bite_door_l.y + (leftDoorDown ? -1500 : 1500);

            FlxTween.tween(bite_door_l, { y: leftTargetY }, duration, {
                ease: FlxEase.linear,
                onComplete: function(twn:FlxTween) {
                    leftDoorDown = !leftDoorDown;
                    leftDoorMoving = false;
                    if (!leftDoorDown) bite_door_l.visible = false;
                }
            });

        case "right":
            if (rightDoorMoving) return;

            rightDoorMoving = true;
            bite_door_r.visible = true;
            var rightTargetY:Float = bite_door_r.y + (rightDoorDown ? -1500 : 1500);

            FlxTween.tween(bite_door_r, { y: rightTargetY }, duration, {
                ease: FlxEase.linear,
                onComplete: function(twn:FlxTween) {
                    rightDoorDown = !rightDoorDown;
                    rightDoorMoving = false;
                    if (!rightDoorDown) bite_door_r.visible = false;
                }
            });

        default:
            trace('opencloseDoor: use "left" or "right".');
    }
}

function jumpscare(show:Bool) {
    if (show) {
        bobscare.alpha = 1;
        black.alpha = 1;
        bobscare.playAnim("Jumpscare", true);
    } else {
        bobscare.alpha = 0;
        black.alpha = 0;
        bobscare.animation.stop();
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                    blackOverlay = null;
                }
            });

        case 30:
            josejuanlike.visible = true;
            josejuanlike.alpha = 1;
            josejuanlike.animation.play("josejuan", true);

        case 92:
            fnab_title.alpha = 1;
            FlxTween.tween(fnab_title, { alpha: 0 }, 3);

        case 160:
            help_wanted.alpha = 1;
            FlxTween.tween(help_wanted, { alpha: 0 }, 3);

        case 192:
            black.alpha = 1;
            FlxTween.tween(black, { alpha: 0 }, 3);

        case 247, 312, 314, 316, 384, 400, 416, 432, 442, 443, 444, 640, 3164, 3230, 3231, 3232, 3234, 3236, 3238, 3240, 3242, 3244, 3246, 3752, 3754, 3756, 3824, 3840, 3856, 3872, 3882, 3883, 3884, 3944:
            jumpscare(true);

        case 256, 320, 386, 402, 418, 434, 448, 650, 3168, 3252, 3760, 3826, 3842, 3858, 3874, 3888:
            jumpscare(false);

        case 248:
            setChar(char0, true);

        case 738:
            lockCamera();
            FlxTween.tween(char0, { x: member0OriginalX + 600 }, 2, { ease: FlxEase.quadIn });

        case 747:
            boyfriendOriginalX = boyfriend.x;
            FlxTween.tween(boyfriend, { x: boyfriendOriginalX + 1660 }, 2, { ease: FlxEase.quadInOut });

        case 760:
            boyfriend.flipX = !boyfriend.flipX;

        case 764:
            bite_bg_r.alpha = 1;
            opencloseDoor("right");

        case 768:
            setChar(char0, false);
            setChar(char2, true);
            char2.x -= 500;

        case 769:
            FlxTween.tween(char2, { x: char2.x + 500 }, 1, { ease: FlxEase.quadOut });

        case 770:
            bite_bg_r.alpha = 0;

        case 1216:
            FlxTween.tween(char2, { x: char2.x - 1000 }, 2, { ease: FlxEase.quadIn });

        case 1244:
            bite_bg_l.alpha = 1;
            opencloseDoor("left");

        case 1250:
            bite_bg_l.alpha = 0;

        case 1272:
            camera.alpha = 1;
            camera.animation.finishCallback = function(animName:String) {
                if (animName == "cameraFlip") {
                    camera.playAnim("cameraLoop", true);
                }
            };
            camera.playAnim("cameraFlip", true);

        case 1276:
            camara_bg.alpha = 1;

        case 1280:
            setChar(char2, false);

        case 1786:
            setChar(char3, true);
            pissScare.alpha = 1;
            camara_bg.alpha = 0;
            camera.alpha = 0;

        case 1792, 1824, 1936:
            pissScare.alpha = 0;

        case 1820, 1920:
            pissScare.alpha = 1;

        case 2300:
            opencloseDoor("right");
            opencloseDoor("left");

        case 2304:
            setChar(char3, true);
            FlxTween.tween(char3, { alpha: 0 }, 1, {
                onComplete: function(twn:FlxTween) {
                    char3.visible = false;
                }
            });

        case 2336:
            setChar(char4, true);
            var originalX:Float = char4.x;
            char4.x = originalX - 450;
            FlxTween.tween(char4, { x: originalX }, 10);

        case 2492:
            garyScare.alpha = 1;

        case 2496:
            garyScare.alpha = 0;

        case 3136:
            FlxTween.tween(boyfriend, { x: boyfriendOriginalX }, 2, { ease: FlxEase.quadInOut });

        case 3138:
            boyfriend.flipX = !boyfriend.flipX;

        case 3144:
            unlockCamera();

        case 3165:
            setChar(char4, false);
            char0.x = member0OriginalX;
            setChar(char0, true);

        case 3952:
            end.alpha = 1;
    }
}