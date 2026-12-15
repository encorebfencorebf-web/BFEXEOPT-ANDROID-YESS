import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import Date;

// ===== karakter: aset sudah diperkecil (40%) =====
var charResize:Float = 0.4;
var charScale:Float = 1 / charResize; // dipakai di semua scale.set() karakter

// [RINGAN] dadClone, boyfriendClone, syncClone & glitch char4 dihapus:
// clone dad dibuat sebagai Character penuh (animasi ikut jalan tiap frame)
// tapi tidak pernah ditampilkan, dan glitch-nya hanya dipakai shader yang sudah dihapus.

var clockText:FlxText;
var offsetX:Float = 20;
var offsetY:Float = 20;
var clockTimer:Float = 0;
var clockLast:String = "";
var clockMonths = ["Jan.", "Feb.", "Mar.", "Apr.", "May", "Jun.", "Jul.", "Aug.", "Sep.", "Oct.", "Nov.", "Dec."];
var blackOverlay:FlxSprite;

var char3:Character = null;
var char4:Character = null;
var char4BaseX:Float = 0;
var char4BaseY:Float = 0;
var kevinBaseX:Float = 0;
var kevinBaseY:Float = 0;

var temubob = null;
var temubobBaseX:Float = 0;
var temubobBaseY:Float = 0;

var bobdoll = null;
var bobdollBaseX:Float = 0;
var bobdollBaseY:Float = 0;
var bobdollActive:Bool = false;
var bobdollFloatTime:Float = 0;
var bobdollFloatRadius:Float = 20;
var bobdollFloatSpeed:Float = 2;

var bashiro = null;
var bashiroBaseX:Float = 0;
var bashiroBaseY:Float = 0;

var normalObjs = [];
var limboObjs = [];

function create() {
    camGame.pixelPerfectRender = true;
}

function postCreate() {
    clockText = new FlxText(0, 0, 0, "");
    clockText.setFormat("assets/fonts/Camera.ttf", 32, FlxColor.WHITE, "RIGHT");
    clockText.scrollFactor.set(0, 0);
    clockText.cameras = [camHUD];
    clockText.borderSize = 2;
    clockText.borderColor = FlxColor.BLACK;
    clockText.active = false;
    add(clockText);
    updateClock(); // langsung tampil, tidak menunggu 1 detik

    // 1x1 lalu diperbesar sampai menutup layar
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(FlxG.width, FlxG.height);
    blackOverlay.updateHitbox();
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.active = false;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    char3 = strumLines.members[3].characters[0];
    char3.alpha = 0;

    char4 = strumLines.members[4].characters[0];
    char4BaseX = char4.x;
    char4BaseY = char4.y;
    char4.y = char4BaseY - 800;

    kevinBaseX = kevin.x;
    kevinBaseY = kevin.y;
    kevin.y = kevinBaseY - 500;

    temubob = stage.getSprite("temubob");
    temubobBaseX = temubob.x;
    temubobBaseY = temubob.y;
    temubob.x = temubobBaseX - 900;

    bobdoll = stage.getSprite("bobdoll");
    bobdollBaseX = bobdoll.x;
    bobdollBaseY = bobdoll.y;
    bobdoll.x = bobdollBaseX + 1200;

    bashiro = stage.getSprite("bashiro");
    bashiroBaseX = bashiro.x;
    bashiroBaseY = bashiro.y;
    bashiro.x = bashiroBaseX + 1200;

    normalObjs = [
        suelo, escenario, cortina_detras, cortina_delante, flores, burbujas,
        coso, bloques, gf, temubob, bobdoll, kevin
    ];
    limboObjs = [fondo_l, plataforma4_l, montanas_l, plataforma3_l, plataforma2_l, plataforma1_l, ojos_l];

    // [RINGAN] latar limbo yang belum terlihat tidak perlu digambar / di-update
    for (o in limboObjs)
        if (o.alpha <= 0) tampil(o, false);
}

// ===== HELPER =====

// Objek tersembunyi: tidak digambar & tidak di-update (alpha 0 saja masih di-update)
function tampil(o, on:Bool) {
    o.visible = on;
    o.active = on;
}

function setAlphaAll(list, a:Float) {
    for (o in list) {
        o.alpha = a;
        tampil(o, a > 0);
    }
}

// Hindari warning "No animation called ..." kalau animasinya tidak ada
function mainAnim(o, name:String) {
    if (o != null && o.animation.getByName(name) != null) o.playAnim(name);
}

function shrinkOut(o, s:Float) {
    o.scale.set(s, s);
    o.angle = 0;
    FlxTween.tween(o.scale, {x: 0, y: 0}, 0.4, {ease: FlxEase.quadOut});
    FlxTween.tween(o, {angle: 180, alpha: 0}, 0.4, {ease: FlxEase.quadOut});
}

function growIn(o, s:Float, scaleTime:Float, alphaTime:Float) {
    FlxTween.cancelTweensOf(o);
    FlxTween.cancelTweensOf(o.scale);
    o.scale.set(0, 0);
    o.angle = 180;
    o.alpha = 0;
    tampil(o, true);
    FlxTween.tween(o.scale, {x: s, y: s}, scaleTime, {ease: FlxEase.quadOut});
    FlxTween.tween(o, {angle: 0}, scaleTime, {ease: FlxEase.quadOut});
    FlxTween.tween(o, {alpha: 1}, alphaTime, {ease: FlxEase.quadOut});
}

