import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

var dadBaseY:Float = 0;
var dadBaseX:Float = 0;
var dadSineTime:Float = 2;
var dadSineAmount:Float = 60;
var dadSineSpeed:Float = 4;
var bobFly:Bool = false;

public var timePassedTxt:FunkinText;
public var totalTimeTxt:FunkinText;
public var rankTxt:FunkinText;

var camTween:FlxTween = null;

// bgCam tidak ada di script ini, jadi diambil dari script stage (kalau ada)
var bgCam = null;

// Geser kamera (offset X dan Y), durasi dalam jumlah step
function geserKamera(offsetX:Float, offsetY:Float, durasiStep:Float, ?ease:Dynamic) {
    if (camTween != null) camTween.cancel();

    var dur = (Conductor.stepCrochet / 1000) * durasiStep;
    var awalX = camGame.targetOffset.x;
    var awalY = camGame.targetOffset.y;

    camTween = FlxTween.num(0, 1, dur, {
        ease: ease == null ? FlxEase.quadInOut : ease
    }, function(v:Float) {
        if (camGame == null || camGame.targetOffset == null) return;
        camGame.targetOffset.x = awalX + (offsetX - awalX) * v;
        camGame.targetOffset.y = awalY + (offsetY - awalY) * v;
    });
}

// Reset kalau restart / keluar lagu
function destroy() {
    if (camTween != null) camTween.cancel();
    camTween = null;

    // saat keluar/restart, camGame bisa sudah di-destroy duluan, jadi dicek dulu
    try {
        if (camGame != null && camGame.targetOffset != null) {
            camGame.targetOffset.x = 0;
            camGame.targetOffset.y = 0;
        }
    } catch (e:Dynamic) {}
}

function create() {
    // ambil bgCam dari script stage, kalau tidak ada dilewati (tidak error)
    try {
        if (stage != null && stage.stageScript != null)
            bgCam = stage.stageScript.get("bgCam");
    } catch (e:Dynamic) {
        bgCam = null;
    }

    if (bgCam != null)
        bgCam.zoom = 0.35;

    camGame.bgColor = 0x000000FF;
}

function postCreate() {
    camZooming = true;

    var customFont = Paths.font("Unutterable-Regular.otf");

    // ===== PENGATURAN TEKS =====
    var ukuranTeks:Int = 40;   // besar huruf
    var jarakBaris:Float = 45; // jarak antar baris
    var posX:Float = 20;       // jarak dari kiri layar
    var posYAwal:Float = 480;  // baris pertama (paling atas)

    // urutan dari atas ke bawah
    var daftarTeks = [missesTxt, scoreTxt, accuracyTxt, timePassedTxt, totalTimeTxt];

    var i:Int = 0;
    for (t in daftarTeks) {
        if (t != null) {
            t.fieldWidth = 600;
            t.setFormat(customFont, ukuranTeks, 0xFFFFFF);
            t.alignment = "left";
            t.x = posX;
            t.y = posYAwal + (i * jarakBaris);
            add(t);
            i++;
        }
    }

    dadBaseY = dad.y;
    dadBaseX = dad.x;

    FlxTween.tween(IDLE, {y: IDLE.y - 30}, 1.1, {
        ease: FlxEase.sineInOut,
        type: FlxTween.PINGPONG
    });
}

function startShake(duracion:Float) {
    camGame.shake(0.03, duracion);
}

function clockFloat() {
    FlxTween.tween(clockshine, {y: clockshine.y - 90}, 3, {
        ease: FlxEase.sineInOut,
        type: FlxTween.PINGPONG
    });
}

function update(elapsed:Float) {
    if (bobFly) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
        dad.x = dadBaseX + Math.cos(dadSineTime / 2) * 1.5 * dadSineAmount;
        dad.angle = Math.cos(dadSineTime / 2) * dadSineAmount / 50;
    }
}

