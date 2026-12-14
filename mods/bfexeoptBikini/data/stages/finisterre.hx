var beatMod:Int = 0;

var wordleLayers:Array<Dynamic> = [];

/* [dihapus] */
/* [dihapus] */

var oldLordPos:Float;

function setBeat(val) {
    beatMod = Std.parseInt(val);
}

function postCreate() {
    oldLordPos = spongelord.x;
    camGame.target = null;
    spongelord.alpha = 0;
    camZooming = true;
    camGame.scroll.x = 0;
    camGame.scroll.y = -20;
    camGame.zoom = 2.5;

    bg.screenCenter();
    bg.y -= 5;

    spongelord.screenCenter();
    spongelord.y += 50;

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.visible = false;
    iconP2.visible = false;
    stopPlayTweens = true;

    bg.alpha = 0;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK); // [OPT] makeGraphic 1280x720 -> 1x1
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    new FlxTimer().start(0.5, function(tmr:FlxTimer) {
        FlxTween.tween(blackOverlay, {alpha: 0}, 1);
    });

    wordleLayers = [
        {sprites: [wordlelings1, wordlelings2, wordlelings3], width: 0, speedFactor: 1, offset: 300},
        {sprites: [wordlelings4, wordlelings5, wordlelings6], width: 0, speedFactor: -1, offset: -300}
    ];

    for (layer in wordleLayers) {
        for (spr in layer.sprites) {
            if (spr != null) spr.updateHitbox();
        }

        layer.width = getWidth(layer.sprites[0]);

        if (layer.width == 0 && layer.sprites[0].graphic != null) {
            layer.width = layer.sprites[0].graphic.width * layer.sprites[0].scale.x;
        }

        var startX = layer.offset;

        for (i in 0...layer.sprites.length) {
            layer.sprites[i].x = startX + (layer.width * i);
        }
    }

    /* [dihapus] */







}

function startChorus(value:String) {
    var bool = (value == "true");

    if (bool) {
        /* [dihapus] */


        FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.BLUE, {ease:FlxEase.expoIn});
    }
    else {
        /* [dihapus] */


        FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.WHITE);
    }
}

function wordle(bool:Bool){
    var targetTop:Int = 700;
    var targetLow:Int = -150;

    if (bool){
        FlxTween.tween(wordlelings1, {alpha: 1, y:targetTop}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings2, {alpha: 1, y:targetTop}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings3, {alpha: 1, y:targetTop}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings4, {alpha: 1, y:targetLow}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings5, {alpha: 1, y:targetLow}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings6, {alpha: 1, y:targetLow}, 0.5, {ease:FlxEase.quartOut});
    }
    else{
        FlxTween.tween(wordlelings1, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings2, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings3, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings4, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings5, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
        FlxTween.tween(wordlelings6, {alpha: 0}, 0.5, {ease:FlxEase.quartOut});
    }
}

function kevinMode(value:String){
    var bool = (value == "true");

    if (bool) {
        FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.ORANGE, {ease:FlxEase.expoIn});
    }
    else {
        FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.WHITE);
    }
}

var totalTimer:Float = FlxG.random.float(100, 1000);
function update(elapsed) {
    /* [dihapus] */

    camZooming = true;

    accuracyTxt.x = 20;
    accuracyTxt.y = 20;

    missesTxt.x = 20;
    missesTxt.y = 45;

    scoreTxt.x = 20;
    scoreTxt.y = 70;

    for (layer in wordleLayers) {
        moveLayer(layer, elapsed);
    }
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(
                camGame,
                {zoom: 1.5},
                0.5,
                {ease: FlxEase.quartOut}
            );

            FlxTween.tween(bg, {alpha: 1}, 0.5);

        case 4:
            camAngleOffset = 0;

            FlxTween.tween(
                camGame,
                {zoom: 0.67, angle: 359},
                2,
                {ease: FlxEase.backInOut}
            );

            FlxTween.tween(
                camGame.scroll,
                {x: 0, y: 0},
                2,
                {ease: FlxEase.expoInOut}
            );

        case 16:
            camGame.scroll.x = 0;
            camGame.scroll.y = 0;
            camGame.zoom = 0.67;
        
        case 20:
            FlxTween.tween(credits, {alpha:1}, 1);

        case 50:
            FlxTween.tween(credits, {alpha:0}, 1);

        case 144:
            FlxTween.tween(spongelord, {alpha: 1}, 0.25);
        
        case 908:
            FlxTween.tween(spongelord, {alpha: 0}, 0.5);
        
        case 912:

            wordle(true);
        case 1052:
            FlxTween.tween(kevin, {alpha:1}, 0.5);
            wordle(false);
        case 1312:
            FlxTween.tween(spongelord, {alpha: 1}, 0.25);
        case 1308:
            FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.WHITE, {ease:FlxEase.expoIn});
        case 1376:
            FlxTween.tween(spongelord, {x: spongelord.x + 300}, 1, {ease: FlxEase.expoInOut});
            FlxTween.tween(redglove, {alpha : 1}, 1);
        case 1436:
            FlxTween.color(bg,Conductor.crochet / 1000,bg.color,FlxColor.RED, {ease:FlxEase.expoIn});
            /* [dihapus] */
        case 1680, 1684, 1688, 1692:
            FlxTween.tween(
                redglove,
                {alpha: redglove.alpha - 1.0 / 4.0},
                0.1,
                {ease: FlxEase.expoOut}
            );

            FlxTween.tween(
                spongelord,
                {x: spongelord.x + (oldLordPos - spongelord.x) / 4.0},
                0.1,
                {ease: FlxEase.backOut}
            );
        case 1824:
            wordle(true);
        case 1952:
            FlxTween.tween(spongelord, {alpha: 0}, 0.25);
        case 2080:
            FlxTween.tween(spongelord, {alpha: 1}, 0.25);
            wordle(false);
    }
}

function beatHit(curBeat:Int) {
    if (beatMod > 0 && curBeat % beatMod == 0) {
        FlxTween.tween(
            spongelord.scale,
            {x: spongelord.scale.x * -1},
            0.3,
            {ease: FlxEase.expoOut}
        );
    }
}

function moveLayer(layer, elapsed) {
    var w = layer.width;
    var sprites = layer.sprites;
    var n = sprites.length;
    var totalWidth = w * n;
    var speed = 200 * layer.speedFactor;
    var offset = layer.offset;

    // Move all sprites
    for (spr in sprites) {
        spr.x += speed * elapsed;
    }

    if (speed > 0) {
        var rightBoundary = FlxG.width + offset;

        for (spr in sprites) {
            if (spr.x >= rightBoundary) {
                spr.x -= totalWidth;
            }
        }
    } else if (speed < 0) {
        var leftBoundary = offset - w;

        for (spr in sprites) {
            if (spr.x <= leftBoundary) {
                spr.x += totalWidth;
            }
        }
    }
}

function getWidth(spr) {
    if (spr == null) return 0;
    return spr.width;
}

function postUpdate(elapsed:Float)
{
    if (comboGroup != null) {
        comboGroup.x = FlxG.width - 150;
        comboGroup.y = 80;
    }
}

function shatterKevin(){
    /* [dihapus] */

    /* [dihapus] */

    /* [dihapus] */
    FlxTween.tween(kevin, {alpha:0}, 1.7);
}