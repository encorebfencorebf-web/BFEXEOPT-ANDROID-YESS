import flixel.text.FlxText;
import flixel.group.FlxTypedGroup;
import flixel.group.FlxSpriteGroup;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

// [MOBILE-KEYS] dibuat otomatis oleh mobile_keys.py (hapus blok ini = kembali seperti asli)
var mkDefs:Array<Dynamic> = [["SPACE", 1, 30, 30]];
var mkShowStep:Int = -1;
var mkHideStep:Int = 999999;
var mkShown:Bool = true;
var mkShowLabels:Bool = false;
var mkBuilt:Bool = false;
var mkCam = null;
var mkNames:Array<String> = [];
var mkSprites:Array<FlxSprite> = [];
var mkLabels:Array<FlxText> = [];
var mkHeld:Array<Bool> = [];
var mkPrev:Array<Bool> = [];

function mkBuild() {
    mkBuilt = true;
    mkCam = FlxG.camera;
    if (PlayState.instance != null) mkCam = PlayState.instance.camHUD;
    for (d in mkDefs) {
        var x:Float = (d[1] == 0) ? d[2] : FlxG.width - d[2] - 100;
        var y:Float = FlxG.height - d[3] - 100;

        var b = new FlxSprite(x, y);
        b.makeGraphic(100, 100, 0x66FFFFFF);
        b.scrollFactor.set(0, 0);
        b.cameras = [mkCam];
        b.visible = mkShown;
        add(b);

        var t = null;
        if (mkShowLabels) {
            t = new FlxText(x, y + 38, 100, d[0], 22);
            t.setFormat(null, 22, 0xFFFFFFFF, "center");
            t.scrollFactor.set(0, 0);
            t.cameras = [mkCam];
            t.visible = mkShown;
            add(t);
        }

        mkNames.push(d[0]);
        mkSprites.push(b);
        mkLabels.push(t);
        mkHeld.push(false);
        mkPrev.push(false);
    }
}

function mkUpdate() {
    if (!mkBuilt) mkBuild();

    var pts = [];
    if (mkShown) {
        for (t in FlxG.touches.list)
            if (t.pressed) pts.push(t.getScreenPosition(mkCam));
        if (FlxG.mouse.pressed) pts.push(FlxG.mouse.getScreenPosition(mkCam));
    }

    for (i in 0...mkNames.length) {
        mkPrev[i] = mkHeld[i];
        var hit = false;
        for (p in pts)
            if (mkSprites[i].overlapsPoint(p, true, mkCam)) hit = true;
        mkHeld[i] = hit;
        mkSprites[i].visible = mkShown;
        if (mkLabels[i] != null) mkLabels[i].visible = mkShown;
        mkSprites[i].alpha = hit ? 1 : 0.55;
    }
    for (p in pts) p.put();
}

function mkStep(s:Int) {
    mkShown = (s >= mkShowStep && s < mkHideStep);
}

function mkPressed(n:String):Bool {
    var i = mkNames.indexOf(n);
    return i >= 0 && mkHeld[i];
}

function mkJustPressed(n:String):Bool {
    var i = mkNames.indexOf(n);
    return i >= 0 && mkHeld[i] && !mkPrev[i];
}

function mkJustReleased(n:String):Bool {
    var i = mkNames.indexOf(n);
    return i >= 0 && !mkHeld[i] && mkPrev[i];
}

function mkAny(mode:String, list:Array<String>):Bool {
    for (n in list) {
        if (mode == "pressed" && mkPressed(n)) return true;
        if (mode == "justPressed" && mkJustPressed(n)) return true;
        if (mode == "justReleased" && mkJustReleased(n)) return true;
    }
    return false;
}
// [/MOBILE-KEYS]


var mechanicsCam:FlxCamera;
var farolillo:FlxSprite;
var floatingTexts:FlxTypedGroup;
var possibleY:Array<Float> = [150, 250, 350, 450];
var blackOverlay;
var whiteOverlay;
var lightEnabled:Bool = false;
var beatMod:Int = 4;
var counter:Int = 0;

// ===== PENGATURAN KEMUDAHAN (mobile) =====
var threshold:Float = 30;        // jendela tekan (asli 15, makin besar makin mudah)
var maxMistakes:Int = 20;        // kesempatan sebelum game over (asli 14)
var tapAnywhere:Bool = false;    // true = tap di mana saja dihitung SPACE

var insideRange:Bool = false;
var pressedInRange:Bool = false;
var canPress:Bool = false;
var waveAmplitude:Float = 15;
var waveFrequency:Float = 4;
var letterDelay:Float = 0.3;
var duration:Float = 3.0;
var failLoop:FlxSound;

var startX:Float;

