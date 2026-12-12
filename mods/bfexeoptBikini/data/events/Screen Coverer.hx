var screenCoverer:FunkinSprite;
var alphaTween:FlxTween = null;
var coverOnGame:Bool = false;
var lastCam:String = "";
var lastLayer:String = "";

function postCreate() {
    screenCoverer = new FunkinSprite().makeSolid(FlxG.width, FlxG.height, 0xFFFFFFFF);
    screenCoverer.scrollFactor.set(0, 0);
    screenCoverer.zoomFactor = 0;
    screenCoverer.active = false;   // tidak perlu update() sendiri
    screenCoverer.visible = false;  // tidak digambar selama transparan

    screenCoverer.colorTransform.color = 0xFF000000;
    screenCoverer.colorTransform.alphaMultiplier = 0;
}

function updateVisible() {
    screenCoverer.visible = screenCoverer.colorTransform.alphaMultiplier > 0;
}

function onEvent(eventEvent) {
    if (eventEvent.event.name != "Screen Coverer") return;
    var params:Array = eventEvent.event.params;

    // Pindah layer/kamera hanya kalau berubah
    if (lastCam != params[6] || lastLayer != params[7]) {
        lastCam = params[6];
        lastLayer = params[7];

        remove(screenCoverer);
        insert(lastLayer == 'front' ? members.length - 1 : 0, screenCoverer);

        coverOnGame = lastCam == "camGame";
        screenCoverer.cameras = [coverOnGame ? camGame : camHUD];
        if (!coverOnGame) screenCoverer.angle = 0;
    }

    screenCoverer.colorTransform.color = params[1];

    if (alphaTween != null) {
        alphaTween.cancel();
        alphaTween = null;
    }

    if (params[0] == false) {
        screenCoverer.colorTransform.alphaMultiplier = params[2];
        updateVisible();
    } else {
        screenCoverer.visible = true;

        var flxease:String = params[4] + (params[4] == "linear" ? "" : params[5]);
        alphaTween = FlxTween.tween(
            screenCoverer.colorTransform,
            {alphaMultiplier: params[2]},
            ((Conductor.crochet / 4) / 1000) * params[3],
            {
                ease: Reflect.field(FlxEase, flxease),
                onComplete: function(_) {
                    alphaTween = null;
                    updateVisible();
                }
            }
        );
    }
}

function postUpdate(elapsed:Float) {
    if (coverOnGame && screenCoverer.visible)
        screenCoverer.angle = -camGame.angle;
}