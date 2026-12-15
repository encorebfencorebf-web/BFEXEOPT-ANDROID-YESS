// Script by Chezzar
public var nick:FlxSprite;

function create() {
    nick = new FlxSprite();
    nick.loadGraphic(Paths.image('logos/nick'));
    nick.scale.set(0.12, 0.12);
    nick.updateHitbox();
    nick.alpha = 0.8;
    nick.scrollFactor.set(0, 0);
    nick.cameras = [camHUD];
    nick.x = FlxG.width - nick.width - 30;
    nick.y = FlxG.height - nick.height - 30;
    add(nick);
}

function postCreate() {
    window.title = "HI I'M SPRINGRGBUD!!!!";
}

function onSongEnd() {
    window.title = "BIKINI HORRORS";
}

function hideSprite(name:String) {
    if (stage == null) return;
    var s = stage.getSprite(name);
    if (s != null) {
        s.alpha = 0;
        s.visible = false;
    }
}

function setAlpha(name:String, value:Float) {
    if (stage == null) return;
    var s = stage.getSprite(name);
    if (s != null) s.alpha = value;
}

function stepHit(curStep:Int) {
    if (curStep == 733) {
        boyfriend.y -= 70;
        dad.y -= 70;
    }

    if (curStep == 1807) {
        for (s in ["cielo", "fondo", "front", "atras"])
            setAlpha(s, 0);

        for (s in ["fondoFinal", "montanaOne", "montanaTwo", "calle", "edificio"])
            setAlpha(s, 1);

        dad.x += 200;
        dad.y -= 450;
        boyfriend.x -= 1150;
        boyfriend.y += 450;
        boyfriend.scrollFactor.set(1.5, 1.5);
    }
}

function destroy() {
    if (nick != null) nick.destroy();
}