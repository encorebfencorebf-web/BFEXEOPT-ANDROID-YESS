import BaseFreeplay;

var flash:FlxSprite = new FlxSprite();

function customLoad(baseFree:BaseFreeplay){
    PlayState.loadSong("abuela", "hard");
    FlxG.switchState(new PlayState());
}

function postBgCreate(shopState, baseFree:BaseFreeplay){
    flash.makeGraphic(1, 1, FlxColor.WHITE); flash.scale.set(1280, 720); flash.updateHitbox();
    flash.alpha = 0;
    flash.scrollFactor.set(0,0);
}

function onSongTransitionFinished(shopState, baseFree:BaseFreeplay){
    flash.alpha = 1;
    FlxG.sound.play(Paths.sound("cam_flash"));
    shopState.add(flash);
    FlxTween.tween(flash, {alpha:0},1);
}
