var sprite:FlxSprite = null;
var originalY:Float = 0;
var originalX:Float = 0;

var vel:Float = 0;
var accel:Float = 60;

function start(target:FunkinSprite) {
    sprite = target;

    if (sprite == null)
        return;

    originalX = sprite.x;
    originalY = sprite.y;

    vel = 0;

    FlxTween.cancelTweensOf(sprite);
}

function update(delta:Float) {
    if (sprite == null)
        return;

    vel += accel * delta;
    sprite.x += vel * delta;
}

function stop() {
    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    sprite.y = originalY;
    sprite.x = originalX;

    vel = 0;
    sprite = null;
}