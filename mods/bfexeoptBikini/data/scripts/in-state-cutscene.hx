import hxvlc.flixel.FlxVideoSprite;
import flixel.FlxCamera;
importScript("data/states/BFEXEOPT");

var callback:Void->Void = null;
var vid:FlxVideoSprite = null;
var vidCam:FlxCamera = null;
var finished:Bool = true;

// ===== ANTI-FREEZE =====
var pendingFinish:Bool = false;   // event dari thread video hanya menaikkan bendera ini
var needLayout:Bool = false;      // ukuran video diatur di update() (thread utama)
var videoStarted:Bool = false;    // true setelah format video siap
var loadWait:Float = 0;           // lama menunggu video siap / mulai bergerak
var stallTime:Float = 0;          // lama posisi video tidak bergerak
var lastPos:Float = -1;
var LOAD_TIMEOUT:Float = 8;       // detik: video tidak siap / tidak mulai -> lewati
var STALL_TIMEOUT:Float = 4;      // detik: video diam di tengah jalan -> lewati
var END_STALL:Float = 1;          // detik: video diam di ujung akhir -> anggap selesai

function startVideo(name:String, ?theCallback:Void->Void, ?ext:String) {
    // Kalau masih ada video lama, bersihkan dulu tanpa memanggil callback-nya
    if (vid != null) cleanup();

    callback = theCallback;
    if (ext == null) ext = "mp4";   // pengganti ??= (tidak didukung di semua versi hscript)
    finished = false;
    pendingFinish = false;
    needLayout = false;
    videoStarted = false;
    loadWait = 0;
    stallTime = 0;
    lastPos = -1;

    // camHUD hanya ada di PlayState. Di state biasa (ModState) buat kamera sendiri.
    vidCam = new FlxCamera();
    vidCam.bgColor = 0x00000000;
    FlxG.cameras.add(vidCam, false);

    vid = new FlxVideoSprite();
    vid.cameras = [vidCam];
    add(vid);

    // Event video datang dari thread lain: hanya naikkan bendera,
    // semua pekerjaan sebenarnya dilakukan di update() (thread utama).
    vid.bitmap.onFormatSetup.add(function() {
        videoStarted = true;
        needLayout = true;
    });
    vid.bitmap.onEndReached.add(markFinished);
    vid.bitmap.onEncounteredError.add(function(msg:String) {
        trace("VIDEO ERROR: " + msg);
        markFinished();
    });

    if (vid.load(Paths.video(name, ext))) {
        vid.play();
    } else {
        trace("VIDEO gagal dimuat: " + name);
        pendingFinish = true;
    }
}

function markFinished() {
    pendingFinish = true;
}

function getVideoPos():Float {
    var p:Float = -1;
    try { p = vid.bitmap.position; } catch (e:Dynamic) {}
    return p;
}

function layoutVideo() {
    if (vid == null) return;
    vid.setGraphicSize(FlxG.width, FlxG.height);
    vid.updateHitbox();
    vid.screenCenter();
}

function update(elapsed:Float) {
    if (vid == null) return;

    // selesai dari event / tombol ENTER / error
    if (pendingFinish || controls.ACCEPT || FlxG.keys.justPressed.ENTER) {
        onFinish();
        return;
    }

    if (needLayout) {
        needLayout = false;
        layoutVideo();
    }

    // video tidak pernah siap (kadang tidak ter-load)
    if (!videoStarted) {
        loadWait += elapsed;
        if (loadWait >= LOAD_TIMEOUT) {
            trace("VIDEO timeout: tidak pernah siap, dilewati");
            onFinish();
        }
        return;
    }

    var pos:Float = getVideoPos();
    if (pos < 0) return;   // posisi tidak bisa dibaca: jangan menebak

    // siap tapi belum mulai bergerak (buffering)
    if (pos == 0) {
        loadWait += elapsed;
        if (loadWait >= LOAD_TIMEOUT) {
            trace("VIDEO timeout: tidak mulai bergerak, dilewati");
            onFinish();
        }
        return;
    }

    // video sudah jalan: cek freeze
    if (pos == lastPos) {
        stallTime += elapsed;
        var limit:Float = (pos >= 0.97) ? END_STALL : STALL_TIMEOUT;
        if (stallTime >= limit) {
            trace("VIDEO stuck di posisi " + pos + ", dilewati");
            onFinish();
        }
    } else {
        stallTime = 0;
        lastPos = pos;
    }
}

function cleanup() {
    if (vid != null) {
        var v = vid;
        vid = null;
        try {
            v.bitmap.onEndReached.remove(markFinished);
            v.stop();
        } catch (e:Dynamic) {}
        remove(v);
        v.destroy();
    }

    if (vidCam != null) {
        var c = vidCam;
        vidCam = null;
        if (FlxG.cameras.list.contains(c))
            FlxG.cameras.remove(c);
    }
}

function onFinish() {
    if (finished) return; // cegah callback terpanggil dua kali
    finished = true;
    pendingFinish = false;

    cleanup();

    var cb = callback;
    callback = null;
    if (cb != null) cb();
}

function destroy() {
    // Jangan panggil callback saat state ditutup, cukup bersihkan video
    callback = null;
    finished = true;
    cleanup();
}
