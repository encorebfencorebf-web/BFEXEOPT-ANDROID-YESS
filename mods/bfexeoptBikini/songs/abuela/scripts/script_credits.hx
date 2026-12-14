// =====================================================================
// Credits (tcards) - tanpa shader, untuk Codename Engine 0.1.0
// Perubahan dari versi lama:
//  - shader waterDistortion dan NebulaGreenscreen dihapus
//  - video transisi bubbleTrans dihapus (video itu memakai green screen + shader),
//    diganti fade hitam biasa; suara 'bubbles' tetap diputar
//  - variabel `fade` diganti nama jadi `creditFade` supaya tidak bentrok dengan
//    fungsi fade() di script lagu (dipakai oleh event chart "HScript Call")
//  - pengecekan null untuk FlxG.save.data.loadedTcards
//  - tombol layar (kotak + huruf) untuk skip credits di HP
// =====================================================================
import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.util.FlxAxes;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

// ===== TOMBOL LAYAR (kotak + huruf, kanan bawah) =====
var btnLabel:String = "SKIP";   // huruf di dalam kotak (ganti ke "A" kalau mau)
var btnFontSize:Int = 30;
var btnSize:Float = 100;         // ukuran kotak
var btnMarginX:Float = 30;       // jarak dari tepi kanan layar
var btnMarginY:Float = 30;       // jarak dari tepi bawah layar
var btnExtra:Float = 20;         // area sentuh tambahan di sekeliling kotak (makin besar makin mudah)
var btn:FlxSprite;
var btnText:FlxText;
var btnHeld:Bool = false;
var btnPrev:Bool = false;

// dibuat di creditCam supaya tampil di atas layar credits
function btnBuild() {
    var bx:Float = FlxG.width - btnSize - btnMarginX;
    var by:Float = FlxG.height - btnSize - btnMarginY;

    btn = new FlxSprite(bx, by);
    btn.makeGraphic(Std.int(btnSize), Std.int(btnSize), 0x66FFFFFF);
    btn.scrollFactor.set(0, 0);
    btn.cameras = [creditCam];
    add(btn);

    btnText = new FlxText(bx, by, btnSize, btnLabel, btnFontSize);
    btnText.setFormat(null, btnFontSize, 0xFFFFFFFF, "center");
    btnText.y = by + (btnSize - btnText.height) / 2;
    btnText.scrollFactor.set(0, 0);
    btnText.cameras = [creditCam];
    add(btnText);
}

// true kalau ada jari/mouse yang sedang menyentuh tombol
function btnTouching():Bool {
    if (btn == null || creditCam == null) return false;

    var pts = [];
    for (t in FlxG.touches.list)
        if (t.pressed) pts.push(t.getScreenPosition(creditCam));
    if (FlxG.mouse.pressed) pts.push(FlxG.mouse.getScreenPosition(creditCam));

    var hit:Bool = false;
    for (p in pts) {
        if (p.x >= btn.x - btnExtra && p.x <= btn.x + btn.width + btnExtra
            && p.y >= btn.y - btnExtra && p.y <= btn.y + btn.height + btnExtra)
            hit = true;
        p.put();
    }
    return hit;
}


var cleanupCover:FlxSprite;

var musicTitle:FlxText;
var musicNames:FlxText;
var artTitle:FlxText;
var artNames:FlxText;
var codeTitle:FlxText;
var codeNames:FlxText;
var chartTitle:FlxText;
var chartNames:FlxText;
var photographerTitle:FlxText;
var photographerNames:FlxText;

var sections:Array<Dynamic> = [];

var bgSprite:FlxSprite;
var guater:FlxSprite;
var portrait:FlxSprite;
var creditFade:FlxSprite;

var creditCam:FlxCamera = null;

var creditsStarted:Bool = false;
var creditsEnded:Bool = false;
var ending:Bool = false;