function hover(o, baseX:Float, baseY:Float, dy:Float, dx:Float, ty:Float, tx:Float) {
    FlxTween.tween(o, {y: baseY - dy}, ty, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});
    FlxTween.tween(o, {x: baseX + dx}, tx, {ease: FlxEase.sineInOut, type: FlxTween.PINGPONG});
}

function dropAndHover(o, baseX:Float, baseY:Float, time:Float) {
    FlxTween.tween(o, {y: baseY}, time, {
        ease: FlxEase.quadOut,
        onComplete: function(twn:FlxTween) {
            hover(o, baseX, baseY, 30, 25, 1.5, 2);
        }
    });
}

function slideIn(o, baseX:Float, time:Float) {
    FlxTween.tween(o, {x: baseX}, time, {
        ease: FlxEase.linear,
        onComplete: function(twn:FlxTween) {
            mainAnim(o, "idle");
        }
    });
}

function updateClock() {
    var txt:String;

    if (FlxG.save.data.priv == false) {
        var now = Date.now();
        var hours = now.getHours();
        var minutes = now.getMinutes();
        var day = now.getDate();

        var ampm = (hours >= 12) ? "P.M." : "A.M.";
        hours = hours % 12;
        if (hours == 0) hours = 12;

        var minStr = (minutes < 10 ? "0" : "") + minutes;
        var dayStr = (day < 10 ? "0" : "") + day;

        txt = hours + ":" + minStr + " " + ampm + "\n" + clockMonths[now.getMonth()] + " " + dayStr + " " + now.getFullYear();
    } else {
        txt = "9:30 P.M.\nMay 01 1999";
    }

    // teks & posisi hanya diubah kalau isinya berganti (praktis 1x per menit)
    if (txt != clockLast) {
        clockLast = txt;
        clockText.text = txt;
        clockText.x = FlxG.width - clockText.width - offsetX;
        clockText.y = FlxG.height - clockText.height - offsetY;
    }
}

function update(elapsed:Float) {
    if (bobdollActive) {
        bobdollFloatTime += elapsed;
        bobdoll.y = bobdollBaseY + Math.sin(bobdollFloatTime * bobdollFloatSpeed) * bobdollFloatRadius;
    }

    clockTimer += elapsed;
    if (clockTimer >= 1) {
        clockTimer = 0;
        updateClock();
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, {alpha: 0}, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                    blackOverlay = null;
                }
            });

        case 284:
            mainAnim(temubob, "enter");
            slideIn(temubob, temubobBaseX, 2);

        case 300:
            bobdollActive = true;
            mainAnim(bobdoll, "idle");
            slideIn(bobdoll, bobdollBaseX, 4);

        case 340:
            mainAnim(bashiro, "enter");
            slideIn(bashiro, bashiroBaseX, 4);

        case 664:
            dropAndHover(char4, char4BaseX, char4BaseY, 3);
            dropAndHover(kevin, kevinBaseX, kevinBaseY, 1.2);

        case 792:
            shrinkOut(boyfriend, charScale);
            shrinkOut(bashiro, 1); // bashiro = sprite stage, scale tetap 1

        case 800:
            char4.alpha = 0;
            dad.alpha = 0;
            setAlphaAll(normalObjs, 0);
            setAlphaAll(limboObjs, 1);

            // bashiro tidak muncul lagi -> lepas dari memori
            if (bashiro != null) {
                FlxTween.cancelTweensOf(bashiro);
                FlxTween.cancelTweensOf(bashiro.scale);
                tampil(bashiro, false);
            }

        case 806:
            growIn(boyfriend, charScale, 0.4, 0.1);
            growIn(dad, charScale, 0.3, 0.5);

        case 944:
            char4.alpha = 1;

        case 1466:
            shrinkOut(boyfriend, charScale);

        case 1474:
            setAlphaAll(normalObjs, 1);
            setAlphaAll(limboObjs, 0);

        case 1477:
            growIn(boyfriend, charScale, 0.4, 0.1);

        case 1886:
            FlxTween.tween(char3, {alpha: 0.7}, 1, {ease: FlxEase.linear});

        case 1888:
            FlxTween.cancelTweensOf(char4);
            hover(char4, char4BaseX, char4BaseY, 120, 120, 0.9, 1);

            mainAnim(temubob, "look");
            mainAnim(bobdoll, "look");

        case 2319:
            FlxTween.cancelTweensOf(char4);
            FlxTween.cancelTweensOf(kevin);
            char4.alpha = 0;
            kevin.alpha = 0;
            // tidak muncul lagi -> berhenti di-update & digambar
            tampil(char4, false);
            tampil(kevin, false);

        case 2320:
            FlxTween.tween(char3, {alpha: 0}, 1, {
                ease: FlxEase.linear,
                onComplete: function(_) tampil(char3, false)
            });
    }
}