function create() {
    var tent = stage.getSprite("tent");
    var aika = stage.getSprite("aika");
    tent.playAnim("idle");
    aika.playAnim("idle");
    FlxG.cameras.add(mechanicsCam = new FlxCamera(), false);
    mechanicsCam.bgColor = 0x00000000;
    failLoop = FlxG.sound.load(Paths.sound('tinnitus'), 0, true);
    failLoop.play();

    farolillo = new FlxSprite(0, 50).loadGraphic(Paths.image('game/ui/pendulo'));
    farolillo.cameras = [mechanicsCam];
    farolillo.scale.set(0.7, 0.7);
    farolillo.updateHitbox();
    farolillo.origin.set(farolillo.width / 2, 0);

    var farolX = (FlxG.width / 2) - (farolillo.width / 2);
    farolillo.x = farolX;
    farolillo.alpha = 0;
    add(farolillo);


    floatingTexts = new FlxTypedGroup();
    floatingTexts.cameras = [camGame];
    add(floatingTexts);
}

function postCreate() {
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK); blackOverlay.scale.set(1280, 720); blackOverlay.updateHitbox();
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    whiteOverlay = new FlxSprite();
    whiteOverlay.makeGraphic(1, 1, FlxColor.WHITE); whiteOverlay.scale.set(1280, 720); whiteOverlay.updateHitbox();
    whiteOverlay.scrollFactor.set(0, 0);
    whiteOverlay.alpha = 0;
    whiteOverlay.cameras = [mechanicsCam];
    add(whiteOverlay);
}

function onSongEnd() {
    WindowUtils.winTitle = window.title = "BIKINI HORRORS";
}

function onSongStart() {
    FlxTween.tween(blackOverlay, {alpha: 0}, 8, {
        onComplete: function(twn:FlxTween) {
            remove(blackOverlay);
            blackOverlay.destroy();
        }
    });
}

function spawnText(content:String, posY:Float) {
    var textGroup = new FlxSpriteGroup();
    textGroup.x = startX;
    textGroup.y = 0;
    textGroup.ID = Std.int(posY);
    textGroup.cameras = [mechanicsCam];

    var currentX:Float = 0;
    for (i in 0...content.length) {
        var char = content.charAt(i);
        var letter = new FlxText(currentX, 0, 0, char, 32);
        letter.setFormat(Paths.font("KrabbyPatty.otf"), 32, 0x715f00, "center");
        letter.ID = i;
        textGroup.add(letter);
        currentX += letter.width;
    }

    textGroup.alpha = 0;
    floatingTexts.add(textGroup);

    FlxTween.tween(textGroup, {alpha: 1}, 0.5);

    FlxTween.tween(textGroup, {x: startX + 400}, duration, {
        onComplete: function(twn:FlxTween) {
            textGroup.destroy();
            floatingTexts.remove(textGroup);
        }
    });

    FlxTween.tween(textGroup, {alpha: 0}, 0.8, {
        startDelay: duration - 0.8
    });
}

function update(elapsed:Float) {
    mkUpdate(); // [MOBILE-KEYS]
    var time = Conductor.songPosition / 1000;
    for (group in floatingTexts.members) {
        if (group != null && group.exists) {
            var baseY = group.ID;
            for (letter in group.group.members) {
                if (letter != null) {
                    letter.y = baseY + Math.sin((time * waveFrequency) + (letter.ID * letterDelay)) * waveAmplitude;
                }
            }
        }
    }

    if (lightEnabled) {
        var beat = Conductor.songPosition / Conductor.crochet;
        farolillo.angle = Math.sin(beat * Math.PI / beatMod) * 60;
        canPress = Math.abs(farolillo.angle) < threshold;

        var pressed:Bool = FlxG.keys.justPressed.SPACE || mkJustPressed("SPACE") || (tapAnywhere && FlxG.mouse.justPressed);
        if (!pressed && tapAnywhere) {
            for (t in FlxG.touches.list)
                if (t.justPressed) pressed = true;
        }

        if (pressed) {
            if (canPress && !pressedInRange) {
                counter--;
                if (counter < 0) counter = 0;
                pressedInRange = true;

                FlxTween.tween(whiteOverlay, {alpha: whiteOverlay.alpha - 0.07}, 0.6, {ease: FlxEase.cubeOut});
                FlxTween.tween(failLoop, {volume: failLoop.volume - 0.04}, 0.6);
                createGhost();
            }
            else if (!canPress) {
                counter++;
                FlxTween.tween(whiteOverlay, {alpha: whiteOverlay.alpha + 0.07}, 0.6, {ease: FlxEase.cubeOut});
                FlxTween.tween(failLoop, {volume: failLoop.volume + 0.04}, 0.6);
            }
        }

        if (canPress) {
            if (!insideRange) {
                insideRange = true;
                pressedInRange = false;
            }
        } else {
            if (insideRange) {
                if (!pressedInRange) {
                    counter++;
                    FlxTween.tween(whiteOverlay, {alpha: whiteOverlay.alpha + 0.07}, 0.6, {ease: FlxEase.cubeOut});
                    FlxTween.tween(failLoop, {volume: failLoop.volume + 0.04}, 0.6);
                }
                insideRange = false;
            }
        }
    }

    if (counter >= maxMistakes) {
        failLoop.stop();
        gameOver();
    }
}


