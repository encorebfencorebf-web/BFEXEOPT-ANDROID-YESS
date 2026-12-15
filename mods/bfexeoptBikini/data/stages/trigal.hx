import flixel.FlxG;
import flixel.math.FlxMath;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import openfl.display.BlendMode;
import flixel.math.FlxRect;

var fnafModeEnabled:Bool = false;
var camMinX:Float = -1600;
var camMaxX:Float = 1600;
var panSpeed:Float = 5.0;
var fogspeed:Float = 3000;
var baseCamX:Float = 0;
var targetCamX:Float = 0;
var tvSprite:FlxSprite;
var tvIcon:FlxSprite;
var camFnafUI:FlxCamera;
var iconOffsetX:Float = 375;
var iconOffsetY:Float = 140;
var idfog:Int;

// BARNACLES VARIABLES
var barnaclesSprite:FunkinSprite;
var barnaclesHitbox:FunkinSprite;
var barnaclesActive:Bool = false;
var barnaclesCurrentHits:Int = 0;
var barnaclesMaxHits:Int = 5;
var barnaclesPunchSide:Bool = true;
var barnaclesTimer:Float = 0.0;
var barnaclesMaxTime:Float = 6.0;

// SANDED VARIABLES
var leftHandSprite:FlxSprite;
var rightHandSprite:FlxSprite;
var sandedActive:Bool = false;
var leftHandStartX:Float = -570;
var rightHandStartX:Float = -70;
var leftHandTargetX:Float;
var rightHandTargetX:Float;
var sandedProgress:Float = 0.0; 
var sandedDuration:Float = 3.0; 
var redOverlaySprite:FlxSprite;

// AMONGBOB VARIABLES
var amongSprite:FunkinSprite;
var amongHitbox:FunkinSprite;
var amongActive:Bool = false;
var amongProgress:Float = 0.0;
var amongDuration:Float = 5.0;
var amongStartX:Float = -400;
var amongTargetX:Float = 3400;

// MICHAEL VARIABLES
var michaelSprite:FunkinSprite;
var michaelActive:Bool = false;
var michaelTimer:Float = 0.0;
var michaelMaxTime:Float = 2.0;
var michaelPositions:Array<Float> = [-800, 2000];

// JUAN VARIABLES
var juanSprite:FunkinSprite;
var juanActive:Bool = false;
var juanProgress:Float = 1.0;
var juanDuration:Float = 15.0;
var juanBoxSprite:FlxSprite;
var juanBarSprite:FlxSprite;
var juanBarMaxWidth:Float = 120;


// HYPNO VARIABLES
var hypnoSprite:FunkinSprite;
var hypnoActive:Bool = false;
var hypnoTimer:Float = 0.0;
var hypnoMaxTime:Float = 4.0;
var hypnoPositions:Array<Float> = [-600, 2600];
var hypnoHitboxLeft:FunkinSprite;
var hypnoHitboxRight:FunkinSprite;


