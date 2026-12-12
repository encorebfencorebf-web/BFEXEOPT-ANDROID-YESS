import BaseFreeplay;
import openfl.display.BlendMode;

var overlay:FlxSprite = new FlxSprite();

function doShow():Bool {
    return FlxG.save.data.cg;
}

function postBgCreate(shopState, baseFree:BaseFreeplay) {
    overlay.makeGraphic(1, 1, FlxColor.RED); overlay.scale.set(1280, 720); overlay.updateHitbox();
    shopState.add(overlay);
    overlay.alpha = 0;
    overlay.scrollFactor.set(0, 0);
}

function onSongTransitionStarted(shopState, baseFree:BaseFreeplay) {
    overlay.alpha = 0;
}

function onSelect(shopState, baseFree:BaseFreeplay, lockId:Int) {
    trace("I am being called");
    trace(lockId);

    if (lockId == 0)
        return;

    FlxTween.cancelTweensOf(overlay);
    FlxTween.cancelTweensOf(baseFree.songTitle);
    FlxTween.cancelTweensOf(FlxG.sound.music);
    FlxTween.cancelTweensOf(baseFree.border);

    baseFree.border.alpha = 0;
    overlay.alpha = 1;
    FlxG.sound.music.volume = 0;
    baseFree.songTitle.color = FlxColor.WHITE;
}

function onDeselect(shopState, baseFree:BaseFreeplay, lockId:Int) {
    if (lockId == 0)
        return;

    FlxTween.cancelTweensOf(baseFree.border);
    FlxTween.cancelTweensOf(overlay);
    FlxTween.cancelTweensOf(baseFree.songTitle);
    FlxTween.cancelTweensOf(FlxG.sound.music);
    FlxTween.cancelTweensOf(FlxG.camera);

    overlay.alpha = 0;
    FlxG.sound.music.volume = 1;

    baseFree.songTitle.color = FlxColor.BLACK;
    baseFree.border.alpha = 1;
}