function create() {
    var songName:String = PlayState.SONG.meta.name.toLowerCase();

    var data:Dynamic = null;
    try {
        if (FlxG.save.data.loadedTcards != null)
            data = FlxG.save.data.loadedTcards.get(songName);
    } catch (e:Dynamic) {
        trace("loadedTcards gagal dibaca: " + e);
    }

    creditCam = new FlxCamera();
    creditCam.bgColor = FlxColor.TRANSPARENT;
    FlxG.cameras.add(creditCam, false);

    bgSprite = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/bg'));
    bgSprite.updateHitbox();
    bgSprite.screenCenter();
    addCreditSprite(bgSprite);

    guater = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/guater'));
    guater.scale.set(0.7, 0.7);
    guater.alpha = 0.3;
    guater.updateHitbox();
    guater.screenCenter();
    addCreditSprite(guater);

    function createSection(label:String, field:Array<String>) {
        var namesStr:String = (field != null && field.length > 0) ? field.join("\n") : "";

        var t = new FlxText(0, 0, 0, label);
        t.setFormat(Paths.font("KrabbyPatty.otf"), 45, 0x4646fa, "center");
        t.updateHitbox();

        var n = new FlxText(0, 0, 0, namesStr);
        n.setFormat(Paths.font("KrabbyPatty.otf"), 80, 0x4646fa, "center");
        n.updateHitbox();

        var gap:Float = 20;
        var totalHeight:Float = t.height + gap + n.height;
        var initY:Float = (FlxG.height / 2) - (totalHeight / 2);

        t.y = initY;
        n.y = t.y + t.height + gap;

        t.screenCenter(FlxAxes.X);
        t.x -= 50;
        n.x = t.x + (t.width / 2) - (n.width / 2) + 35;

        t.angle = -10;
        n.angle = -10;
        t.alpha = 0;
        n.alpha = 0;

        addCreditSprite(t);
        addCreditSprite(n);

        return {title: t, names: n};
    }

    var musicData = createSection("MUSIC", data != null ? data.musicians : null);
    musicTitle = musicData.title;
    musicNames = musicData.names;

    var artData = createSection("ART", data != null ? data.artists : null);
    artTitle = artData.title;
    artNames = artData.names;

    var codeData = createSection("CODING", data != null ? data.coders : null);
    codeTitle = codeData.title;
    codeNames = codeData.names;

    var chartData = createSection("CHART", data != null ? data.charters : null);
    chartTitle = chartData.title;
    chartNames = chartData.names;

    var photographerData = createSection("PHOTOGRAPHER", ["Nefe_l3"]);
    photographerTitle = photographerData.title;
    photographerNames = photographerData.names;

    sections = [
        {title: musicTitle, names: musicNames},
        {title: artTitle, names: artNames},
        {title: codeTitle, names: codeNames},
        {title: chartTitle, names: chartNames},
        {title: photographerTitle, names: photographerNames}
    ];

    portrait = new FlxSprite(0, 0).loadGraphic(Paths.image('tcards/' + songName));
    portrait.screenCenter();
    addCreditSprite(portrait);

    creditFade = new FlxSprite(0, 0).makeGraphic(1, 1, FlxColor.BLACK); creditFade.scale.set(FlxG.width, FlxG.height); creditFade.updateHitbox();
    addCreditSprite(creditFade);

    cleanupCover = new FlxSprite(0, 0).makeGraphic(1, 1, FlxColor.BLACK); cleanupCover.scale.set(FlxG.width, FlxG.height); cleanupCover.updateHitbox();
    cleanupCover.alpha = 0;
    cleanupCover.cameras = [creditCam];
    add(cleanupCover);

    // tombol layar dibuat paling akhir supaya berada di atas credits
    // (fade penutup tetap menutupinya karena cleanupCover dipindah ke atas di endCredits)
    btnBuild();
}

function onSongStart() {
    if (creditsStarted || creditsEnded || ending) return;

    creditsStarted = true;
    startCredits();
}

// Urutan sama seperti versi lama, hanya tidak bersarang dalam
function startCredits() {
    if (creditsEnded || ending) return;

    FlxTween.tween(creditFade, {alpha: 0}, 0.6, {
        onComplete: function(_) {
            if (creditsEnded || ending) return;

            FlxTween.tween(creditFade, {alpha: 1}, 0.5, {
                startDelay: 1.5,
                onComplete: function(_) {
                    if (creditsEnded || ending) return;

                    portrait.alpha = 0;
                    musicTitle.alpha = 1;
                    musicNames.alpha = 1;

                    FlxTween.tween(creditFade, {alpha: 0}, 0.4, {
                        onComplete: function(_) {
                            runSection(1);
                        }
                    });
                }
            });
        }
    });
}

// Sembunyikan section sebelumnya, tampilkan section ke-i
function runSection(i:Int) {
    if (creditsEnded || ending) return;

    var prev = sections[i - 1];
    var cur = sections[i];

    FlxTween.tween(prev.title, {alpha: 0}, 0.4, {startDelay: 1.8});
    FlxTween.tween(prev.names, {alpha: 0}, 0.4, {startDelay: 1.8});

    FlxTween.tween(cur.title, {alpha: 1}, 0.4, {startDelay: 2.2});
    FlxTween.tween(cur.names, {alpha: 1}, 0.4, {
        startDelay: 2.2,
        onComplete: function(_) {
            if (creditsEnded || ending) return;

            if (i + 1 < sections.length)
                runSection(i + 1);
            else
                finishCredits();
        }
    });
}

