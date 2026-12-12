// objek stage/karakter diambil lewat pencarian aman (lihat findAll), bukan variabel otomatis engine
var v_heaven;
var v_bg;
var v_floor;
var v_truck;
var v_sign;
var v_mic;
var v_wawario;
var v_wawaluigi;
var v_bigbob;
var v_dad;
var v_bf;

var originalYwario: Float;
var originalYwaluigi: Float;
var originalYbigbob: Float;
var stepCount: Int = 0;
var nextDirection: Bool = false;
var falso;
var titan;
var originalYtitan: Float;
var originalXfalso: Float;
var camStrumChat:FlxCamera;
var camStrumFalso:FlxCamera;
var camStrumTitan:FlxCamera;

// alpha karakter = 0 tidak jalan di 0.1.0, jadi karakter disembunyikan lewat visible
// dan dijaga tiap frame di update() sampai step 4.
var charsHidden:Bool = true;



// ===== BOBSELFER (optimasi maksimal) =====
// - Hanya MAX_BOBSELFERS bobselfer (dipilih acak) yang dimuat, SEKALI di awal (saat loading).
//   Naikkan angkanya kalau HP kuat dan mau lebih bervariasi, turunkan kalau HP lemah.
// - Tiap bobselfer punya sprite sendiri dengan animasi yang dibuat SEKALI di awal.
//   Saat muncul hanya tinggal ditampilkan: tidak ada baca file, tidak ada sprite baru,
//   tidak ada pembuatan animasi baru, jadi tidak ada drop FPS.
// - Sprite yang sedang tidak tampil dimatikan (visible=false, active=false) supaya
//   tidak ikut digambar maupun di-update.
// - Spritesheet sudah di-resize 40%, jadi scale-nya diperbesar: 0.45 / 0.4 = 1.125.
var BOB_SCALE:Float = 1.125;
var MAX_BOBSELFERS:Int = 6;

// ===== POSISI Y BOBSELFER =====
// Posisi lantai tempat bobselfer berlari (semua bobselfer).
// Angka besar = turun, angka kecil = naik.
var BOB_FLOOR_Y:Float = 1150;

var bobselferPool:Array<String> = [];
var bobselferIndex:Int = 0;
var bobSprites:Array<Dynamic> = [];
var bobNames:Array<String> = [];
var bobBusy:Array<Bool> = [];

function findStageSprite(name:String) {
    var spr = null;
    try { spr = PlayState.instance.stage.getSprite(name); } catch (e:Dynamic) {}
    if (spr == null) {
        try { spr = PlayState.instance.stage.stageSprites.get(name); } catch (e:Dynamic) {}
    }
    if (spr == null) trace("FUNNY: sprite stage TIDAK DITEMUKAN: " + name);
    else trace("FUNNY: ok " + name);
    return spr;
}

function findAll() {
    v_heaven = findStageSprite("heaven");
    v_bg = findStageSprite("bg");
    v_floor = findStageSprite("floor");
    v_truck = findStageSprite("truck");
    v_sign = findStageSprite("sign");
    v_mic = findStageSprite("mic");
    v_wawario = findStageSprite("wawario");
    v_wawaluigi = findStageSprite("wawaluigi");
    v_bigbob = findStageSprite("bigbob");
    // karakter: strumline 0 = dad, 1 = bf
    v_dad = strumLines.members[0].characters[0];
    v_bf = strumLines.members[1].characters[0];
    trace("FUNNY: dad = " + (v_dad != null) + ", bf = " + (v_bf != null));
}

function makeStrumCam():FlxCamera {
    var c;
    try {
        c = new HudCamera();
    } catch (e:Dynamic) {
        c = new FlxCamera();
    }
    c.bgColor = 0;
    FlxG.cameras.add(c, false);
    try {
        c.downscroll = PlayState.instance.downscroll;
    } catch (e:Dynamic) {}
    return c;
}