function create() {
    FlxG.mouse.visible = true;
    camFnafUI = new FlxCamera();
    camFnafUI.bgColor = 0x00000000;
    FlxG.cameras.add(camFnafUI, false);

    tvSprite = new FlxSprite(220, -400);
    tvSprite.loadGraphic(Paths.image('fortnite/TV/TVVV'));
    tvSprite.scale.set(0.4, 0.4);
    tvSprite.updateHitbox();
    tvSprite.scrollFactor.set(0, 0);
    tvSprite.cameras = [camFnafUI];
    add(tvSprite);

    tvIcon = new FlxSprite(tvSprite.x + iconOffsetX, tvSprite.y + iconOffsetY);
    tvIcon.loadGraphic(Paths.image('fortnite/TV/1'));
    tvIcon.scale.set(0.4, 0.4);
    tvIcon.updateHitbox();
    tvIcon.scrollFactor.set(0, 0);
    tvIcon.cameras = [camFnafUI];
    add(tvIcon);

    barnaclesSprite = new FunkinSprite(850, 200);
    barnaclesSprite.frames = Paths.getSparrowAtlas('fortnite/barnacles');
    barnaclesSprite.animation.addByPrefix('appear', 'barnacles appear', 24, false);
    barnaclesSprite.animation.addByPrefix('stay', 'barnacles stay', 24, true);
    barnaclesSprite.animation.addByPrefix('rightpunch', 'barnacles rightPunch', 24, false);
    barnaclesSprite.animation.addByPrefix('leftpunch', 'barnacles leftPunch', 24, false); 
    barnaclesSprite.animation.addByPrefix('leave', 'barnacles leave', 24, false);
    barnaclesSprite.scale.set(0.9, 0.9);
    barnaclesSprite.updateHitbox();
    barnaclesSprite.cameras = [camGame];
    barnaclesSprite.visible = false;

    idfog = members.indexOf(fnaf_front_fog_0);
    if (idfog != -1) {
        insert(idfog, barnaclesSprite);
    }

    // -- BARNACLES --
    barnaclesHitbox = new FunkinSprite(1500, 450); 
    barnaclesHitbox.makeGraphic(1, 1, 0xFFFF0000); // [OPT] makeGraphic 500x700 -> 1x1
    barnaclesHitbox.scale.set(500, 700);
    barnaclesHitbox.updateHitbox();
    barnaclesHitbox.antialiasing = false;
    barnaclesHitbox.alpha = 0;
    barnaclesHitbox.cameras = [camGame];
    add(barnaclesHitbox);

    barnaclesSprite.animation.finishCallback = function(name:String) {
        if (name == 'appear') {
            barnaclesSprite.animation.play('stay');
            barnaclesActive = true;
        } else if (name == 'rightpunch' || name == 'leftpunch') {
            if (barnaclesActive) {
                barnaclesSprite.animation.play('stay');
            }
        } else if (name == 'leave') {
            barnaclesSprite.visible = false;
        }
    };

    // -- SANDED --
    leftHandSprite = new FlxSprite(leftHandStartX, -200);
    leftHandSprite.loadGraphic(Paths.image('fortnite/mano2'));
    leftHandSprite.cameras = [camFnafUI];
    leftHandSprite.visible = false;
    add(leftHandSprite);

    rightHandSprite = new FlxSprite(rightHandStartX, -200);
    rightHandSprite.loadGraphic(Paths.image('fortnite/mano1'));
    rightHandSprite.cameras = [camFnafUI];
    rightHandSprite.visible = false;
    add(rightHandSprite);

    redOverlaySprite = new FlxSprite(0, 0);
    redOverlaySprite.makeGraphic(1, 1, FlxColor.RED); // [OPT] makeGraphic 2560x1440 -> 1x1
    redOverlaySprite.scale.set(FlxG.width * 2, FlxG.height * 2);
    redOverlaySprite.updateHitbox();
    redOverlaySprite.antialiasing = false;
    redOverlaySprite.scrollFactor.set(0, 0);
    redOverlaySprite.cameras = [camFnafUI];
    /* [dihapus] */
    redOverlaySprite.alpha = 0.0;
    add(redOverlaySprite);


    // AMONGBOB
    amongSprite = new FunkinSprite(amongStartX, 890);
    amongSprite.frames = Paths.getSparrowAtlas('fortnite/amongbob');
    amongSprite.animation.addByPrefix('walk', 'amongbob1', 32, true);
    amongSprite.animation.addByPrefix('disappear', 'amongbob2', 24, false);
    amongSprite.scale.set(0.55, 0.55);
    amongSprite.updateHitbox();
    amongSprite.cameras = [camGame];
    add(amongSprite);

    amongSprite.animation.finishCallback = function(name:String) {
        if (name == 'disappear') {
            amongSprite.y += 50;
        }
    };

    amongHitbox = new FunkinSprite(0, 0);
    amongHitbox.makeGraphic(1, 1, 0xFF00FF00); // [OPT] makeGraphic 150x300 -> 1x1
    amongHitbox.scale.set(150, 300);
    amongHitbox.updateHitbox();
    amongHitbox.antialiasing = false;
    amongHitbox.alpha = 0;
    amongHitbox.cameras = [camGame];
    add(amongHitbox);

    // -- MICHAEL --
    michaelSprite = new FunkinSprite(0, 200);
    michaelSprite.frames = Paths.getSparrowAtlas('fortnite/michael');
    michaelSprite.animation.addByPrefix('appear', 'appear', 24, false);
    michaelSprite.animation.addByPrefix('stay', 'stay', 24, true);
    michaelSprite.animation.addByPrefix('leave', 'leave', 24, false);
    michaelSprite.scale.set(0.8, 0.8);
    michaelSprite.updateHitbox();
    michaelSprite.cameras = [camGame];
    add(michaelSprite);

    michaelSprite.animation.finishCallback = function(name:String) {
        if (name == 'appear') {
            michaelSprite.animation.play('stay');
            michaelActive = true;
        } else if (name == 'leave') {
        }
    };

    // -- JUAN --
    juanSprite = new FunkinSprite(3200, 610);
    juanSprite.frames = Paths.getSparrowAtlas('fortnite/josejuan');
    juanSprite.animation.addByPrefix('idle1', 'bailejuan', 24, true);
    juanSprite.animation.addByPrefix('idle2', 'seriojuan', 24, true);
    juanSprite.scale.set(0.6, 0.6);
    juanSprite.updateHitbox();
    juanSprite.cameras = [camGame];
    juanSprite.visible = false;
    add(juanSprite);

    // Button Sprite
    juanBoxSprite = new FlxSprite(900, 0);
    juanBoxSprite.loadGraphic(Paths.image('fortnite/circle_back'));
    juanBoxSprite.scrollFactor.set(0, 0);
    juanBoxSprite.scale.set(0.7, 0.7);
    juanBoxSprite.updateHitbox();
    juanBoxSprite.cameras = [camFnafUI];
    juanBoxSprite.visible = false;
    add(juanBoxSprite);

    juanBarSprite = new FlxSprite(juanBoxSprite.x + 82, juanBoxSprite.y + 2000);
    juanBarSprite.makeGraphic(64, 64, 0x00000000, true);
    juanBarSprite.scrollFactor.set(0, 0);
    juanBarSprite.cameras = [camFnafUI];
    juanBarSprite.visible = false;
    add(juanBarSprite);

    // -- HYPNOBOB --
    hypnoSprite = new FunkinSprite(0, 100);
    hypnoSprite.frames = Paths.getSparrowAtlas('fortnite/hypnobob');
    hypnoSprite.animation.addByPrefix('enter', 'enter', 24, false);
    hypnoSprite.animation.addByPrefix('stay', 'stay', 24, true);
    hypnoSprite.animation.addByPrefix('leave', 'leave', 24, false);
    hypnoSprite.scale.set(0.7, 0.7);
    hypnoSprite.updateHitbox();
    hypnoSprite.cameras = [camGame];
    hypnoSprite.visible = false;
    add(hypnoSprite);

    hypnoSprite.animation.finishCallback = function(name:String) {
        if (name == 'enter') {
            hypnoSprite.animation.play('stay', true);
            hypnoActive = true;
        } else if (name == 'leave') {
            hypnoSprite.visible = false;
        }
    };

    hypnoHitboxLeft = new FunkinSprite(-200, 160);
    hypnoHitboxLeft.makeGraphic(1, 1, 0xFFFF0000); // [OPT] makeGraphic 300x500 -> 1x1
    hypnoHitboxLeft.scale.set(300, 500);
    hypnoHitboxLeft.updateHitbox();
    hypnoHitboxLeft.antialiasing = false;
    hypnoHitboxLeft.alpha = 0;
    hypnoHitboxLeft.angle = 130; 
    hypnoHitboxLeft.cameras = [camGame];
    add(hypnoHitboxLeft);

    hypnoHitboxRight = new FunkinSprite(3180, 110);
    hypnoHitboxRight.makeGraphic(1, 1, 0xFFFF0000); // [OPT] makeGraphic 300x500 -> 1x1
    hypnoHitboxRight.scale.set(300, 500);
    hypnoHitboxRight.updateHitbox();
    hypnoHitboxRight.antialiasing = false;
    hypnoHitboxRight.alpha = 0;
    hypnoHitboxRight.angle = -135; 
    hypnoHitboxRight.cameras = [camGame];
    add(hypnoHitboxRight);

    var xstart = fnaf_sky.x + 10000;

    fogLayers = [
        { sprites: [fnaf_fog_0, fnaf_fog_1, fnaf_fog_2, fnaf_fog_3], width: 0, speedFactor: 0.03, direction: -1, startX: xstart },
        { sprites: [fnaf_front_fog_0, fnaf_front_fog_1, fnaf_front_fog_2, fnaf_front_fog_3], width: 0, speedFactor: 0.05, direction: 1, startX: xstart }
    ];

    for (layer in fogLayers) {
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

function stepHit(curStep:Int) {
    switch (curStep) {
        case 6:
            baseCamX = camGame.scroll.x;
            targetCamX = baseCamX;
            fnafModeEnabled = true;

        case 50:
            triggerEnemy(1);
        case 100:
            triggerEnemy(2);
        case 150:
            triggerEnemy(3); 
        case 200:
            triggerEnemy(4); 
        case 250:
            triggerEnemy(5); 
        case 300:
            triggerEnemy(6); 
    }   
}

function update(elapsed:Float) {
    tvIcon.x = tvSprite.x + iconOffsetX;
    tvIcon.y = tvSprite.y + iconOffsetY;
    if (!fnafModeEnabled) return;

    if (sandedActive) {
        if (FlxG.keys.justPressed.SPACE) {
            sandedProgress -= 0.04;
            if (sandedProgress < 0) sandedProgress = 0;
        }

        sandedProgress += (elapsed / sandedDuration);

        leftHandSprite.x = FlxMath.lerp(leftHandStartX, leftHandTargetX, sandedProgress);
        rightHandSprite.x = FlxMath.lerp(rightHandStartX, rightHandTargetX, sandedProgress);

        if (sandedProgress > 0.5) {
            redOverlaySprite.alpha = (sandedProgress - 0.5) * 2.0;
        } else {
            redOverlaySprite.alpha = 0.0;
        }

        if (sandedProgress >= 1.0) {
            sandedActive = false;
            leftHandSprite.visible = false;
            rightHandSprite.visible = false;
            redOverlaySprite.alpha = 0.0;
            gameOver();
        }
    }

    if (barnaclesActive) {
        barnaclesTimer += elapsed;

        if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(barnaclesHitbox)) {
            hitBarnacles();
        }

        if (barnaclesTimer >= barnaclesMaxTime) {
            barnaclesActive = false;
            barnaclesHitbox.visible = false;
            barnaclesSprite.visible = false;
            gameOver();
        }
    }

    if (amongActive) {
        amongProgress += (elapsed / amongDuration);

        amongSprite.x = FlxMath.lerp(amongStartX, amongTargetX, amongProgress);
        amongHitbox.x = amongSprite.x + 40;
        amongHitbox.y = amongSprite.y;

        if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(amongHitbox)) {
            amongActive = false;
            amongSprite.y -= 50;
            amongSprite.animation.play('disappear', true);
        }

        if (amongProgress >= 1.0) {
            amongActive = false;
            amongHitbox.visible = false;
            amongSprite.visible = false;
            gameOver();
        }
    }

    if (michaelActive) {
        if (michaelSprite == null || camGame == null) return;

        var screenLeft:Float = camGame.scroll.x;
        var screenRight:Float = camGame.scroll.x + FlxG.width;

        var toleranceLeft:Float = 1300;
        var toleranceRight:Float = -700;
        var isLookingAtMichael:Bool = (michaelSprite.x >= screenLeft - toleranceLeft && michaelSprite.x <= screenRight + toleranceRight);

        if (isLookingAtMichael) {
            michaelTimer += elapsed;
            if (redOverlaySprite != null) {
                redOverlaySprite.alpha = (michaelTimer / michaelMaxTime);
            }

            if (michaelTimer >= michaelMaxTime) {
                michaelActive = false;
                if (redOverlaySprite != null) redOverlaySprite.alpha = 0.0;
                gameOver();
            }
        } else {
            // Si apartas la mirada, el temporizador baja suavemente
            michaelTimer -= elapsed * 2;
            if (michaelTimer < 0) michaelTimer = 0;
            if (redOverlaySprite != null) redOverlaySprite.alpha = 0.0;
        }
    }

    if (juanActive) {
        juanProgress -= (elapsed / 4.0);
        if (juanProgress < 0) juanProgress = 0;

        if (FlxG.mouse.justPressed && FlxG.mouse.overlaps(juanBoxSprite, camFnafUI)) {
            juanProgress += 0.15;
            if (juanProgress > 1.0) juanProgress = 1.0;
        }

        updateJuanRadialBar();

        if (juanProgress <= 0.15) {
            juanSprite.animation.play('idle2', false);
        } else {
            juanSprite.animation.play('idle1', false);
        }

        if (juanProgress <= 0.0) {
            juanActive = false;
            juanBoxSprite.visible = false;
            juanBarSprite.visible = false;
            juanSprite.visible = false;
            gameOver();
            return;
        }
    }
    
    if (hypnoActive) {
        hypnoTimer += elapsed;

        if (FlxG.mouse.justPressedRight) {
            var clickedHitbox:Bool = false;

            if (hypnoIndex == 0) {
                if (FlxG.mouse.overlaps(hypnoHitboxLeft, camGame)) {
                    clickedHitbox = true;
                }
            } else {
                if (FlxG.mouse.overlaps(hypnoHitboxRight, camGame)) {
                    clickedHitbox = true;
                }
            }

            if (clickedHitbox) {
                hypnoActive = false;
                hypnoSprite.animation.play('leave', true);
                FlxG.camera.flash(FlxColor.WHITE, 0.5);
            }
        }

        if (hypnoTimer >= hypnoMaxTime) {
            hypnoActive = false;
            gameOver();
        }
    }

    updateFnafCamera(elapsed);

    if (curStep >= 6) {
        for (layer in fogLayers) {
            moveLayerHorizontal(layer, elapsed, fogspeed);
        }
    }
}