// Penutup: suara bubbles + fade hitam (pengganti video bubbleTrans)
function finishCredits() {
    if (creditsEnded || ending) return;

    FlxG.sound.play(Paths.sound('bubbles'), 2);

    FlxTween.tween(creditFade, {alpha: 1}, 0.6, {
        startDelay: 1.5,
        onComplete: function(_) {
            if (creditsEnded || ending) return;

            new FlxTimer().start(1.0, function(tmr:FlxTimer) {
                if (!creditsEnded && !ending) endCredits();
            });
        }
    });
}

function addCreditSprite(spr:FlxSprite) {
    spr.cameras = [creditCam];
    add(spr);
}

function getCreditSprites():Array<FlxSprite> {
    return [
        bgSprite, guater, portrait, creditFade,
        musicTitle, musicNames,
        artTitle, artNames,
        codeTitle, codeNames,
        chartTitle, chartNames,
        photographerTitle, photographerNames
    ];
}

function onSubstateOpen(event) {}

function onSubstateClose(event) {
    if (creditsEnded || creditCam == null) return;

    if (!FlxG.cameras.list.contains(creditCam)) {
        FlxG.cameras.add(creditCam, false);
    }

    for (spr in getCreditSprites()) {
        if (spr != null) spr.cameras = [creditCam];
    }

    if (btn != null) btn.cameras = [creditCam];
    if (btnText != null) btnText.cameras = [creditCam];
}

function update(elapsed:Float) {
    // status tombol layar
    if (btn == null && !creditsEnded && creditCam != null) btnBuild(); // cadangan kalau create berhenti sebelum tombol dibuat
    var pressed:Bool = FlxG.keys.justPressed.ENTER;
    if (btn != null && !creditsEnded) {
        btnPrev = btnHeld;
        btnHeld = btnTouching();
        btn.alpha = btnHeld ? 1 : 0.55;
        btnText.alpha = btnHeld ? 1 : 0.8;
        if (btnHeld && !btnPrev) pressed = true;
    }

    if (!creditsEnded && pressed) {
        ending = true;

// [OPT-CEK] berat di update: pindahkan ke luar / cache
        for (spr in getCreditSprites()) {
            if (spr != null) FlxTween.cancelTweensOf(spr);
        }

        cleanupCredits();

        jumpToStep(140);
    }
}

function endCredits() {
    if (creditsEnded || ending) return;

    ending = true;

    for (spr in getCreditSprites()) {
        if (spr != null) FlxTween.cancelTweensOf(spr);
    }

    if (cleanupCover != null) {
        remove(cleanupCover);
        cleanupCover.alpha = 0;
        cleanupCover.cameras = [creditCam];
        add(cleanupCover);

        FlxTween.tween(cleanupCover, {alpha: 1}, 0.15, {
            onComplete: function(_) {
                cleanupCredits();
            }
        });
    } else {
        cleanupCredits();
    }
}

function cleanupCredits() {
    if (creditsEnded) return;

    creditsEnded = true;

    for (spr in getCreditSprites()) {
        if (spr != null) {
            remove(spr);
            spr.destroy();
        }
    }

    // tombol skip tidak diperlukan lagi setelah credits selesai
    if (btn != null) {
        remove(btn);
        btn.destroy();
        btn = null;
    }
    if (btnText != null) {
        remove(btnText);
        btnText.destroy();
        btnText = null;
    }

    if (creditCam != null && FlxG.cameras.list.contains(creditCam)) {
        FlxG.cameras.remove(creditCam, true);
    }

    creditCam = null;

    if (cleanupCover != null) {
        remove(cleanupCover);
        cleanupCover.destroy();
        cleanupCover = null;
    }
}

function destroy() {
    if (!creditsEnded) cleanupCredits();
    // [OPT] pembersihan otomatis
    if (bgSprite != null) bgSprite.destroy();
    if (creditFade != null) creditFade.destroy();
    if (guater != null) guater.destroy();
    if (portrait != null) portrait.destroy();
}

function jumpToStep(step:Int) {
    var newTime:Float = getStepTime(step);

    // Seek the instrumental.
    if (FlxG.sound.music != null)
        FlxG.sound.music.time = newTime;

    // Seek vocals.
    for (strumLine in PlayState.instance.strumLines.members) {
        if (strumLine.vocals != null)
            strumLine.vocals.time = newTime;
    }

    // Update timing.
    Conductor.songPosition = newTime;

    // Regenerate receptors without deleting events.
    for (strumLine in PlayState.instance.strumLines.members) {
        strumLine.generate(strumLine.data, newTime);
    }
}

function getStepTime(step:Int):Float {
    return step * Conductor.stepCrochet;
}