function postCreate() {
    findAll();
    falso = strumLines.members[2].characters[0];
    titan = strumLines.members[3].characters[0];
    falso.scale.x -= 0.05;
    falso.scale.y -= 0.05;
    falso.y -= 50;
    titan.scale.x += 0.05;
    titan.scale.y += 0.05;
    titan.y -= 100;
    originalYwario = v_wawario.y;
    originalYwaluigi = v_wawaluigi.y;
    originalYbigbob = v_bigbob.y;
    originalXfalso = falso.x;
    originalYtitan = titan.y;
    v_wawario.y -= 2000;
    v_wawario.playAnim("idle");
    v_wawaluigi.y -= 2000;
    v_wawaluigi.playAnim("idle");

    // v_bigbob: posisi akhir = x/y dari XML (originalYbigbob). Mulai dari atas layar, tidak terlihat.
    v_bigbob.y -= 2000;
    v_bigbob.visible = false;

    falso.x -= 2000;
    titan.y -= 2000;

    // karakter disembunyikan (visible, bukan alpha)
    v_dad.alpha = 0;
    v_dad.visible = false;
    v_bf.alpha = 0;
    v_bf.visible = false;

    v_truck.x -= 2000;
    v_truck.alpha = 0;
    v_heaven.alpha = 0;
    v_bg.alpha = 0;
    v_floor.alpha = 0;
    v_sign.alpha = 0;
    camHUD.alpha = 0;
    v_mic.alpha = 0;

    camStrumChat = makeStrumCam();
    strumLines.members[0].cameras = [camStrumChat];
    camStrumChat.alpha = 0;

    camStrumFalso = makeStrumCam();
    strumLines.members[2].cameras = [camStrumFalso];
    camStrumFalso.alpha = 0;
    camStrumFalso.x -= 200;

    camStrumTitan = makeStrumCam();
    strumLines.members[3].cameras = [camStrumTitan];
    camStrumTitan.alpha = 0;
    camStrumTitan.x -= 200;

    initBobselfers();
}

function update(elapsed:Float) {
    // jaga karakter tetap tersembunyi sampai step 4
    if (charsHidden) {
        v_dad.visible = false;
        v_bf.visible = false;
    }
}

function waAnimation() {
    bobselfer(nextDirection);
    nextDirection = !nextDirection;
    stepCount = 0;
}