function updateJuanRadialBar() {
    var size:Int = 58;
    var bmd = juanBarSprite.pixels;
    bmd.fillRect(bmd.rect, 0x00000000);

    var shape = new openfl.display.Shape();
    var g = shape.graphics;
    var fillColor = (juanProgress <= 0.15) ? 0xFFFF0000 : 0xFF00FF00;
    g.beginFill(fillColor);

    var radius:Float = size / 2;
    var cx:Float = radius;
    var cy:Float = radius;
    var angle:Float = juanProgress * 360;

    g.moveTo(cx, cy);
    var steps:Int = Std.int(Math.abs(angle));
    if (steps < 1) steps = 1;
    for (i in 0...(steps + 1)) {
        var rad = ((-90 + (angle * (i / steps))) * Math.PI) / 180;
        g.lineTo(cx + Math.cos(rad) * radius, cy + Math.sin(rad) * radius);
    }
    g.lineTo(cx, cy);
    g.endFill();

    bmd.draw(shape);
    juanBarSprite.dirty = true;
}

function updateFnafCamera(elapsed:Float) {
    var screenWidth:Float = FlxG.width;
    var mouseX:Float = FlxG.mouse.screenX;

    var normalizedOffset:Float = (mouseX - (screenWidth / 2)) / (screenWidth / 2);
    normalizedOffset = FlxMath.bound(normalizedOffset, -1.0, 1.0);
    var mouseFactor:Float = (normalizedOffset + 1) / 2;

    targetCamX = baseCamX + FlxMath.lerp(camMinX, camMaxX, mouseFactor);
    camGame.scroll.x = FlxMath.lerp(camGame.scroll.x, targetCamX, elapsed * panSpeed);
}

