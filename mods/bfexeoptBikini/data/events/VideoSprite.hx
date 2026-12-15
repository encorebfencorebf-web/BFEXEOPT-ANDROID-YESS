// Script by Aika (perbaikan: video langsung hilang / tidak diputar / freeze)
import hxvlc.flixel.FlxVideoSprite;
import flixel.FlxG;
import flixel.FlxCamera;

public var currentVid:FlxVideoSprite;
var vidList:Map<String, FlxVideoSprite> = [];
var camVideo:FlxCamera;

// ===== Status video yang sedang aktif =====
var currentName:String = "";
var started:Bool = false;          // true setelah waktu video benar-benar maju
var retried:Bool = false;          // sudah dicoba ulang sekali
var endedFlag:Bool = false;        // dinaikkan oleh onEndReached, diproses di update()
var loadTime:Float = 0;            // lama menunggu video mulai
var playTime:Float = 0;            // lama tampil sejak mulai (waktu nyata)
var stallTime:Float = 0;           // lama waktu video tidak maju
var idleTime:Float = 0;            // lama video tidak "playing"
var resumeTimer:Float = 0;
var resumeTries:Int = 0;
var lastTime:Float = -1;
var dbgTimer:Float = 0;
var pendingLayout:Array<Dynamic> = [];

var RETRY_TIMEOUT:Float = 3;       // detik: belum mulai -> muat ulang sekali
var LOAD_TIMEOUT:Float = 8;        // detik: tetap tidak mulai -> menyerah
var STALL_TIMEOUT:Float = 4;       // detik: "playing" tapi waktu tidak maju
var END_STALL:Float = 1.0;         // detik: sama, tapi sudah dekat ujung
var END_TOLERANCE_MS:Float = 700;  // sisa durasi (ms) yang dianggap "di ujung"
var END_POS:Float = 0.99;          // cadangan kalau durasi tidak terbaca
var OVERTIME:Float = 6;            // detik: kelebihan durasi sebelum dipaksa sembunyi
var DEBUG_VIDEO:Bool = false;      // true = cetak status video tiap 2 detik

function isVideoPlaying(v:FlxVideoSprite):Bool {
    var p:Bool = false;
    try { p = v.bitmap.isPlaying; } catch (e:Dynamic) {}
    return p;
}

function getVideoPos(v:FlxVideoSprite):Float {
    var p:Float = -1;
    try { p = v.bitmap.position; } catch (e:Dynamic) {}
    return p;
}

// Int64 (ms) diubah lewat String supaya aman di hscript
function toFloat(x:Dynamic):Float {
    var f:Float = Std.parseFloat(Std.string(x));
    if (Math.isNaN(f)) return -1;
    return f;
}

function getTimeMs(v:FlxVideoSprite):Float {
    var t:Float = -1;
    try { t = toFloat(v.bitmap.time); } catch (e:Dynamic) {}
    return t;
}

function getLengthMs(v:FlxVideoSprite):Float {
    var l:Float = -1;
    try { l = toFloat(v.bitmap.length); } catch (e:Dynamic) {}
    return l;
}

function layoutVideo(v:FlxVideoSprite) {
    if (v == null || v.bitmap == null || v.bitmap.bitmapData == null) return;
    var bd = v.bitmap.bitmapData;
    var scale:Float = Math.min(FlxG.width / bd.width, FlxG.height / bd.height);
    v.setGraphicSize(Std.int(bd.width * scale), Std.int(bd.height * scale));
    v.updateHitbox();
    v.screenCenter();
}

// Hanya membuat sprite. Video TIDAK diputar di sini.
function makeVideo(vidName:String) {
    var v:FlxVideoSprite = new FlxVideoSprite(0, 0);
    v.antialiasing = true;
    v.cameras = [camVideo];
    v.scrollFactor.set(0, 0);
    v.visible = false;

    // Event datang dari thread video: cukup catat, ukuran diatur di update()
    v.bitmap.onFormatSetup.add(function():Void {
        pendingLayout.push(v);
    });

    add(v);
    vidList.set(vidName, v);
}

// Muat ulang dari awal setiap kali diputar, supaya waktu lama tidak terbawa
function startVideo(v:FlxVideoSprite, vidName:String):Bool {
    if (!v.load(Paths.video(vidName), [":input-repeat=0"])) {
        trace("[VideoSprite] gagal memuat video: " + vidName);
        return false;
    }
    v.play();
    return true;
}

function postCreate() {
    camVideo = new FlxCamera();
    camVideo.bgColor = 0;
    FlxG.cameras.insert(camVideo, FlxG.cameras.list.indexOf(camHUD), false);

    var events = PlayState.SONG.events;
    if (events == null) return;

    for (event in events) {
        if (event.name == "VideoSprite") {
            var vidName:String = event.params[0];
            if (vidName == null || vidList.exists(vidName)) continue;
            makeVideo(vidName);
        }
    }
}

// Bisa dipanggil dari thread video: JANGAN stop()/ubah sprite di sini
function onVideoEnd():Void {
    endedFlag = true;
}

function hideCurrentVideo(reason:String) {
    if (currentVid == null) return;
    trace("[VideoSprite] video disembunyikan: " + reason);

    var v:FlxVideoSprite = currentVid;
    currentVid = null;
    endedFlag = false;

    try { v.bitmap.onEndReached.remove(onVideoEnd); } catch (e:Dynamic) {}
    v.visible = false;
    try { v.stop(); } catch (e:Dynamic) {}
}