function stepHit(curStep:Int) {
    if (curStep >= 272 && curStep < 2160) {
        stepCount += 1;
        if (stepCount >= 24) {
            waAnimation();
        }
    }

    switch (curStep) {
        case 4:
            charsHidden = false;
            v_dad.alpha = 0;
            v_bf.alpha = 0;
            v_dad.visible = true;
            v_bf.visible = true;
            FlxTween.tween(v_truck, {x : 1534, alpha : 1}, 0.5, {ease: FlxEase.expoOut});
            FlxTween.tween(v_dad, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(v_bf, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(v_heaven, {alpha : 1}, .95, {ease: FlxEase.expoOut});
            FlxTween.tween(v_bg, {alpha : 1}, .9, {ease: FlxEase.expoOut});
            FlxTween.tween(v_floor, {alpha : 1}, .85, {ease: FlxEase.expoOut});
            FlxTween.tween(v_sign, {alpha : 1}, .8, {ease: FlxEase.expoOut});
        case 8:
            FlxTween.tween(v_truck, {x : 1514, angle : .5}, 0.33, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumChat, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 252:
            FlxTween.tween(v_wawario, {y : originalYwario}, 0.15, {ease: FlxEase.expoOut});
            FlxTween.tween(v_wawaluigi, {y : originalYwaluigi}, 0.15, {ease: FlxEase.expoOut});
        case 253:
            camGame.shake(0.008, 0.35);
            FlxTween.tween(v_truck, {"scale.x": 0.9, "scale.y": 0, y: v_truck.y + v_truck.height / 4}, .4, { ease: FlxEase.backOut});
        case 256:
            v_wawario.playAnim("laugh", true);
            v_wawaluigi.playAnim("laugh", true);
        case 272:
            v_wawario.playAnim("idle", true);
            v_wawaluigi.playAnim("idle", true);
        case 672:
            FlxTween.tween(falso, {x : originalXfalso}, 2.1, {onComplete:function(_){
                    falso.playAnim("catch");
                }});
            falso.playAnim("walk");
            v_bf.playAnim("singDOWN");
            FlxTween.tween(v_bf, {x : v_bf.x + 300}, .4, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumChat, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            camStrumFalso.visible = false;
        case 676:
            v_bf.playAnim("spin");
            FlxTween.tween(v_bf, {x : v_bf.x - 1250}, .8, {ease: FlxEase.quadOut});
        case 680:
            FlxTween.tween(camStrumChat, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 684:
            v_dad.playAnim("dead");
            FlxTween.tween(v_dad, {x : -1500, y : -500}, 3, {ease: FlxEase.expoOut});
            v_mic.alpha = 1;
            FlxTween.tween(v_mic, {y : v_mic.y - 400}, .7, {ease: FlxEase.expoOut, onComplete:function(_){
                FlxTween.tween(v_mic, {y : v_mic.y + 400}, .5, {ease: FlxEase.expoIn, onComplete:function(_){
                    v_mic.alpha = 0;
                }});
            }});
            FlxTween.tween(v_mic, {angle : 1280}, 4);
            FlxTween.tween(v_bf, {x : 1864.66}, 1, {ease: FlxEase.quadOut, onComplete:function(_){
                v_bf.playAnim("idle");
            }});
        case 714:
            camStrumFalso.alpha = 0;
            camStrumFalso.visible = true;
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 1441:
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumFalso, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            camStrumTitan.visible = false;
            v_bf.playAnim("singDOWN");
            FlxTween.tween(v_bf, {x : v_bf.x + 300}, .4, {ease: FlxEase.expoOut});
        case 1445:
            v_bf.playAnim("spin");
            FlxTween.tween(v_bf, {x : v_bf.x - 1250}, .8, {ease: FlxEase.quadOut});
        case 1446:
            FlxTween.tween(camStrumFalso, {alpha : 0, x : -200}, .25, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumTitan, {alpha : 1, x : 0}, .5, {ease: FlxEase.expoOut});
        case 1453:
            falso.playAnim("dead");
            FlxTween.tween(falso, {x : -1500, y : -500}, 3, {ease: FlxEase.expoOut});
            FlxTween.tween(v_bf, {x : 1864.66}, 1, {ease: FlxEase.quadOut, onComplete:function(_){
                v_bf.playAnim("idle");
            }});
        case 1472:
            titan.angle = 2000;
            FlxTween.tween(titan, {y : originalYtitan, angle: 0}, .4, {ease: FlxEase.expoOut});
            titan.playAnim("singDOWN");
        case 1478:
            camStrumTitan.alpha = 0;
            camStrumTitan.visible = true;
            titan.playAnim("idle");
            FlxTween.tween(camHUD, {alpha : 1}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camStrumTitan, {alpha : 1}, 1, {ease: FlxEase.expoOut});
        case 2160:
            v_bigbob.visible = true;
            FlxTween.tween(camStrumTitan, {alpha : 0}, 1, {ease: FlxEase.expoOut});
            FlxTween.tween(camHUD, {alpha : 0}, 1, {ease: FlxEase.expoOut});
        case 2168:
            // mendarat tepat di posisi y dari XML
            v_bigbob.visible = true;
            FlxTween.tween(v_bigbob, {y : originalYbigbob}, .6, {ease: FlxEase.expoIn});
        case 2174:
            camGame.shake(0.08, 0.8);
    }
}

// Cari sprite yang sedang bebas, mulai dari giliran berikutnya (berputar).
function getFreeBob():Int {
    var n:Int = bobSprites.length;
    for (k in 0...n) {
        var i:Int = (bobselferIndex + k) % n;
        if (!bobBusy[i]) {
            bobselferIndex = (i + 1) % n;
            return i;
        }
    }
    return -1;
}

// Sembunyikan dan matikan sprite (tidak digambar, tidak di-update). Tidak ada yang dibuang/dibuat ulang.
function releaseBob(slot:Int) {
    var char = bobSprites[slot];
    FlxTween.cancelTweensOf(char);
    char.animation.finishCallback = null;
    char.visible = false;
    char.active = false;
    char.x = -5000;
    bobBusy[slot] = false;
}

function bobselfer(dir:Bool) {
    if (bobSprites.length == 0) {
        trace("theres no bobselfers why would you do that");
        return;
    }

    // semua sprite masih dipakai -> lewati
    var slot:Int = getFreeBob();
    if (slot == -1) return;

    var name = bobNames[slot];
    var char = bobSprites[slot];

    var distance:Float = 2500;
    var duration:Float = 2.0;

    bobBusy[slot] = true;
    FlxTween.cancelTweensOf(char);
    char.animation.finishCallback = null;

    char.alpha = 1;
    char.angle = 0;
    char.active = true;
    char.visible = true;

    if (dir) {
        char.x = FlxG.width + 2850;
        char.flipX = true;
    } else {
        char.x = -1600;
        char.flipX = false;
    }

    char.animation.play("run", true);
    char.updateHitbox();
    alignBobselferToFloor(char, BOB_FLOOR_Y);

    var deadOffsetY: Float = -100;
    var deadOffsetX: Float = 0;

    // SPECIAL BOBSELFERS BECAUSE MY SYSTEM IS SHIT
    // Y khusus per bobselfer: angka positif = turun, negatif = naik.
    // Tambahkan bobselfer lain dengan "case namaFilePNG:"
    switch (name) {
        case "elkbob":
            char.y -= 100;
        case "DILLLONBOB":
            char.y -= 100;
        case "sans_bob":
            char.y -= 120;
            deadOffsetX = 20;
            deadOffsetY = -30;
        case "JakeJuniorBob":
            char.y -= 80;
    }

    var targetX:Float = dir
        ? char.x - distance
        : char.x + distance;

    FlxTween.tween(char, {x: targetX}, duration, {
        ease: FlxEase.linear,
        onComplete: function(tween) {
            char.animation.play("dead", true);
            char.y += deadOffsetY;

            if (dir) {
                char.x += deadOffsetX;
                v_wawaluigi.playAnim("attack");

                new FlxTimer().start(0.33, function(_) {
                    v_wawaluigi.playAnim("idle");
                });
            } else {
                char.x -= deadOffsetX;
                v_wawario.playAnim("attack");

                new FlxTimer().start(0.33, function(_) {
                    v_wawario.playAnim("idle");
                });
            }

            char.animation.finishCallback = function(animName:String) {
                if (animName == "dead") {
                    char.animation.finishCallback = null;

                    new FlxTimer().start(1, function(timer) {
                        releaseBob(slot);
                    });
                }
            };
        }
    });
}

function initBobselfers() {
    bobselferPool = [];
    bobselferIndex = 0;
    bobSprites = [];
    bobNames = [];
    bobBusy = [];

    var files:Array<String> = [];
    try {
        files = Paths.getFolderContent("images/bobselfers");
    } catch (e:Dynamic) {
        trace("getFolderContent gagal: " + e);
    }

    for (file in files) {
        if (StringTools.endsWith(file.toLowerCase(), ".png")) {
            var name = file.substr(0, file.length - 4);

            if (files.indexOf(name + ".xml") != -1) {
                bobselferPool.push(name);
            }
        }
    }

    // acak, lalu ambil maksimal MAX_BOBSELFERS saja
    shuffleBobselferPool();

    var signIndex = PlayState.instance.members.indexOf(v_sign);
    var count:Int = 0;

    for (name in bobselferPool) {
        if (count >= MAX_BOBSELFERS) break;

        var spr = new FlxSprite();
        try {
            spr.frames = Paths.getSparrowAtlas("bobselfers/" + name);
        } catch (e:Dynamic) {
            trace("error with bobselfer " + name + ": " + e);
            continue;
        }

        spr.animation.addByPrefix("run", "run", 30, true);
        spr.animation.addByPrefix("dead", "dead", 24, false);
        spr.scale.set(BOB_SCALE, BOB_SCALE);
        spr.moves = false;
        spr.visible = false;
        spr.active = false;
        spr.x = -5000;

        if (signIndex != -1) {
            PlayState.instance.insert(signIndex, spr);
            signIndex += 1;
        } else {
            add(spr);
        }

        bobSprites.push(spr);
        bobNames.push(name);
        bobBusy.push(false);
        count += 1;
    }

    trace("FUNNY: bobselfer dimuat = " + count + " dari " + bobselferPool.length);
}

function shuffleBobselferPool() {
    for (i in 0...bobselferPool.length) {
        var j = FlxG.random.int(i, bobselferPool.length - 1);

        var temp = bobselferPool[i];
        bobselferPool[i] = bobselferPool[j];
        bobselferPool[j] = temp;
    }
}

function alignBobselferToFloor(char:FlxSprite, floorY:Float) {
    if (char.frame == null) return;

    var frame = char.frame;

    var visibleBottom:Float =
        frame.offset.y + frame.frame.height;

    char.y = floorY - visibleBottom * char.scale.y;
}
