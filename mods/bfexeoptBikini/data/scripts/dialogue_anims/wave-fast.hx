
var sprite:FlxSprite = null;

var originalX:Float = 0;
var originalY:Float = 0;
var originalAngle:Float = 0;
var originalScaleX:Float = 1;
var originalScaleY:Float = 1;

var moveTime:Float = 0;

var amplitudeX:Float = 45;
var amplitudeY:Float = 20;
var amplitudeAngle:Float = 3;

var speedX:Float = 5;
var speedY:Float = 10;
var speedAngle:Float = 4;

var baseScaleX:Float = 1;

function start(target:FlxSprite){
    sprite = target;

    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    originalX = sprite.x;
    originalY = sprite.y;
    originalAngle = sprite.angle;

    originalScaleX = sprite.scale.x;
    originalScaleY = sprite.scale.y;
    baseScaleX = originalScaleX;

    moveTime = 0;
}

function update(delta:Float){
    if (sprite == null)
        return;

    moveTime += delta;

    var offsetX:Float = Math.sin(moveTime * speedX) * amplitudeX;
    var offsetY:Float = Math.sin(moveTime * speedY) * amplitudeY;
    var offsetAngle:Float = Math.sin(moveTime * speedAngle) * amplitudeAngle;

    sprite.x = originalX + offsetX;
    sprite.y = originalY + offsetY;
    sprite.angle = originalAngle + offsetAngle;

    sprite.scale.x = Math.sin(moveTime * speedX / 4.0) * baseScaleX;
}

function stop(){
    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    sprite.angle = originalAngle;
    sprite.x = originalX;
    sprite.y = originalY;
    sprite.scale.x = baseScaleX;

    sprite = null;
}
