var acid:FlxSprite;
var acid2:FlxSprite;
var acid3:FlxSprite;
var acid4:FlxSprite;
var acid5:FlxSprite;
var logo:FlxSprite;

// Spritesheet LAVA di-resize 40% -> skala dikali 2.5 (0.85 x 2.5 = 2.125)
// Angka pastinya ada di resize_report.txt (scale_mult) x 0.85
var acidScale:Float = 2.125;


function postCreate()
{
    acid = new FlxSprite(190.9, 880);
    acid.frames = Paths.getSparrowAtlas('stages/TPM/LAVA');
    acid.animation.addByPrefix('LAVA', 'LAVA', 24, true);
    acid.cameras = [camHUD];
    acid.scale.set(acidScale, acidScale);
    acid.updateHitbox();
    acid.animation.play('LAVA');
    add(acid);

    acid2 = new FlxSprite(668.9, 880);
    acid2.frames = Paths.getSparrowAtlas('stages/TPM/LAVA');
    acid2.animation.addByPrefix('LAVA', 'LAVA', 24, true);
    acid2.cameras = [camHUD];
    acid2.scale.set(acidScale, acidScale);
    acid2.updateHitbox();
    acid2.animation.play('LAVA');
    add(acid2);

    acid3 = new FlxSprite(1147.5, 880);
    acid3.frames = Paths.getSparrowAtlas('stages/TPM/LAVA');
    acid3.animation.addByPrefix('LAVA', 'LAVA', 24, true);
    acid3.cameras = [camHUD];
    acid3.scale.set(acidScale, acidScale);
    acid3.updateHitbox();
    acid3.animation.play('LAVA');
    add(acid3);

    acid4 = new FlxSprite(-286, 880);
    acid4.frames = Paths.getSparrowAtlas('stages/TPM/LAVA');
    acid4.animation.addByPrefix('LAVA', 'LAVA', 24, true);
    acid4.cameras = [camHUD];
    acid4.scale.set(acidScale, acidScale);
    acid4.updateHitbox();
    acid4.animation.play('LAVA');
    add(acid4);

    acid5 = new FlxSprite(-764.9, 880);
    acid5.frames = Paths.getSparrowAtlas('stages/TPM/LAVA');
    acid5.animation.addByPrefix('LAVA', 'LAVA', 24, true);
    acid5.cameras = [camHUD];
    acid5.scale.set(acidScale, acidScale);
    acid5.updateHitbox();
    acid5.animation.play('LAVA');
    add(acid5);

    moveAcid(acid, 190.9);
    moveAcid(acid2, 668.9);
    moveAcid(acid3, 1147.5);
    moveAcid(acid4, -286);
    moveAcid(acid5, -764.9);




    logo = new FlxSprite(20, 20);
    logo.loadGraphic(Paths.image("stages/TPM/logopura"));
    logo.cameras = [camHUD];
    logo.scale.set(0.7, 0.7);
    logo.alpha = 0;
    logo.updateHitbox();
    logo.screenCenter();
    add(logo);
}
//478.9


function moveAcid(sprite:FlxSprite, startX:Float)
{
    FlxTween.tween(sprite, {x: startX + 478.9}, 3, {
        ease: FlxEase.linear,
        onComplete: function(twn:FlxTween)
        {
            sprite.x = startX;
            moveAcid(sprite, startX);
        }
    });
}

function stepHit() { 

    if (curStep == 1167) {
       acid.y = -150;
       acid2.y = -150;
       acid3.y = -150;
       acid4.y = -150;
       acid5.y = -150;

       FlxTween.tween(acid, {y: 520}, 2, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 520}, 2, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 520}, 2, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 520}, 2, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 520}, 2, {ease: FlxEase.quintOut});
    }

    if (curStep == 1312) {
       FlxTween.tween(acid, {y: 420}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 420}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 420}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 420}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 420}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1328) {
       FlxTween.tween(acid, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 500}, 0.4, {ease: FlxEase.quintOut});
    }
    
    if (curStep == 1344) {
       FlxTween.tween(acid, {y: 400}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 400}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 400}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 400}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 400}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1360) {
       FlxTween.tween(acid, {y: 470}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 470}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 470}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 470}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 470}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1376) {
       FlxTween.tween(acid, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 500}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1392) {
       FlxTween.tween(acid, {y: 560}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 560}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 560}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 560}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 560}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1408) {
       FlxTween.tween(acid, {y: 540}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 540}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 540}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 540}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 540}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1412) {
       FlxTween.tween(acid, {y: 520}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 520}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 520}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 520}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 520}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1416) {
       FlxTween.tween(acid, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 500}, 0.4, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 500}, 0.4, {ease: FlxEase.quintOut});
    }

    if (curStep == 1420) {
       FlxTween.tween(acid, {y: -1400}, 0.5, {ease: FlxEase.backIn});
       FlxTween.tween(acid2, {y: -1400}, 0.5, {ease: FlxEase.backIn});
       FlxTween.tween(acid3, {y: -1400}, 0.5, {ease: FlxEase.backIn});
       FlxTween.tween(acid4, {y: -1400}, 0.5, {ease: FlxEase.backIn});
       FlxTween.tween(acid5, {y: -1400}, 0.5, {ease: FlxEase.backIn});
    }

    if (curStep == 1679) {
       FlxTween.tween(acid, {y: 880}, 1, {ease: FlxEase.quintOut});
       FlxTween.tween(acid2, {y: 880}, 1, {ease: FlxEase.quintOut});
       FlxTween.tween(acid3, {y: 880}, 1, {ease: FlxEase.quintOut});
       FlxTween.tween(acid4, {y: 880}, 1, {ease: FlxEase.quintOut});
       FlxTween.tween(acid5, {y: 880}, 1, {ease: FlxEase.quintOut});
    }

    if (curStep == 2480) {
       logo.alpha = 1;
    }
}

function destroy() {
    // [OPT] pembersihan otomatis
    if (acid != null) acid.destroy();
    if (acid2 != null) acid2.destroy();
    if (acid3 != null) acid3.destroy();
    if (acid4 != null) acid4.destroy();
    if (acid5 != null) acid5.destroy();
    if (logo != null) logo.destroy();
}
