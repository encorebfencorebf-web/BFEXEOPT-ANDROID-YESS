var sprite:FlxSprite = null;
var originalY:Float = 0;
var originalX:Float = 0;

var amplitude:Float = 10;

function start(target:FunkinSprite){
    sprite = target;

    if (sprite == null)
        return;

    originalX = sprite.x;
    originalY = sprite.y;

    FlxTween.cancelTweensOf(sprite);
}

function update(delta:Float){
    if (sprite == null)
        return;

    var randX:Float=FlxG.random.float(0,1);
    var randY:Float=FlxG.random.float(0,1);

    sprite.x = originalX + randX * amplitude;
    sprite.y = originalY +randY * amplitude;
}

function stop(){
    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    sprite.y = originalY;
    sprite.x = originalX;

    sprite = null;
}