var dadBaseY:Float = 0;
var dadSineTime:Float = 0;
var dadSineSpeed:Float = 2.0;
var dadSineAmount:Float = 30;

var smashCam = new FlxCamera();
var blackCam = new FlxCamera();

var rotateLamp:Bool = false;
var beatMod:Int = 4;

var ogStrumX:Array<Float> = [];

var brightOffsetX:Float = 0;
var brightOffsetY:Float = 0;

// posisi lampu: negatif = naik, positif = turun
var lampOffsetY:Float = -750;

function create() {
    FlxG.cameras.remove(camGame, false);
    FlxG.cameras.remove(camHUD, false);

    FlxG.cameras.add(camGame, true);
    FlxG.cameras.add(camHUD, false);
    FlxG.cameras.add(blackCam, false);
    FlxG.cameras.add(smashCam, false);

    smashCam.bgColor = FlxColor.TRANSPARENT;
    blackCam.bgColor = FlxColor.TRANSPARENT;

    boyfriend.visible = false;
}

function postCreate() {
    guiri.origin.set(guiri.width / 2, guiri.height / 2);
    kill.cameras = [smashCam];
    guiri.cameras = [smashCam];

    gf.x = 300;
    gf.y = 0;
    gf.alpha = 0;

    dadBaseY = dad.y;

    // geser lampu ke atas
    jellyfish.y += lampOffsetY;

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.visible = false;
    iconP2.visible = false;

    defaultCamZoom = 0.8;
    camGame.zoom = defaultCamZoom;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [blackCam];
    add(blackOverlay);

    ogStrumX = [];
    for (strum in playerStrums.members) {
        ogStrumX.push(strum.x);
    }

    syncBright();

    string0.visible = false;
    string1.visible = false;
    string2.visible = false;
    string3.visible = false;
}

function update(elapsed:Float) {
    // dad hanya bergerak saat terlihat
    if (dad.visible) {
        dadSineTime += elapsed * dadSineSpeed;
        dad.y = dadBaseY + Math.sin(dadSineTime) * dadSineAmount;
    }

    // lampu hanya dihitung saat rotasi aktif
    if (rotateLamp) {
        var beat = Conductor.songPosition / Conductor.crochet;
        jellyfish.angle = Math.cos(beat * Math.PI / beatMod) * 30;
        syncBright();
    }
}

// samakan posisi & sudut bright dengan jellyfish
function syncBright() {
    bright.x = jellyfish.x + brightOffsetX;
    bright.y = jellyfish.y + brightOffsetY;
    bright.angle = jellyfish.angle;
}

