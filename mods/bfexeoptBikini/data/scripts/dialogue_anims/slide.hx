var sprite:FlxSprite = null;
var originalY:Float = 0;

function start(target:FunkinSprite){
    sprite = target;

    if (sprite == null)
        return;

    originalY = sprite.y;

    FlxTween.cancelTweensOf(sprite);

    sprite.y = originalY + 15;

    FlxTween.tween(sprite, {
        y: originalY,
        alpha: 1
    }, 0.6, {
        ease: FlxEase.expoOut
    });
}

function update(delta:Float){
    //doesn't need it, just here so you know you can use it if needed
    //idk this is kinda THE animation script. I think it should have it.
}

function stop(){
    if (sprite == null)
        return;

    FlxTween.cancelTweensOf(sprite);

    sprite.y = originalY;
    sprite.alpha = 1;

    sprite = null;
}