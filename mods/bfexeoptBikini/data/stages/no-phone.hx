
static var aikaChar:Character;

function postCreate() {

    aikaChar = new Character(aika.x - 38, aika.y + 83, "aika_hypno", true);
    add(aikaChar); 
    tuto.cameras = [camHUD];
    tuto.y += 100;
    tuto.angle = 5;
    tuto.alpha = 0;
}

function stepHit(curStep:Int) {

    switch (curStep) {

        case 1:
            boyfriend.cameraOffset.x = -100;
            dad.cameraOffset.x = 120;

        case 52:
            if (FlxG.save.data.mech == false) {
                FlxTween.tween(tuto, {alpha : 1, y : tuto.y - 100, angle : -1}, 1.33, {ease: FlxEase.quadOut});
            }
        case 64, 80, 96, 112, 128, 144, 160, 176:
            if (FlxG.save.data.mech == false) {
            FlxTween.tween(tuto, {alpha : 1, angle : tuto.angle * -1}, .2, {ease: FlxEase.quadOut, onComplete:function(_){
                FlxTween.tween(tuto, {alpha : .66}, 1, {ease: FlxEase.expoOut});
            }});
            }
        case 192:
            if (FlxG.save.data.mech == false) {
            FlxTween.tween(tuto, {alpha : 0, y : tuto.y + 100, angle: -5}, 1, {ease: FlxEase.quadOut});
            } 
        case 188:
            dad.cameraOffset.x = -80;
        case 218:
            boyfriend.cameraOffset.x = -270;
        case 272:
            sergio.playAnim("walk");
        case 416:
            zipi.playAnim("walk");
        case 576:
            sergio.playAnim("walk");
        case 640:
            zipi.playAnim("walk");
        case 736:
            zipi.playAnim("walk");
        case 784:
            zipi.playAnim("walk");
    }
}