function stepHit(step:Int) {
    // KAMERA NAIK + GESER X, LALU KEMBALI
    if (curStep == 336) {
        geserKamera(150, -1950, 8);
    }

    if (curStep == 443) {
        geserKamera(0, 0, 8); // X dan Y kembali ke default
    }

    if (curStep == 448) {
        isTimerLocked = true;
    }

    if (curStep == 576) {
        FlxTween.tween(act1, {alpha: 0.8}, 0.3);
    }

    if (curStep == 640) {
        FlxTween.tween(act1, {alpha: 0}, 1);
    }

    if ([1456, 2736, 4544].contains(curStep)) {
        FlxTween.tween(fondo, {alpha: 0.3}, 1.7);
        FlxTween.tween(camera, {zoom: camera.zoom + 0.6}, 1.7, {ease: FlxEase.quintIn});
    }

    if ([1472, 2752].contains(curStep)) {
        fondo.alpha = 0;
        fondo_blue.alpha = 1;
        startShake(0.2);
    }

    if ([1728, 3264].contains(curStep)) {
        fondo.alpha = 1;
        fondo_blue.alpha = 0;
    }

    if (curStep == 1720) {
        FlxTween.tween(camGame.scroll, {y: camGame.scroll.y - 1600}, 0.8, {ease: FlxEase.quintIn});
    }

    if (curStep == 1728) {
        FlxTween.tween(act2, {alpha: 0.8}, 0.3);
        gf.x = 220;
        gf.y = 212;
        camGame.scroll.x = 728;
    }

    if (curStep == 1792) {
        FlxTween.tween(act2, {alpha: 0}, 1);
    }

    if (curStep == 2112) {
        FlxTween.tween(luz, {alpha: 1}, 0.5);
        FlxTween.tween(fondo, {alpha: 0.5}, 0.5);
    }

    if (curStep == 2352) {
        FlxTween.tween(luz, {alpha: 0}, 1);
        FlxTween.tween(fondo, {alpha: 1}, 1);
    }

    if ([3008, 3072, 3136, 3200].contains(curStep)) {
        reloj.alpha = 1;
    }

    if ([3009, 3073, 3137, 3201].contains(curStep)) {
        FlxTween.tween(reloj, {alpha: 0}, 0.2);
    }

    if (curStep == 3256) {
        FlxTween.tween(camGame.scroll, {x: camGame.scroll.x + 820}, 0.8, {ease: FlxEase.quintIn});
    }

    if (curStep == 3264) {
        gf.x = 750;
        gf.y = 512;
    }

    if (curStep == 3328) {
        muelto.alpha = 1;
        dad.x = dad.x + 1500;
    }

    if (curStep == 3392) {
        FlxTween.tween(camGame.scroll, {x: 1602}, 1.6, {ease: FlxEase.quartInOut});
        FlxTween.tween(camGame.scroll, {y: 571}, 1.6, {ease: FlxEase.quartInOut});
    }

    if (curStep == 3398) {
        FlxTween.tween(dad, {x: dad.x - 1500}, 0.7, {
            onComplete: function(t:FlxTween) {
                dad.playAnim("idle");
            }
        });
    }

    if (curStep == 3408) {
        FlxTween.tween(act3, {alpha: 0.8}, 0.3);
    }

    if (curStep == 3472) {
        FlxTween.tween(act3, {alpha: 0}, 1);
    }

    if (curStep == 3920) {
        FlxTween.tween(CORRE, {x: CORRE.x - 1500}, 23);
    }

    // PLANKTON MECHANIC
    if ([3552, 3584, 3688, 3752, 3816, 3880, 4208, 4272, 4336, 4416].contains(curStep)) {
        FlxTween.tween(dad, {x: dad.x - 7000}, 0.5, {
            onComplete: function(t:FlxTween) {
                dad.x = -226;
            }
        });
    }

    if (curStep == 4560) {
        // disembunyikan saja, tidak di-destroy (destroy sprite besar bisa bikin hitch)
        for (s in [muelto, fondo, fondo_blue]) {
            FlxTween.cancelTweensOf(s);
            s.alpha = 0;
            s.visible = false;
        }

        fondo_final.alpha = 1;
        clockshine.alpha = 1;
        colina_2.alpha = 1;
        colina_1.alpha = 1;
        cielo.alpha = 1;
        startShake(0.2);

        bobFly = true;

        gf.x = -910;
        gf.y = 212;
    }

    if (curStep == 4808) {
        FlxTween.tween(camera, {zoom: camera.zoom + 0.8}, 0.8, {ease: FlxEase.quintIn});
    }

    if (curStep == 5376) {
        FlxTween.tween(cielo, {alpha: 0.3}, 1.7);
        FlxTween.tween(camera, {zoom: camera.zoom + 0.8}, 1.7, {ease: FlxEase.quintIn});
    }

    // ELEGIDO
    if (curStep == 4780) {
        yo.alpha = 0.5;
    }

    if (curStep == 4784) {
        soy.alpha = 0.5;
    }

    if (curStep == 4795) {
        el.alpha = 0.5;
        spongesoul.alpha = 1;
    }

    if (curStep == 4796) {
        spongesoul.playAnim("idle");
    }

    if (curStep == 4798) {
        elegido.alpha = 0.5;
    }

    if (curStep == 4816) {
        yo.alpha = 0;
        soy.alpha = 0;
        el.alpha = 0;
        elegido.alpha = 0;
        IDLE.alpha = 1;
        spongesoul.alpha = 0;
        boyfriend.cameraOffset.y = boyfriend.cameraOffset.y - 150;

        FlxTween.tween(clockshine, {y: clockshine.y - 1700}, 3, {ease: FlxEase.quadInOut});
    }

    if (curStep == 4864) {
        clockFloat();
    }
}