function triggerEnemy(enemyID:Int = -1) {
    if (enemyID < 1 || enemyID > 6 || enemyID == null) {
        enemyID = FlxG.random.int(1, 6);
    }

    tvIcon.loadGraphic(Paths.image('fortnite/TV/' + enemyID));
    tvIcon.scale.set(0.4, 0.4);
    tvIcon.updateHitbox();

    FlxTween.cancelTweensOf(tvSprite);

    FlxG.sound.play(Paths.sound('tv_vine'), 3);
    FlxTween.tween(tvSprite, {y: 0}, 0.5, {
        ease: FlxEase.cubeOut,
        onComplete: function(twn:FlxTween) {
            switch (enemyID) {
                case 1: runBarnacles();
                case 2: runHypno();
                case 3: runSanded();
                case 4: runAmong();
                case 5: runMichael();
                case 6: runJuan();
            }
            new FlxTimer().start(2.0, function(tmr:FlxTimer) {
                FlxTween.tween(tvSprite, {y: -400}, 0.5, {
                    ease: FlxEase.cubeIn
                });
            });
        }
    });
}

function runBarnacles() {
    trace("BARNACLES");
    barnaclesCurrentHits = 0;
    barnaclesPunchSide = true;
    barnaclesActive = false;
    barnaclesSprite.visible = true;
    barnaclesSprite.animation.play('appear', true);
}

