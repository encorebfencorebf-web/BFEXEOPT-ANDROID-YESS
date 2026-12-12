import flixel.text.FlxText;
import flixel.text.FlxTextBorderStyle;
import flixel.text.FlxText.FlxTextAlign;

var blackoutShader:CustomShader;
var lightningBloomShader:CustomShader;
var lightningBloomTime:Float = 0;
var opponentEyeData:Array<Float> = [-10, -10, 0, 0];
var playerEyeData:Array<Float> = [-10, -10, 0, 0];
var fireExplosionShader:CustomShader;
var fireExplosionAge:Float = 10;
var fireExplosionDelay:Float = 0;
var gameDistortionShader:CustomShader;
var hudDistortionShader:CustomShader;
var backgroundDistortionShader:CustomShader;
var cameraDistortionCycle:Float = 10;
var cameraDistortionAge:Float = 0;
var cameraDistortionDuration:Float = 1;
var cameraDistortionTime:Float = 0;
var cameraDistortionSpeed:Float = 1;
var cameraDistortionAmount:Float = 0;
var cameraDistortionActive:Bool = false;
var randomTextLines:Array<String> = [
    ""
];
var randomTextGroup:FlxTypedGroup;
var currentRandomText:FlxText;
var currentRandomTextTime:Float = 0;
var randomTextDelay:Float = 0;
var lastRandomTextIndex:Int = -1;
var orbitCloneDelay:Float = 0;
var orbitClones:Array<Dynamic> = [];
var enableRandomSpeedChanges:Bool = false;
var randomSpeedState:Int = 0;
var randomSpeedDelay:Float = 0;
var randomSpeedTimer:Float = 0;
var randomSpeedTransitionDuration:Float = 1.5;
var randomSpeedTransitionProgress:Float = 0;
var randomSpeedStart:Float = 1;
var randomSpeedTarget:Float = 1;
var wordleTimeScale:Float = 1;

var opponentIdleEyeX:Float = 0.63;
var opponentIdleEyeY:Float = 0.24;
var opponentLeftEyeX:Float = 0.15;
var opponentLeftEyeY:Float = 0.15;
var opponentDownEyeX:Float = 0.54;
var opponentDownEyeY:Float = 0.80;
var opponentUpEyeX:Float = 0.46;
var opponentUpEyeY:Float = 0.06;
var opponentRightEyeX:Float = 0.91;
var opponentRightEyeY:Float = 0.31;

var playerIdleEyeX:Float = 0.51;
var playerIdleEyeY:Float = 0.31;
var playerLeftEyeX:Float = 0.30;
var playerLeftEyeY:Float = 0.34;
var playerDownEyeX:Float = 0.40;
var playerDownEyeY:Float = 0.50;
var playerUpEyeX:Float = 0.44;
var playerUpEyeY:Float = 0.21;
var playerRightEyeX:Float = 0.33;
var playerRightEyeY:Float = 0.37;

function create() {
    blackoutShader = new CustomShader("blackOut");
    camGame.addShader(blackoutShader);

    lightningBloomShader = new CustomShader("wordleLightningBloom");
    lightningBloomShader.time = 0;
    lightningBloomShader.bloomStrength = 1.10;
    lightningBloomShader.lightningStrength = 1.05;
    lightningBloomShader.worldLightningStrength = 0.42;
    lightningBloomShader.opponentEyes = opponentEyeData;
    lightningBloomShader.playerEyes = playerEyeData;
    camGame.addShader(lightningBloomShader);

    fireExplosionShader = new CustomShader("wordleFireExplosion");
    fireExplosionShader.explosionAge = fireExplosionAge;
    fireExplosionShader.explosionSeed = 0;
    fireExplosionShader.explosionScale = 1;
    camGame.addShader(fireExplosionShader);
    fireExplosionDelay = FlxG.random.float(0.1, 3.0);

    gameDistortionShader = createCameraDistortionShader();
    hudDistortionShader = createCameraDistortionShader();
    backgroundDistortionShader = createCameraDistortionShader();
    camGame.addShader(gameDistortionShader);
    camHUD.addShader(hudDistortionShader);
    if (bgCam != null) bgCam.addShader(backgroundDistortionShader);

    orbitCloneDelay = FlxG.random.float(1.0, 6.0);

    randomSpeedDelay = FlxG.random.float(2.0, 7.0);
    randomTextGroup = new FlxTypedGroup();
    add(randomTextGroup);
    randomTextDelay = FlxG.random.float(1.5, 5.5);
}