function toggleLight(activar:Bool) {
    if (FlxG.save.data.mech == false) {
        if (activar) {
            lightEnabled = true;
            FlxTween.tween(farolillo, {alpha: 1}, 0.6, {ease: FlxEase.cubeOut});
        } else {
            lightEnabled = false;
            counter = 0;

            FlxTween.tween(whiteOverlay, {alpha: 0}, 0.8);
            if (failLoop != null) FlxTween.tween(failLoop, {volume: 0}, 0.8);

            FlxTween.tween(farolillo, {alpha: 0}, 0.6, {
                ease: FlxEase.cubeIn
            });
        }
    }
}

function createGhost() {
    var ghost = new FlxSprite(0, 0);
    ghost.loadGraphic(farolillo.graphic);
    ghost.antialiasing = true;
    ghost.scale.set(farolillo.scale.x, farolillo.scale.y);
    ghost.updateHitbox();
    ghost.setPosition(farolillo.x, farolillo.y);
    ghost.origin.set(farolillo.origin.x, farolillo.origin.y);
    ghost.angle = farolillo.angle;
    ghost.cameras = [mechanicsCam];
    ghost.alpha = 0.4;
    add(ghost);

    FlxTween.tween(ghost, {alpha: 0}, 0.4, {
        ease: FlxEase.cubeOut,
        onComplete: function(twn:FlxTween) {
            ghost.destroy();
        }
    });
}

function stepHit(curStep:Int) {

    switch (curStep) {

        case 1:
            startX = 100;
            toggleLight(false);

        case 62:
            toggleLight(true);

        case 64:
            spawnText("Come", 250);

        case 68:
            spawnText("little Z gens", 350);

        case 80:
            spawnText("Come with me", 450);

        case 94:
            spawnText("I think you've had enough", 250);

        case 112:
            spawnText("INSTAGRAM REELS", 450);

        case 191:
            spawnText("Alone in the rain", 250);

        case 208:
            spawnText("nowhere to run", 450);

        case 222:
            spawnText("With no wi-fi to use", 350);

        case 236:
            spawnText("but so much fun", 450);

        case 319:
            spawnText("Searching for an answer", 250);

        case 336:
            spawnText("Searching for it?", 350);

        case 352:
            spawnText("No bother to ask your friend", 450);

        case 368:
            spawnText("CHAT-GPT", 350);

        case 448:
            spawnText("How many movies", 350);

        case 464:
            spawnText("did you download?", 450);

        case 480:
            spawnText("Digital circus?", 250);

        case 495:
            spawnText("Whiplash Or Saw?", 350);

        case 576:
            duration = 2.0;
            spawnText("Ding and Dong", 250);

        case 582:
            spawnText("the two brothers watched", 350);

        case 592:
            spawnText("Your time has come", 250);

        case 598:
            spawnText("to unplug your phone", 450);

        case 608:
            spawnText("Listen to the nature", 350);

        case 616:
            spawnText("or listen to your thoughts", 250);

        case 624:
            spawnText("In other time of history", 350);

        case 631:
            spawnText("you'll wish you were born", 450);

        case 704:
            spawnText("Dark, so dark", 250);

        case 711:
            spawnText("a flashlight won't do much", 350);

        case 720:
            spawnText("Look right at my lantern", 450);

        case 728:
            spawnText("look at it like that", 250);

        case 736:
            spawnText("Walk into the montain", 450);

        case 744:
            spawnText("with me you will go", 250);

        case 752:
            spawnText("Where there is less signal", 350);

        case 760:
            spawnText("and less youtube shorts", 450);

        case 832:
            duration = 3.0;
            spawnText("Oh kids these days", 250);

        case 846:
            spawnText("they lack a lot of brain...", 350);

        case 863:
            spawnText("Shitpost everywhere", 450);

        case 878:
            spawnText("but no pain or gain...", 350);

        case 896:
            spawnText("You're lucky I found you here...", 250);

        case 912:
            spawnText("right besides my camp...", 350);

        case 928:
            spawnText("Now we can all live", 450);

        case 942:
            spawnText("surrounded by the dark...", 350);

        case 944:
            toggleLight(false);

    }

}



function destroy() {
    // [OPT] pembersihan otomatis
    if (farolillo != null) farolillo.destroy();
    if (whiteOverlay != null) whiteOverlay.destroy();
}