// set alpha overlay hitam secara langsung (tween lama dibatalkan dulu)
function setBlack(a:Float) {
    FlxTween.cancelTweensOf(blackOverlay);
    blackOverlay.alpha = a;
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 10:
            comboVisibility(false);
            tweenPlayerStrumlineCustom(FlxG.width / 2, [-300, -150, 150, 300], 1, FlxEase.quadOut);

        case 64:
            FlxTween.tween(blackOverlay, {alpha: 0}, 10);

        case 180:
            FlxTween.tween(light, {alpha: 1}, 4);

        case 191:
            defaultCamZoom = 0.55;
            FlxTween.tween(camGame, {zoom: defaultCamZoom}, 0.5, {ease: FlxEase.quadOut});

        case 200:
            fadeInStrumline(1, 1.0);
            comboVisibility(true, true);

        case 596:
            string0.visible = true;
            string1.visible = true;
            string2.visible = true;
            string3.visible = true;

        case 850:
            boyfriend.visible = true;
            resetPlayerStrumline(0.03);
            fadeInStrumline(0, 1.0);
            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.visible = true;
            iconP2.visible = true;
            jellyfish.alpha = 1;
            jellyfish.angle = 0;
            bright.alpha = 0.65;
            jellyfish.origin.set(jellyfish.width / 2, 0);
            bright.origin.set(bright.width / 2, 0);
            hide_objects([string0, string1, string2, string3, light]);
            rotateLamp = true;
            bright.blend = "ADD";
            stagea.alpha = 1;

        case 1104:
            FlxTween.tween(camGame, {zoom: 0.9}, 5, {ease: FlxEase.quadInOut});

        case 1160:
            setBlack(1);
            resetStrumXByID(0);
            beatMod = 6;
            tweenPlayerStrumlineCustom(FlxG.width / 2, [-300, -150, 150, 300], 1, FlxEase.quadOut);
            fadeOutStrumline(0, 0);

        case 1168:
            FlxTween.tween(blackOverlay, {alpha: 0.3}, 4);

        case 1455:
            bright.blend = "ADD";
            bright.color = FlxColor.fromHSB(0, 1, 1);
            bright.alpha = 0.7;
            beatMod = 6;

        case 1660:
            setBlack(0.4);

        case 1684:
            setBlack(0.6);

        case 1708:
            setBlack(0.8);

        case 1732:
            setBlack(1);
            healthBar.alpha = 0;
            healthBarBG.alpha = 0;
            iconP1.visible = false;
            iconP2.visible = false;

        case 1743:
            rotateLamp = false; // stop hitungan lampu
            hide_objects([jellyfish, bright, stagea]);
            FlxTween.cancelTweensOf(blackOverlay);
            FlxTween.tween(blackOverlay, {alpha: 0}, 0.25);
            dad.visible = false;

        case 1888:
            smash.alpha = 0.6;
            FlxTween.tween(smash, {y: -400}, 4, {ease: FlxEase.quadOut});

        case 1924:
            tv.alpha = 1;
            plant.alpha = 1;
            floor.alpha = 1;
            gamecube.alpha = 1;

            resetPlayerStrumline(0.05);
            resetStrumXByID(0, 0.05);
            fadeInStrumline(0, 0.05);
            dad.visible = true;
            healthBar.alpha = 1;
            healthBarBG.alpha = 1;
            iconP1.visible = true;
            iconP2.visible = true;
            smash.visible = false;

        case 2463:
            setBlack(1);

        case 2479:
            setBlack(0);

        case 2558:
            guiri.scrollFactor.set(0, 0);
            guiri.screenCenter();
            var guiriPos:Float = guiri.y;
            guiri.y += 700;
            FlxTween.cancelTweensOf(blackOverlay);
            FlxTween.tween(blackOverlay, {alpha: 1}, 0.5);
            FlxTween.tween(guiri, {alpha: 1, y: guiriPos}, 0.5, {ease: FlxEase.quadOut});

        case 2575:
            smashCam.shake(0.01, 15);

        case 2580:
            FlxG.sound.play(Paths.sound("scream"));
            kill.scrollFactor.set(0, 0);
            kill.screenCenter();

            var killPos:Float = kill.y;
            kill.y += 700;

            FlxTween.tween(guiri, {alpha: 0}, 0.25);
            FlxTween.tween(kill, {alpha: 1, y: killPos}, 0.5, {
                ease: FlxEase.quadOut,
                onComplete: function(twn:FlxTween) {
                    new FlxTimer().start(1.5, function(_) {
                        FlxTween.tween(kill, {alpha: 0}, 0.5);
                    });
                }
            });
    }
}

// sembunyikan object (alpha 0 + visible false supaya tidak diproses/digambar)
function hide_objects(arr:Array) {
    for (o in arr) {
        o.alpha = 0;
        o.visible = false;
    }
}

function tweenStrumByID(id:Int, targetX:Float, targetY:Float = -1, duration:Float = 0.5, ease = FlxEase.expoOut) {
    var strum = playerStrums.members[id];
    if (strum == null) return;

    if (targetY != -1) {
        FlxTween.tween(strum, {x: targetX, y: targetY}, duration, {ease: ease});
    } else {
        FlxTween.tween(strum, {x: targetX}, duration, {ease: ease});
    }
}

function resetPlayerStrumline(duration:Float = 0.5, ease = FlxEase.expoOut) {
    if (ogStrumX.length < 4) return;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;
        FlxTween.tween(strum, {x: ogStrumX[i]}, duration, {ease: ease});
    }
}

function resetStrumXByID(id:Int, duration:Float = 0.2) {
    if (id >= ogStrumX.length) return;
    tweenStrumByID(id, ogStrumX[id], -1, duration);
}

function tweenPlayerStrumlineCustom(centerX:Float, offsets:Array<Float>, duration:Float = 0.5, ease = FlxEase.expoOut) {
    if (playerStrums.members[0] == null) return;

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

    var correction = centerX - (leftEdge + rightEdge) / 2;

    for (i in 0...playerStrums.members.length) {
        var strum = playerStrums.members[i];
        if (strum == null || i >= offsets.length) continue;
        FlxTween.tween(strum, {x: offsets[i] + correction}, duration, {ease: ease});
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
        FlxTween.tween(strum, {alpha: 1}, duration, {ease: FlxEase.quadOut});
    }
}

function fadeOutStrumline(id:Int, val:Float = 0, duration:Float = 1) {
    var line = strumLines.members[id];
    if (line == null) return;

    for (strum in line.members) {
        if (strum == null) continue;
        FlxTween.tween(strum, {alpha: val}, duration, {ease: FlxEase.quadOut});
    }
}

function comboVisibility(val:Bool, tween:Bool = false) {
    scoreTxt.visible = val;
    missesTxt.visible = val;
    accuracyTxt.visible = val;

    if (tween && val) {
        for (text in [scoreTxt, missesTxt, accuracyTxt]) {
            text.alpha = 0;
            FlxTween.tween(text, {alpha: 1}, 2);
        }
    }
}