function update(elapsed:Float) {
    if (lightningBloomShader != null) {
        lightningBloomTime += elapsed;
        lightningBloomShader.time = lightningBloomTime;
    }

    if (fireExplosionShader != null) {
        fireExplosionAge += elapsed;
        fireExplosionDelay -= elapsed;
        fireExplosionShader.explosionAge = fireExplosionAge;

        if (fireExplosionDelay <= 0) triggerFireExplosion();
    }

    orbitCloneDelay -= elapsed;
    if (orbitCloneDelay <= 0) {
        spawnOrbitCloneBurst();
        orbitCloneDelay = FlxG.random.float(1.0, 6.0);
    }
    updateOrbitClones(elapsed);
    updateCameraDistortion(elapsed);

    if (currentRandomText != null) {
        currentRandomTextTime -= elapsed;
        if (currentRandomTextTime <= 0) removeRandomText();
    }

    if (randomTextLines.length > 0) {
        randomTextDelay -= elapsed;
        if (randomTextDelay <= 0) {
            spawnRandomText();
            randomTextDelay = FlxG.random.float(1.5, 5.5);
        }
    }

    if (enableRandomSpeedChanges) {
        updateRandomSongSpeed(elapsed);
    } else if (wordleTimeScale != 1.0) {
        setWordleTimeScale(1.0);
        randomSpeedState = 0;
        randomSpeedDelay = FlxG.random.float(2.0, 7.0);
    }

    if (curStep == 120 && blackoutShader != null) {
        camGame.removeShader(blackoutShader);
    }
}

function createCameraDistortionShader() {
    var shader = new CustomShader("waterDistortion");
    shader.time = 0;
    shader.strength = 0;
    return shader;
}

function updateCameraDistortion(elapsed:Float) {
    cameraDistortionCycle -= elapsed;
    if (cameraDistortionCycle <= 0) {
        startCameraDistortion();
        cameraDistortionCycle += 10.0;
    }

    if (!cameraDistortionActive) return;

    cameraDistortionAge += elapsed;
    cameraDistortionTime += elapsed * cameraDistortionSpeed;

    var attack:Float = Math.min(cameraDistortionAge / 0.12, 1.0);
    var fade:Float = Math.min((cameraDistortionDuration - cameraDistortionAge) / 0.24, 1.0);
    var envelope:Float = Math.max(0, Math.min(attack, fade));
    var irregularPulse:Float = 0.82 + Math.sin(cameraDistortionTime * 17.0) * 0.18;

    setCameraDistortion(cameraDistortionAmount * envelope * irregularPulse);

    if (cameraDistortionAge >= cameraDistortionDuration) {
        cameraDistortionActive = false;
        setCameraDistortion(0);
    }
}

function startCameraDistortion() {
    cameraDistortionActive = true;
    cameraDistortionAge = 0;
    cameraDistortionDuration = FlxG.random.bool(50) ? 1.0 : 2.0;
    cameraDistortionAmount = FlxG.random.float(0.55, 1.25);
    cameraDistortionSpeed = FlxG.random.float(0.65, 2.20) * (FlxG.random.bool(50) ? 1 : -1);
}

function setCameraDistortion(strength:Float) {
    if (gameDistortionShader != null) {
        gameDistortionShader.time = cameraDistortionTime;
        gameDistortionShader.strength = strength;
    }
    if (hudDistortionShader != null) {
        hudDistortionShader.time = cameraDistortionTime;
        hudDistortionShader.strength = strength;
    }
    if (backgroundDistortionShader != null) {
        backgroundDistortionShader.time = cameraDistortionTime;
        backgroundDistortionShader.strength = strength;
    }
}

function spawnRandomText() {
    if (randomTextLines.length == 0 || randomTextGroup == null) return;
    removeRandomText();

    var lineIndex:Int = FlxG.random.int(0, randomTextLines.length - 1);
    if (randomTextLines.length > 1 && lineIndex == lastRandomTextIndex) {
        lineIndex = (lineIndex + FlxG.random.int(1, randomTextLines.length - 1)) % randomTextLines.length;
    }
    lastRandomTextIndex = lineIndex;

    var textSize:Int = FlxG.random.int(26, 42);
    var textColor:Int = FlxG.random.bool(50) ? 0xFF2D8CFF : 0xFFFFDD25;
    var popupText = new FlxText(0, 0);
    popupText.setFormat(
        Paths.font("Proxima Nova Semibold.ttf"),
        textSize,
        textColor,
        FlxTextAlign.CENTER,
        FlxTextBorderStyle.OUTLINE,
        0xFF000000
    );
    popupText.borderSize = 5;
    popupText.text = randomTextLines[lineIndex];
    var maxPopupX:Float = Math.max(20, FlxG.width - popupText.width - 20);
    var maxPopupY:Float = Math.max(20, FlxG.height - popupText.height - 20);
    popupText.x = FlxG.random.float(20, maxPopupX);
    popupText.y = FlxG.random.float(20, maxPopupY);
    popupText.angle = FlxG.random.float(-11, 11);
    popupText.cameras = [camHUD];
    randomTextGroup.add(popupText);
    currentRandomText = popupText;
    currentRandomTextTime = FlxG.random.float(1.25, 2.65);
}

