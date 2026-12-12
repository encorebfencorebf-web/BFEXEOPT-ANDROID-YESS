// Versi ringan untuk HP RAM 2GB / chipset rendah
// - Kode Discord dihapus (sudah dimatikan, tapi import & fungsinya tetap memakan memori)
// - Tidak ada fungsi update(): goyangan kamera memakai 1 panggilan shake saja
// - Tween goyang (PINGPONG) dihentikan setelah objek jatuh, sebelumnya jalan terus selamanya
// - Objek yang sudah selesai dipakai di-kill() supaya tidak digambar/diproses lagi

var blackOverlay;
public var nick:FlxSprite;

function postCreate() {
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);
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

// Objek jatuh + bergoyang. Setelah selesai: goyang dihentikan dan objek dimatikan.
function dropObject(obj:FlxSprite, targetY:Float, ang:Float, doShake:Bool) {
    if (obj == null) return;

    if (doShake) FlxG.camera.shake(0.005, 10);   // sekali saja, durasi = lama jatuh

    var wobble = FlxTween.tween(obj, {x: obj.x - 7}, 0.05, {type: FlxTween.PINGPONG});

    FlxTween.tween(obj, {y: targetY, angle: ang}, 10, {
        ease: FlxEase.quintIn,
        onComplete: function(twn:FlxTween) {
            wobble.cancel();
            obj.kill();
        }
    });
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 3:
            FlxTween.tween(sky, {y: sky.y + 400}, 1);

        case 80:
            FlxTween.tween(sky, {y: sky.y - 400}, 3, {ease: FlxEase.quintOut});

        case 1544:
            dropObject(front_left, front_left.y + 8000, 25, true);

        case 1720:
            dropObject(front_right, front_right.y + 8000, -38, true);

        case 2032:
            dropObject(back_right, back_right.y + 8000, -41, true);

        case 2182:
            sky_nosun.alpha = 1;
            sky.kill();

        case 2236:
            // tujuan Y tetap memakai front_left seperti script aslimu
            dropObject(back_left, front_left.y + 8000, 90, true);

        case 2600:
            dropObject(acantilado, acantilado.y + 8000, 0, true);
            dropObject(mountain_1, mountain_1.y + 8000, 0, false);
            dropObject(mountain_2, mountain_2.y + 8000, 0, false);

        case 2680:
            FlxTween.tween(sky_nosun, {y: sky_nosun.y + 400}, 3, {ease: FlxEase.quintOut});

        case 2875:
            sky_nosun.kill();
            middle.kill();
            sim_sky.alpha = 1;
            sim_middle.alpha = 1;
            sim_sun.alpha = 1;
    }
}
