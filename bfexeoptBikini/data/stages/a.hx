import openfl.Lib;

function create() {
    /* [dihapus] */
    /* [dihapus] */ /* [dihapus] */ /* [dihapus] */
    /* [dihapus] */
    stage.getSprite("rflames").flipY = false;
}

function postCreate() {
    // tahan layar hitam sampai step 8
    camHUD.fade(FlxColor.BLACK, 0.001, false, null, true);

    bg_barnacles1.visible = false;
    bg_barnacles2.visible = false;
    fg_barnacles.visible = false;
}

var tottalTimer:Float = FlxG.random.float(1000, 5000);
function update(elapsed) {
    tottalTimer += elapsed;
    /* [dihapus] */
    /* [dihapus] */
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 8:
            // pudar dari hitam ke normal
            camHUD.fade(FlxColor.BLACK, 1.5, true);

        case 445:
            gacha.visible = false;
            bg_barnacles1.visible = true;
            bg_barnacles2.visible = true;
            fg_barnacles.visible = true;

        case 1226:
            bg_barnacles1.visible = false;
            bg_barnacles2.visible = false;
            gf.visible = false;
            boyfriend.flipX = false;

        case 1230:
            fg_barnacles.alpha = 0;

        case 1769:
            fg_barnacles.alpha = 1;
            fg_barnacles.visible = false;

        case 2277:
            bg_barnacles1.visible = true;
            bg_barnacles2.visible = true;
            fg_barnacles.visible = true;

        case 3469:
            /* [dihapus] */

        case 3816:
            saveSongScore();

        case 3820:
            FlxG.switchState(new ModState("BarnaclesCutscenesState"));
    }
}