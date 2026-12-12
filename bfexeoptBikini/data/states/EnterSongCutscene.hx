import hxvlc.flixel.FlxVideoSprite;
import flixel.FlxG;

var timer:Float = 0;
var vid:FlxVideoSprite;
var selesai:Bool = false;

function postCreate() {
    // Tombol mobile: A = skip cutscene
    addButton("A");
    addButtonCamera();

    startVideo(FlxG.save.data.cutsceneToPlay);
}

function startVideo(name:String) {
    trace("trying " + name);

    if (name == null || name == "") {
        onFinish();
        return;
    }

    vid = new FlxVideoSprite();
    vid.antialiasing = false;
    add(vid);

    vid.bitmap.onFormatSetup.add(function() {
        vid.setGraphicSize(FlxG.width, FlxG.height);
        vid.updateHitbox();
        vid.screenCenter();
    });

    if (vid.load(Paths.video(name, "mp4"))) {
        vid.bitmap.onEndReached.add(onFinish);
        vid.play();
    } else {
        onFinish();
    }
}

function update(elapsed:Float) {
    if (selesai) return;
    timer += elapsed;
    if (timer < 0.2) return;

    // controls.ACCEPT = Enter/Space di keyboard + tombol A di layar
    if (controls.ACCEPT) onFinish();
}

function onFinish() {
    if (selesai) return;
    selesai = true;

    FlxG.save.data.cutsceneToPlay = null;

    if (vid != null) {
        vid.stop();
        remove(vid);
        vid.destroy();
        vid = null;
    }

    FlxG.switchState(new PlayState());
}