function hitBarnacles() {
    barnaclesCurrentHits++;

    if (barnaclesPunchSide) {
        barnaclesSprite.animation.play('rightpunch', true);
    } else {
        barnaclesSprite.animation.play('leftpunch', true);
    }
    barnaclesPunchSide = !barnaclesPunchSide;

    if (barnaclesCurrentHits >= barnaclesMaxHits) {
        barnaclesActive = false; 
        barnaclesSprite.animation.play('leave', true);
        barnaclesHitbox.visible = false;
    }
}

function runSanded() {
    trace("SANDED");
    sandedProgress = 0.0;
    sandedActive = true;

    leftHandTargetX = leftHandStartX + 400;
    rightHandTargetX = rightHandStartX - 400;

    leftHandSprite.x = leftHandStartX;
    rightHandSprite.x = rightHandStartX;
    leftHandSprite.visible = true;
    rightHandSprite.visible = true;
    redOverlaySprite.alpha = 0.0;

    new FlxTimer().start(sandedDuration, function(tmr:FlxTimer) {
        if (sandedActive) {
            sandedActive = false;

            FlxTween.tween(leftHandSprite, {x: leftHandStartX}, 0.5, {
                ease: FlxEase.cubeOut,
                onComplete: function(twn:FlxTween) { leftHandSprite.visible = false; }
            });
            FlxTween.tween(rightHandSprite, {x: rightHandStartX}, 0.5, {
                ease: FlxEase.cubeOut,
                onComplete: function(twn:FlxTween) { rightHandSprite.visible = false; }
            });
            FlxTween.tween(redOverlaySprite, {alpha: 0.0}, 0.5);

            trace("SANDED SURVIVED");
        }
    });
}