function removeRandomText() {
    if (currentRandomText == null) return;
    if (randomTextGroup != null) randomTextGroup.remove(currentRandomText, true);
    currentRandomText.destroy();
    currentRandomText = null;
    currentRandomTextTime = 0;
}

function spawnOrbitCloneBurst() {
    var source = FlxG.random.bool(50) ? dad : boyfriend;
    if (source == null || source.frames == null) return;

    var cloneCount:Int = FlxG.random.int(14, 22);
    var sharedRotation:Float = FlxG.random.float(0, Math.PI * 2);

    for (index in 0...cloneCount) {
        var clone = new FlxSprite(source.x, source.y);
        clone.frames = source.frames;
        clone.animation.copyFrom(source.animation);
        clone.scale.set(source.scale.x, source.scale.y);
        clone.updateHitbox();
        clone.origin.set(source.origin.x, source.origin.y);
        clone.offset.set(source.offset.x, source.offset.y);
        clone.scrollFactor.set(source.scrollFactor.x, source.scrollFactor.y);
        clone.flipX = source.flipX;
        clone.flipY = source.flipY;
        clone.antialiasing = source.antialiasing;
        clone.color = source.color;
        clone.alpha = 0;
        clone.cameras = [camGame];

        var sourceAnim = source.animation.curAnim;
        if (sourceAnim != null) {
            clone.animation.play(sourceAnim.name, true);
            if (clone.animation.curAnim != null) clone.animation.curAnim.curFrame = sourceAnim.curFrame;
        }

        var sourceIndex = members.indexOf(source);
        if (sourceIndex < 0) add(clone); else insert(sourceIndex, clone);

        var orbitRadius:Float = FlxG.random.float(230, 650);
        orbitClones.push({
            sprite: clone,
            source: source,
            age: 0.0,
            duration: FlxG.random.float(1.45, 2.25),
            startAngle: sharedRotation + Math.PI * 2 * index / cloneCount + FlxG.random.float(-0.18, 0.18),
            turns: FlxG.random.float(0.85, 1.55),
            radiusX: orbitRadius,
            radiusY: orbitRadius * FlxG.random.float(0.62, 0.92),
            maxAlpha: FlxG.random.float(0.48, 0.86)
        });
    }
}

function updateOrbitClones(elapsed:Float) {
    var index:Int = orbitClones.length - 1;

    while (index >= 0) {
        var data = orbitClones[index];
        var clone:FlxSprite = data.sprite;
        var source = data.source;
        data.age += elapsed;

        if (clone == null || source == null || data.age >= data.duration) {
            removeOrbitClone(index);
            index--;
            continue;
        }

        syncOrbitClone(clone, source);

        var progress:Float = data.age / data.duration;
        var spreadEnd:Float = 0.20;
        var returnStart:Float = 0.76;
        var sourceCenterX:Float = source.x + source.width * 0.5 - clone.width * 0.5;
        var sourceCenterY:Float = source.y + source.height * 0.5 - clone.height * 0.5;
        var startOrbitX:Float = sourceCenterX + Math.cos(data.startAngle) * data.radiusX;
        var startOrbitY:Float = sourceCenterY + Math.sin(data.startAngle) * data.radiusY;
        var endAngle:Float = data.startAngle + Math.PI * 2 * data.turns;

        if (progress < spreadEnd) {
            var spreadProgress:Float = easeOutCubic(progress / spreadEnd);
            clone.x = lerpFloat(source.x, startOrbitX, spreadProgress);
            clone.y = lerpFloat(source.y, startOrbitY, spreadProgress);
            clone.alpha = data.maxAlpha * source.alpha * spreadProgress;
        } else if (progress < returnStart) {
            var orbitProgress:Float = (progress - spreadEnd) / (returnStart - spreadEnd);
            var orbitAngle:Float = data.startAngle + Math.PI * 2 * data.turns * orbitProgress;
            clone.x = sourceCenterX + Math.cos(orbitAngle) * data.radiusX;
            clone.y = sourceCenterY + Math.sin(orbitAngle) * data.radiusY;
            clone.alpha = data.maxAlpha * source.alpha;
        } else {
            var returnProgress:Float = easeInCubic((progress - returnStart) / (1.0 - returnStart));
            var endOrbitX:Float = sourceCenterX + Math.cos(endAngle) * data.radiusX;
            var endOrbitY:Float = sourceCenterY + Math.sin(endAngle) * data.radiusY;
            clone.x = lerpFloat(endOrbitX, source.x, returnProgress);
            clone.y = lerpFloat(endOrbitY, source.y, returnProgress);
            clone.alpha = data.maxAlpha * source.alpha * (1.0 - returnProgress);
        }

        index--;
    }
}

