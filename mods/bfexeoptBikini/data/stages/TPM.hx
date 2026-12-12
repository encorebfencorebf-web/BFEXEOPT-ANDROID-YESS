import openfl.display.BlendMode;


/* [dihapus] */
/* [dihapus] */
/* [dihapus] */

function postCreate() {
        blackOverlay = new FlxSprite();
        blackOverlay.makeGraphic(1, 1, FlxColor.BLACK); // [OPT] makeGraphic 1280x720 -> 1x1
        blackOverlay.scale.set(1280, 720);
        blackOverlay.updateHitbox();
        blackOverlay.antialiasing = false;
        blackOverlay.scrollFactor.set(0, 0);
        blackOverlay.alpha = 1;
        blackOverlay.cameras = [camHUD];
        add(blackOverlay);
    

        gf.alpha = 0;

        green = new FlxSprite();
        green.makeGraphic(1280, 720, 0xFF197800);
        green.scrollFactor.set(0, 0);
        green.scale.x = 5;
        green.scale.y = 5;
        green.alpha = 1;
        green.cameras = [camGame];
        insert(0, green);
        add(green);



    randomCharacterAnim(tammy, "blink");
    randomCharacterAnim(temmy, "look");
    randomCharacterAnim(tommy, "struggle");
    taeounny.playAnim("idle");

    taeounny.alpha = 0;
    rope5.alpha = 0;

    FlxTween.tween(
            putocraneo,
            { y: putocraneo.y + 5 }, 
            0.3,               
            {
                ease: FlxEase.sineInOut,
                type: FlxTween.PINGPONG
            }
        );
}

function onSongStart() {
    remove(blackOverlay);
    blackOverlay.destroy();
}

function putaMierda(activar:Bool) {
    if (activar) {
        tweenGradiente = FlxTween.tween(
            gradiente,
            { alpha: 0.4 },
            1.1,
            {
                ease: FlxEase.sineInOut,
                type: FlxTween.PINGPONG
            }
        );
    } else {
        if (tweenGradiente != null) {
            tweenGradiente.cancel();
            tweenGradiente = null;
        }
    }
}

function randomCharacterAnim(sprite:FlxSprite, altAnim:String)
{
    new FlxTimer().start(FlxG.random.float(5, 15), function(timer:FlxTimer)
    {
        sprite.playAnim(altAnim, true);

        sprite.animation.finishCallback = function(animName:String)
        {
            if (animName == altAnim)
            {
                sprite.playAnim("idle", true);
                randomCharacterAnim(sprite, altAnim);
            }
        };
    });
}



function stepHit() { 

    if (curStep == 2) {
        camGame.angle = 180;

        putoacido.y = putoacido.y + 1710;
    }

    if (curStep == 32) {
        FlxTween.tween(camGame, {angle: 0}, 1.8, {
        ease: FlxEase.smootherStepInOut
        });

        FlxTween.tween(putoacido, {y: putoacido.y - 1710}, 4.2, {ease: FlxEase.quintOut});
    }

    if (curStep == 2) {
        putaMierda(true);

    }

    if (curStep == 576) {
        FlxTween.tween(putocraneo, {x: putocraneo.x + 2480}, 35);
    }

    if (curStep == 1024) {
        rope1.playAnim("broke");
        rope2.playAnim("broke");
        rope3.playAnim("broke");
        rope4.playAnim("broke");
        rope5.playAnim("broke");

        tammy.alpha = 0;
        temmy.alpha = 0;
        timmy.alpha = 0;
        tommy.alpha = 0;
    }

    if (curStep == 1372) {
        taeounny.alpha = 1;
        rope5.alpha = 1;
    }

    if (curStep == 1404) {
        taeounny.alpha = 0;
        rope5.alpha = 0;
    }

    if (curStep == 1424) {
        putaMierda(false);

        putofondo.alpha = 0;
        putoacido.alpha = 0;
        putopuente.alpha = 0;
        gradiente.alpha = 0;
        putocraneo.alpha = 0;

        rope1.alpha = 0;
        rope2.alpha = 0;
        rope3.alpha = 0;
        rope4.alpha = 0;


    }

    if (curStep == 1680) {
        boyfriend.alpha = 0;
        dad.alpha = 0;

        dad.x = dad.x + 230;
        boyfriend.x = boyfriend.x - 230;

        /* [dihapus] */
        /* [dihapus] */

        /* [dihapus] */
        /* [dihapus] */

        /* [dihapus] */
        /* [dihapus] */

        FlxTween.color(green, 0.05, 0xFF197800, FlxColor.BLACK);

    }

    if (curStep == 1681) {
        FlxTween.tween(dad, {alpha: 1}, 1);
    }

    if (curStep == 1798) {
        for (strum in playerStrums.members)
                if (strum != null)
                    FlxTween.tween(strum, {alpha: 1}, 0.3);

            for (strum in cpuStrums.members)
                if (strum != null)
                    FlxTween.tween(strum, {alpha: 1}, 0.3);

            for (strumLine in strumLines) {
                for (note in strumLine.notes) {
                    FlxTween.tween(note, {alpha: 1}, 0.3);
                }
            }
    }

    if (curStep == 1808) {
        FlxTween.tween(boyfriend, {alpha: 1}, 1);
    }

    if (curStep == 1872) {

        FlxTween.tween(gf, {alpha: 1}, 7);
    }

    if (curStep == 1932) {
        FlxTween.color(green, 0.3, FlxColor.BLACK, 0xFFFF0000);
    }

    if (curStep == 2064) {
        green.alpha = 0;

        putaMierda(true);
        putofondo.alpha = 1;
        putoacido.alpha = 1;
        putopuente.alpha = 1;
        gradiente.alpha = 1;

        rope1.alpha = 1;
        rope2.alpha = 1;
        rope3.alpha = 1;
        rope4.alpha = 1;

        /* [dihapus] */
        /* [dihapus] */

        gf.alpha = 0;
    }

    if (curStep == 2466) {
        castigador.alpha = 1;
    }

    if (curStep == 2480) {
        putaMierda(false);

        putofondo.alpha = 0;
        putoacido.alpha = 0;
        putopuente.alpha = 0;
        gradiente.alpha = 0;
        boyfriend.alpha = 0;
        dad.alpha = 0;

        castigador.alpha = 0;

        rope1.alpha = 0;
        rope2.alpha = 0;
        rope3.alpha = 0;
        rope4.alpha = 0;

        tammy.alpha = 0;
        temmy.alpha = 0;
        timmy.alpha = 0;
        tommy.alpha = 0;
    }

}