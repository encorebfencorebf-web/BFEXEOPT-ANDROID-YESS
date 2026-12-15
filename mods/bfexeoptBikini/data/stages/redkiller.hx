var canShake:Bool = false;
var shakeTimer:Float = 0;
var shakeDuration:Float = 3;

var blackOverlay;

function create() {

    camGame.bgColor = 0x000000FF;
}

function onSongStart() {
    blackOverlay.alpha = 0;
}

function startShake(duracion:Float) {
    canShake = true;
    shakeTimer = duracion;
}

function update(elapsed:Float) {

    if (canShake) {
        FlxG.camera.shake(0.03, 0.03);

        shakeTimer -= elapsed;

        if (shakeTimer <= 0) {
            canShake = false;
        }
    }
}

function postCreate() {

    camZooming = true;

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK); // [OPT] makeGraphic 1280x720 -> 1x1
    blackOverlay.scale.set(1280, 720);
    blackOverlay.updateHitbox();
    blackOverlay.antialiasing = false;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;

    wot = new FlxSprite();
    wot.loadGraphic(Paths.image("stages/redkiller/wot"));
    wot.scale.set(0.5, 0.5);
    wot.scrollFactor.set(0, 0);
    wot.alpha = 0;
    wot.cameras = [camHUD];
    wot.updateHitbox();
    wot.screenCenter();
    add(wot);
}



function stepHit() {

    if (curStep == 1258) {
        laser.alpha = 1;
        laser.playAnim("idle");
    }

    if (curStep == 788) {
        guest.alpha = 1;
        guest.playAnim("idle");
    }

    if (curStep == 816) {
        fondo.alpha = 0;
        red_KILLER.alpha = 1;
    }

    if (curStep == 818) {

        startShake(0.2);
    }

    if (curStep == 829) {
        guest.alpha = 0;
    }

    if (curStep == 944) {
         FlxTween.tween(baile1, {alpha: 1}, 0.8);
         FlxTween.tween(baile2, {alpha: 1}, 0.8);
         FlxTween.tween(baile3, {alpha: 1}, 0.8);
         FlxTween.tween(baile4, {alpha: 1}, 0.8);
         FlxTween.tween(baile5, {alpha: 1}, 0.8);
         FlxTween.tween(baile6, {alpha: 1}, 0.8);
         FlxTween.tween(baile7, {alpha: 1}, 0.8);
         FlxTween.tween(baile8, {alpha: 1}, 0.8);
         FlxTween.tween(baile9, {alpha: 1}, 0.8);
         FlxTween.tween(baile10, {alpha: 1}, 0.8);
         FlxTween.tween(baile11, {alpha: 1}, 0.8);
         FlxTween.tween(baile12, {alpha: 1}, 0.8);
    }

    if (curStep == 1267) {
        dad.alpha = 0;
    }

    if (curStep == 1280) {
        wot.alpha = 1;
    }

    if (curStep == 535) {
         FlxTween.tween(strumLines.members[3].characters[0], {y: 4300}, 1.5, {ease: FlxEase.quartOut});
    }

    if (curStep == 672) {
         FlxTween.tween(strumLines.members[3].characters[0], {alpha: 0}, 7);
         dad.x = dad.x - 300;
    }

    if (curStep == 796) {
         dad.x = dad.x + 300;
    }
}
