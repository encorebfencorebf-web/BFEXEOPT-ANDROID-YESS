import hxvlc.flixel.FlxVideoSprite;

var vid:FlxVideoSprite;
var waktu:Float = 0;
var selesai:Bool = false;

function postCreate() {
    // Tombol mobile: A = skip video
    addButton("A");
    addButtonCamera();

    startVideo("fortnite/castigados");
}

function startVideo(name:String) {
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
    waktu += elapsed;
    // jeda kecil supaya tidak langsung ter-skip
    if (waktu > 0.5 && controls.ACCEPT) onFinish();
}

function onFinish() {
    if (selesai) return; // cegah dipanggil dua kali
    selesai = true;

    if (vid != null) {
        vid.stop();
        remove(vid);
        vid.destroy();
        vid = null;
    }
    FlxG.switchState(new ModState("VersionHandler"));
}