function onEvent(event) {
    if (event.event.name != "VideoSprite") return;

    var vidName:String = event.event.params[0];

    // sembunyikan video sebelumnya (kalau masih ada)
    hideCurrentVideo("diganti video baru");

    var v:FlxVideoSprite = vidList.get(vidName);
    if (v == null) return;

    // reset semua pemantau
    started = false;
    retried = false;
    endedFlag = false;
    loadTime = 0;
    playTime = 0;
    stallTime = 0;
    idleTime = 0;
    resumeTimer = 0;
    resumeTries = 0;
    lastTime = -1;
    dbgTimer = 0;

    currentName = vidName;
    currentVid = v;
    currentVid.visible = false; // baru ditampilkan setelah video jalan
    currentVid.bitmap.onEndReached.add(onVideoEnd);

    trace("[VideoSprite] memuat: " + vidName);
    if (!startVideo(currentVid, vidName)) hideCurrentVideo("gagal memuat");
}

function onGamePause() {
    if (currentVid != null) currentVid.pause();
}

function onGameResume() {
    if (currentVid != null) currentVid.resume();
}

function update(elapsed) {
    // Lag beberapa detik jangan dihitung sebagai video freeze
    if (elapsed > 0.1) elapsed = 0.1;

    // atur ukuran video yang baru siap (di thread utama)
    while (pendingLayout.length > 0) {
        layoutVideo(pendingLayout.pop());
    }

    if (currentVid == null) return;

    var playing:Bool = isVideoPlaying(currentVid);

    if (PlayState.instance.paused) {
        if (playing) currentVid.pause();
        return;
    }

    var pos:Float = getVideoPos(currentVid);
    var timeMs:Float = getTimeMs(currentVid);
    var lenMs:Float = getLengthMs(currentVid);

    if (DEBUG_VIDEO) {
        dbgTimer += elapsed;
        if (dbgTimer >= 2) {
            dbgTimer = 0;
            trace("[VideoSprite] dbg started=" + started + " playing=" + playing + " pos=" + pos + " time=" + timeMs + " len=" + lenMs);
        }
    }

    // ===== Tahap 1: menunggu video benar-benar mulai =====
    if (!started) {
        loadTime += elapsed;

        if (playing && (timeMs > 0 || pos > 0)) {
            started = true;
            endedFlag = false;
            lastTime = timeMs;
            layoutVideo(currentVid);
            currentVid.visible = true;
            trace("[VideoSprite] mulai: " + currentName);
        } else if (loadTime >= LOAD_TIMEOUT) {
            hideCurrentVideo("tidak pernah mulai");
        } else if (loadTime >= RETRY_TIMEOUT && !retried) {
            retried = true;
            endedFlag = false;
            trace("[VideoSprite] coba muat ulang: " + currentName);
            try { currentVid.stop(); } catch (e:Dynamic) {}
            if (!startVideo(currentVid, currentName)) hideCurrentVideo("gagal memuat ulang");
        } else if (!playing && timeMs > 0) {
            currentVid.resume(); // ter-pause sebelum sempat tampil
        }
        return;
    }

    // ===== Tahap 2: video sedang berjalan =====
    if (endedFlag) {
        hideCurrentVideo("selesai (onEndReached)");
        return;
    }

    var tsc:Float = (FlxG.timeScale > 0.01) ? FlxG.timeScale : 1;
    playTime += elapsed / tsc;

    // sisa durasi (ms); -1 kalau tidak terbaca
    var remaining:Float = (lenMs > 0 && timeMs >= 0) ? (lenMs - timeMs) : -1;
    var nearEnd:Bool = (timeMs > 0 && remaining >= 0 && remaining <= END_TOLERANCE_MS) || (pos >= END_POS);

    // Pengaman terakhir: sudah tampil jauh lebih lama dari durasinya
    if (lenMs > 0 && playTime > lenMs / 1000 + OVERTIME) {
        hideCurrentVideo("melewati durasi video (" + lenMs + " ms)");
        return;
    }

    if (!playing) {
        idleTime += elapsed;

        // berhenti di dekat ujung = sudah selesai
        if (nearEnd) {
            if (idleTime >= 0.3) hideCurrentVideo("selesai (berhenti di ujung video)");
            return;
        }

        // berhenti di tengah: coba lanjutkan tiap 0.5 detik, menyerah setelah 8 kali
        resumeTimer += elapsed;
        if (resumeTimer >= 0.5) {
            resumeTimer = 0;
            resumeTries++;
            if (resumeTries > 8) {
                hideCurrentVideo("tidak bisa dilanjutkan");
                return;
            }
            currentVid.resume();
        }
        return;
    }

    idleTime = 0;
    resumeTimer = 0;
    resumeTries = 0;

    // "playing" tapi waktu video tidak maju = freeze
    if (timeMs > 0 && timeMs == lastTime) {
        stallTime += elapsed;
        var limit:Float = nearEnd ? END_STALL : STALL_TIMEOUT;
        if (stallTime >= limit) {
            hideCurrentVideo("freeze di waktu " + timeMs + " ms");
        }
    } else {
        stallTime = 0;
        lastTime = timeMs;
    }
}

function onFocusLost() {
    if (!FlxG.autoPause || paused) return;
    if (currentVid != null) currentVid.pause();
}

function onFocus() {
    if (!FlxG.autoPause || paused) return;
    if (!PlayState.instance.paused && currentVid != null) {
        currentVid.resume();
    }
}

function destroy() {
    currentVid = null;
    for (v in vidList) {
        try { v.stop(); } catch (e:Dynamic) {}
        v.destroy();
    }
    vidList.clear();
}