function syncOrbitClone(clone:FlxSprite, source) {
    var sourceAnim = source.animation.curAnim;
    if (sourceAnim != null) {
        if (clone.animation.curAnim == null || clone.animation.curAnim.name != sourceAnim.name) {
            clone.animation.play(sourceAnim.name, true);
        }
        if (clone.animation.curAnim != null) clone.animation.curAnim.curFrame = sourceAnim.curFrame;
    }

    clone.offset.set(source.offset.x, source.offset.y);
    clone.origin.set(source.origin.x, source.origin.y);
    clone.scale.set(source.scale.x, source.scale.y);
    clone.flipX = source.flipX;
    clone.flipY = source.flipY;
    clone.color = source.color;
    clone.angle = source.angle;
}

function removeOrbitClone(index:Int) {
    var data = orbitClones[index];
    if (data != null && data.sprite != null) {
        data.sprite.kill();
        remove(data.sprite, true);
        data.sprite.destroy();
    }
    orbitClones.splice(index, 1);
}

function lerpFloat(from:Float, to:Float, amount:Float) {
    return from + (to - from) * amount;
}

function easeOutCubic(amount:Float) {
    return 1.0 - Math.pow(1.0 - amount, 3);
}

function easeInCubic(amount:Float) {
    return amount * amount * amount;
}

function updateRandomSongSpeed(elapsed:Float) {
    switch (randomSpeedState) {
        case 0:
            randomSpeedDelay -= elapsed;
            if (randomSpeedDelay <= 0) {
                randomSpeedStart = wordleTimeScale;
                randomSpeedTarget = FlxG.random.bool(62)
                    ? FlxG.random.float(1.18, 1.55)
                    : FlxG.random.float(0.62, 0.88);
                randomSpeedTransitionDuration = FlxG.random.float(1.10, 2.40);
                randomSpeedTransitionProgress = 0;
                randomSpeedState = 1;
            }

        case 1:
            randomSpeedTransitionProgress += elapsed / randomSpeedTransitionDuration;
            var enterAmount:Float = Math.min(randomSpeedTransitionProgress, 1.0);
            setWordleTimeScale(lerpFloat(randomSpeedStart, randomSpeedTarget, enterAmount));

            if (randomSpeedTransitionProgress >= 1.0) {
                setWordleTimeScale(randomSpeedTarget);
                randomSpeedTimer = FlxG.random.float(0.75, 2.25);
                randomSpeedState = 2;
            }

        case 2:
            randomSpeedTimer -= elapsed;
            setWordleTimeScale(randomSpeedTarget);
            if (randomSpeedTimer <= 0) {
                randomSpeedStart = wordleTimeScale;
                randomSpeedTarget = 1.0;
                randomSpeedTransitionDuration = FlxG.random.float(1.20, 2.60);
                randomSpeedTransitionProgress = 0;
                randomSpeedState = 3;
            }

        case 3:
            randomSpeedTransitionProgress += elapsed / randomSpeedTransitionDuration;
            var returnAmount:Float = Math.min(randomSpeedTransitionProgress, 1.0);
            setWordleTimeScale(lerpFloat(randomSpeedStart, 1.0, returnAmount));

            if (randomSpeedTransitionProgress >= 1.0) {
                setWordleTimeScale(1.0);
                randomSpeedDelay = FlxG.random.float(2.0, 7.0);
                randomSpeedState = 0;
            }
    }
}

