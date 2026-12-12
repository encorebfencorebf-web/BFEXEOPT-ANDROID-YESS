
var sprite:FlxSprite = null;

var originalAngle:Float = 0;
var originalX:Float = 0;
var originalY:Float = 0;

var bounceTime:Float = 0;

var amplitude:Float = 58;
var speed:Float = 3;

var tweenId:Int = 0;

var baseScaleX:Float;
var baseScaleY:Float;

function start(target:FlxSprite){
    if (target == null)
        return;

    sprite = target;
    tweenId++;

    FlxTween.cancelTweensOf(sprite);

    originalAngle = sprite.angle;
    originalX = sprite.x;
    originalY = sprite.y;

    bounceTime = 0;

    baseScaleX = sprite.scale.x;
    baseScaleY = sprite.scale.y;
}

function update(delta:Float){
    if (sprite == null)
        return;

    bounceTime += delta;

    var bounce:Float = Math.abs(Math.sin(bounceTime * speed));

    var offsetY:Float = bounce * amplitude;

    sprite.y = originalY - offsetY;

    var stretch:Float = bounce * 0.05;

    sprite.scale.x = baseScaleX * (1.0 - stretch);
    sprite.scale.y = baseScaleY * (1.0 + stretch);
}

function stop(){
    if (sprite == null)
        return;

    tweenId++;

    FlxTween.cancelTweensOf(sprite);


    sprite.x = originalX;
    sprite.y = originalY;
    sprite.angle = originalAngle;
    sprite.scale.set(baseScaleX,baseScaleY);

    sprite = null;
}
