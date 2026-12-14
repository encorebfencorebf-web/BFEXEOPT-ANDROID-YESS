/* [dihapus] */
var tottalTimer:Float = FlxG.random.float(20, 100);

function create() {
    camGame.pixelPerfectRender = true;

    /* [dihapus] */










    pixelScript = scripts.getByName("pixel.hx");
    if (pixelScript == null) return;

    pixelScript.set("enablePixelUI", false);
    pixelScript.set("enableCameraHacks", false);
    pixelScript.set("enablePauseMenu", false);
    pixelScript.set("pixelNotesForDad", false);
}



function postCreate() {

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1280, 720, FlxColor.BLACK);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);

    gf.alpha = 0;
}


function update(elapsed:Float) {
    /* [dihapus] */


}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });

    }
}