function setWordleTimeScale(speed:Float) {
    wordleTimeScale = speed;
    curSpeed = speed;
    FlxG.timeScale = speed;
    if (inst != null) inst.pitch = speed;
    if (vocals != null) vocals.pitch = speed;
}

function triggerFireExplosion() {
    fireExplosionAge = 0;
    fireExplosionDelay = FlxG.random.float(0.1, 3.0);

    fireExplosionShader.explosionAge = 0;
    fireExplosionShader.explosionSeed = FlxG.random.float(0, 1000);
    fireExplosionShader.explosionScale = FlxG.random.float(0.75, 1.35);
}

function postUpdate(elapsed:Float) {
    if (lightningBloomShader != null) {
        lightningBloomShader.opponentEyes = updateOpponentEyes();
        lightningBloomShader.playerEyes = updatePlayerEyes();
    }

}

function updateOpponentEyes() {
    var animationName = dad.animation.curAnim != null ? dad.animation.curAnim.name : "idle";

    switch (animationName) {
        case "singDOWN": return updateEyeData(dad, opponentEyeData, opponentDownEyeX, opponentDownEyeY, 0.018);
        case "singLEFT": return updateEyeData(dad, opponentEyeData, opponentLeftEyeX, opponentLeftEyeY, 0.016);
        case "singRIGHT": return updateEyeData(dad, opponentEyeData, opponentRightEyeX, opponentRightEyeY, 0.040);
        case "singUP": return updateEyeData(dad, opponentEyeData, opponentUpEyeX, opponentUpEyeY, 0.014);
        default: return updateEyeData(dad, opponentEyeData, opponentIdleEyeX, opponentIdleEyeY, 0.055);
    }
}

function updatePlayerEyes() {
    var animationName = boyfriend.animation.curAnim != null ? boyfriend.animation.curAnim.name : "idle";

    switch (animationName) {
        case "singDOWN": return updateEyeData(boyfriend, playerEyeData, playerDownEyeX, playerDownEyeY, 0.040);
        case "singLEFT": return updateEyeData(boyfriend, playerEyeData, playerLeftEyeX, playerLeftEyeY, 0.052);
        case "singRIGHT": return updateEyeData(boyfriend, playerEyeData, playerRightEyeX, playerRightEyeY, 0.048);
        case "singUP": return updateEyeData(boyfriend, playerEyeData, playerUpEyeX, playerUpEyeY, 0.050);
        default: return updateEyeData(boyfriend, playerEyeData, playerIdleEyeX, playerIdleEyeY, 0.060);
    }
}

function updateEyeData(character, eyeData:Array<Float>, centerX:Float, eyeY:Float, spacing:Float) {
    if (character == null || !character.exists || !character.visible) {
        eyeData[3] = 0;
        return eyeData;
    }

    var screenPosition = character.getScreenPosition(null, camGame);
    var localEyeX = character.frameWidth * centerX;
    var localEyeY = character.frameHeight * eyeY;

    var transformedX = screenPosition.x - character.offset.x + character.origin.x;
    transformedX += (localEyeX - character.origin.x) * character.scale.x;

    var transformedY = screenPosition.y - character.offset.y + character.origin.y;
    transformedY += (localEyeY - character.origin.y) * character.scale.y;

    transformedX = (transformedX - camGame.width * 0.5) * camGame.zoom + camGame.width * 0.5;
    transformedY = (transformedY - camGame.height * 0.5) * camGame.zoom + camGame.height * 0.5;

    eyeData[0] = transformedX / camGame.width;
    eyeData[1] = transformedY / camGame.height;
    eyeData[2] = Math.abs(character.frameWidth * character.scale.x * spacing * camGame.zoom) / camGame.width;
    var insideCamera = eyeData[0] > -0.2 && eyeData[0] < 1.2 && eyeData[1] > -0.2 && eyeData[1] < 1.2;
    eyeData[3] = insideCamera ? character.alpha : 0;

    screenPosition.put();
    return eyeData;
}

function postCreate() {
    WindowUtils.winTitle = window.title = "THE NEW YORK TIMES GAMES";
    setWordleTimeScale(1.0);
    spawnRandomText();
    randomTextDelay = FlxG.random.float(1.5, 5.5);
}

function destroy() {
    setCameraDistortion(0);
    setWordleTimeScale(1.0);
    removeRandomText();
    while (orbitClones.length > 0) removeOrbitClone(orbitClones.length - 1);
}

function onSongEnd() {
    setWordleTimeScale(1.0);
    WindowUtils.winTitle = window.title = "BIKINI HORRORS";
}
