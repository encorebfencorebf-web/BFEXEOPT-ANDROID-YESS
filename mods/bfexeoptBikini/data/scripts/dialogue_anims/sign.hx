//Juan Jose we love you

var sprite:FlxSprite = null;

var originalAngle:Float = 0;
var originalX:Float = 0;
var originalY:Float = 0;

var originalOriginX:Float = 0;
var originalOriginY:Float = 0;

var pivotX:Float = 0;
var pivotY:Float = 0;

var swingTime:Float = 0;

var amplitude:Float = 1;
var speed:Float = 3;

function start(target:FlxSprite){
    sprite = target;

    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    originalAngle = sprite.angle;
    originalX = sprite.x;
    originalY = sprite.y;

    originalOriginX = sprite.origin.x;
    originalOriginY = sprite.origin.y;

    pivotX = sprite.frameWidth * 0.5;
    pivotY = sprite.frameHeight;

    swingTime = 0;

    setAngle(0);
}

function update(delta:Float){
    if (sprite == null)
        return;

    swingTime += delta;

    setAngle(Math.sin(swingTime * speed) * amplitude);
}

function setAngle(newAngle:Float){
    var angleRad:Float = newAngle * Math.PI / 180;

    var cos:Float = Math.cos(angleRad);
    var sin:Float = Math.sin(angleRad);

    var pivotOffsetX:Float = pivotX - originalOriginX;
    var pivotOffsetY:Float = pivotY - originalOriginY;

    var rotatedX:Float = pivotOffsetX * cos - pivotOffsetY * sin;
    var rotatedY:Float = pivotOffsetX * sin + pivotOffsetY * cos;

    sprite.angle = newAngle;
    sprite.x = originalX - rotatedX + pivotOffsetX;
    sprite.y = originalY - rotatedY + pivotOffsetY;
}

function stop(){
    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    sprite.angle = originalAngle;
    sprite.x = originalX;
    sprite.y = originalY;

    sprite = null;
}