function runAmong() {
    amongProgress = 0.0;
    amongActive = true;

    amongSprite.x = amongStartX;
    amongSprite.visible = true;
    amongSprite.animation.play('walk', true);

    amongHitbox.x = amongStartX + 20;
    amongHitbox.y = amongSprite.y;
    amongHitbox.visible = true;
}

function runMichael() {
    trace("MICHAEL ACTIVADO");
    michaelTimer = 0.0;
    michaelActive = true;

    var chosenX:Float = michaelPositions[FlxG.random.int(0, michaelPositions.length - 1)];
    michaelSprite.x = chosenX;
    michaelSprite.visible = true;
    michaelSprite.animation.play('appear', true);

    new FlxTimer().start(4.0, function(tmr:FlxTimer) {
        if (michaelActive) {
            michaelActive = false;
            michaelSprite.animation.play('leave', true);
            redOverlaySprite.alpha = 0.0;
            trace("¡Michael se ha ido pacíficamente!");
        }
    });
}

function runJuan() {
    trace("JUAN ACTIVADO");
    juanProgress = 1.0;
    juanActive = true;
    juanTimer = 0.0;

    var startX:Float = 3000;
    var targetX:Float = 2200; // Posición de parada de Juan

    juanSprite.x = startX;
    juanSprite.visible = true;
    juanSprite.animation.play('idle1', true);

    // Tween de entrada de Juan
    FlxTween.cancelTweensOf(juanSprite);
    FlxTween.tween(juanSprite, {x: targetX}, 0.8, {
        ease: FlxEase.cubeOut
    });

    // Tween de entrada del botón UI
    juanBoxSprite.visible = true;
    juanBoxSprite.y = -150;
    FlxTween.cancelTweensOf(juanBoxSprite);
    FlxTween.tween(juanBoxSprite, {y: 0}, 0.8, {
        ease: FlxEase.cubeOut
    });

    // Tween de entrada de la barra radial
    juanBarSprite.visible = true;
    juanBarSprite.y = juanBoxSprite.y + 60;
    FlxTween.cancelTweensOf(juanBarSprite);
    FlxTween.tween(juanBarSprite, {y: 60}, 0.8, {
        ease: FlxEase.cubeOut
    });
}

function runHypno() {
    trace("HYPNOBOB ACTIVADO");
    hypnoTimer = 0.0;

    // Actualizamos la variable global hypnoIndex en lugar de crear una local
    hypnoIndex = FlxG.random.int(0, hypnoPositions.length - 1);
    var chosenX:Float = hypnoPositions[hypnoIndex];

    hypnoSprite.x = chosenX;
    hypnoSprite.visible = true;
    hypnoSprite.animation.play('enter', true);

    if (hypnoIndex == 0) {
        hypnoSprite.angle = 135; 
    } else {
        hypnoSprite.angle = -135; 
    }
}

function moveLayerHorizontal(layer, elapsed, speed) {
    var w = layer.width; 
    var n = layer.sprites.length;
    var totalSpeed = speed * layer.speedFactor * layer.direction;

    for (spr in layer.sprites) {
        spr.x += totalSpeed * elapsed;
    }

    for (spr in layer.sprites) {
        if (totalSpeed < 0) {
            if (spr.x + w < layer.startX) {
                spr.x += w * n;
            }
        } else {
            if (spr.x >= layer.startX + (w * n)) {
                spr.x -= w * n;
            }
        }
    }
}