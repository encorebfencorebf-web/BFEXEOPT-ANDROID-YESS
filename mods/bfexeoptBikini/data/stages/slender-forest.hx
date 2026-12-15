// =====================================================================
// slender-forest.hx - Codename Engine 0.1.0 (VERSI RINGAN)
// =====================================================================
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;

// ===== SETTINGS =====
var hudTextSize:Int = 22;       // ukuran teks skor/misses/accuracy (dulu 120). Ubah sesuka hati
var hudTextSpacing:Float = 26;  // jarak antar baris teks
var hudTextX:Float = 20;
var hudTextY:Float = 20;

// Kalikan 2.5 kalau gambar polaroid / intro nanti diperkecil 40% oleh optimizer.
var ASSET_MUL:Float = 1;

// Layar hitam = (ukuran layar x angka ini). Stage ini zoom 0.45, jadi minimal ~2.5.
var BLACK_COVER_MUL:Float = 6;

// ===== STATE =====
var blackScreen:FlxSprite = null;

var scrollLayers:Array<Dynamic> = [];
var scrollSpeed:Float = -350;
var bounceAmt:Float = 20;
var bounceDone:Bool = false;
var bfBaseY:Float = 0;

var appOrder:Int = 1;

var polaroidScale:Float = 0.75;
var photoIndex:Int = 0;
var photoSpacing:Float = 800;
var photos:Array<Dynamic> = [];

// Gambar dimuat di awal lagu (saat layar masih hitam), bukan saat foto muncul.
// Memuat PNG + mengunggahnya ke GPU di tengah permainan menyebabkan frame drop dan kilatan putih.
var photoCount:Int = 11;   // jumlah gambar polaroid: polaroids/1 ... polaroids/11
var introCount:Int = 3;    // jumlah gambar intro: intro/foto1 ... intro/foto3
var preloaded:Array<Dynamic> = [];

var routeTextTargetY:Float = 0.9;
var routeTextAlignRight:Bool = false;

var latestPanel = null;
var latestText = null;

// ---------------------------------------------------------------------
// Muat gambar lebih awal
// ---------------------------------------------------------------------
function preloadImages() {
    // Sprite disimpan supaya gambarnya tetap ada di cache sampai lagu selesai.
    for (i in 1...(photoCount + 1)) {
        try {
            var spr = new FlxSprite();
            spr.loadGraphic(Paths.image("stages/slender-forest/polaroids/" + i));
            preloaded.push(spr);
        } catch (e:Dynamic) {
            trace("preload polaroid " + i + " gagal: " + e);
        }
    }
    for (i in 1...(introCount + 1)) {
        try {
            var spr = new FlxSprite();
            spr.loadGraphic(Paths.image("stages/slender-forest/intro/foto" + i));
            preloaded.push(spr);
        } catch (e:Dynamic) {
            trace("preload intro " + i + " gagal: " + e);
        }
    }
}

function destroy() {
    for (spr in preloaded)
        if (spr != null) spr.destroy();
    preloaded = [];
}

// ---------------------------------------------------------------------
// Layar hitam (10x10 lalu di-scale, hemat memori)
// ---------------------------------------------------------------------
function makeBlackScreen() {
    blackScreen = new FlxSprite(0, 0);
    blackScreen.makeGraphic(10, 10, FlxColor.BLACK);
    blackScreen.scrollFactor.set(0, 0);
    blackScreen.scale.set(FlxG.width * BLACK_COVER_MUL / 10, FlxG.height * BLACK_COVER_MUL / 10);
    blackScreen.screenCenter();
    blackScreen.cameras = [camGame];
    blackScreen.alpha = 1;
    blackScreen.moves = false; // tidak perlu hitung velocity
    add(blackScreen);

    try {
        if (black != null) black.visible = false;
    } catch (e:Dynamic) {}
}

// ---------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------
function stepHit(curStep:Int) {
    switch (curStep) {
        case 0:
            canPause = false;
        case 10:
            fade(0);
        case 360:
            tweenAlpha(blackScreen, 0, 1);
            camGame.scroll.set(1200, 500);
            FlxTween.tween(camGame.scroll, {y: 800}, 2, {ease: FlxEase.quartOut});
            canPause = true;
        case 384:
            if (FlxG.random.bool(5))
                routeText("The Slender Forest");
            else
                routeText("Lostlorn Forest");
        case 540:
            FlxTween.num(bounceAmt, 0, 1, {}, function(value:Float) {
                bounceAmt = value;
            });
            FlxTween.num(scrollSpeed, 0, 2, {}, function(value:Float) {
                scrollSpeed = value;
            });
            FlxTween.tween(boyfriend, {x: boyfriend.x + 50}, 2, {ease: FlxEase.quartInOut});
        case 564:
            centerStrum();
            tweenAlpha(blackScreen, 1, Conductor.crochet / 1000 * 2);
            if (comboGroup != null) {
                comboGroup.x = FlxG.width - 150;
                comboGroup.y = 80;
            }
    }
}

// ---------------------------------------------------------------------
// Akhir lagu (ABUELA.exe hanya jalan di Windows)
// ---------------------------------------------------------------------
function onSongEnd() {
    if (FlxG.onMobile) return;

    try {
        var exePath:String = "mods/bikini-horrors/songs/abuela/ABUELA.exe";
        if (sys.FileSystem.exists(exePath)) {
            var process = new sys.io.Process(exePath, []);
            process.close();
            FlxG.stage.window.minimized = true;
        }
    } catch (e:Dynamic) {
        trace("handleEnd gagal: " + e);
    }
}

// ---------------------------------------------------------------------
// Setup
// ---------------------------------------------------------------------
function postCreate() {
    PauseSubState.script = "data/states/AbuelaPause.hx";

    appOrder = 1;
    polaroidScale = 0.75 * ASSET_MUL;

    bfBaseY = boyfriend.y;

    healthBar.alpha = 0;
    healthBarBG.alpha = 0;
    iconP1.alpha = 0;
    iconP2.alpha = 0;

    camZooming = true;
    camGame.target = null;
    camGame.scroll.set(1200, 800);

    makeBlackScreen();

    // Teks HUD: format sekali saja, ukuran dikecilkan
    var hudTexts = [accuracyTxt, missesTxt, scoreTxt];
    for (i in 0...hudTexts.length) {
        var t = hudTexts[i];
        if (t == null) continue;
        t.setFormat(Paths.font("pokemon-b-w.otf"), hudTextSize, t.color, t.alignment);
        t.updateHitbox();
        t.x = hudTextX;
        t.y = hudTextY + hudTextSpacing * i;
    }

    // Layer scrolling
    scrollLayers = [
        {sprites: [grass1, grass2, grass3, grass4, grass5, grass6], width: 0, speedFactor: 1.5, offset: 0},
        {sprites: [treeFront1, treeFront2, treeFront3, treeFront4, treeFront5, treeFront6], width: 0, speedFactor: 0.75, offset: 0},
        {sprites: [treeMid1, treeMid2, treeMid3, treeMid4, treeMid5, treeMid6], width: 0, speedFactor: 0.5, offset: 0},
        {sprites: [treeBack1, treeBack2, treeBack3, treeBack4, treeBack5, treeBack6], width: 0, speedFactor: 0.25, offset: 0},
    ];

    for (layer in scrollLayers) {
        var cleaned:Array<Dynamic> = [];
        for (spr in layer.sprites)
            if (spr != null) cleaned.push(spr);
        layer.sprites = cleaned;

        if (cleaned.length == 0) continue;

        for (spr in cleaned) {
            spr.y -= (spr.scale.y - 1) * spr.frameHeight / 2;
            spr.updateHitbox();
            spr.moves = false; // digerakkan manual, bukan lewat velocity
        }

        layer.width = cleaned[0].width;

        if (layer.width == 0 && cleaned[0].graphic != null)
            layer.width = cleaned[0].graphic.width * cleaned[0].scale.x;

        var startX = layer.offset;
        for (i in 0...cleaned.length)
            cleaned[i].x = startX + (layer.width * i);
    }

    preloadImages();
}

// ---------------------------------------------------------------------
// Update
// ---------------------------------------------------------------------
function update(elapsed:Float) {
    health = 2;

    // Posisi teks HUD dijaga (engine bisa mengubahnya)
    accuracyTxt.x = hudTextX;
    accuracyTxt.y = hudTextY;
    missesTxt.x = hudTextX;
    missesTxt.y = hudTextY + hudTextSpacing;
    scoreTxt.x = hudTextX;
    scoreTxt.y = hudTextY + hudTextSpacing * 2;

    // Scroll: berhenti total saat scrollSpeed 0
    if (scrollSpeed != 0) {
        for (li in 0...scrollLayers.length) {
            var layer = scrollLayers[li];
            var sprites = layer.sprites;
            var n = sprites.length;
            if (n == 0) continue;

            var w = layer.width;
            var total = w * n;
            var dx = scrollSpeed * layer.speedFactor * elapsed;
            var offset = layer.offset;
            var leftB = offset - w;
            var rightB = FlxG.width + offset;

            for (i in 0...n) {
                var spr = sprites[i];
                spr.x += dx;

                if (dx < 0) {
                    if (spr.x <= leftB) spr.x += total;
                } else if (spr.x >= rightB) {
                    spr.x -= total;
                }
            }
        }
    }

    // Bounce: berhenti setelah bounceAmt habis
    if (bounceAmt > 0.01) {
        var beatLength:Float = Conductor.crochet * 3;
        var beatProgress:Float = (Conductor.songPosition % beatLength) / beatLength;
        boyfriend.y = bfBaseY - Math.abs(Math.sin(beatProgress * Math.PI)) * bounceAmt;
    } else if (!bounceDone) {
        boyfriend.y = bfBaseY;
        bounceDone = true;
    }
}

function centerStrum() {
    for (i in 0...4) {
        var strum = playerStrums.members[i];
        if (strum == null) continue;

        FlxTween.tween(strum, {
            x: strum.x - (FlxG.width / 4)
        }, Conductor.crochet / 1000 * 2, {
            ease: FlxEase.quadInOut
        });
    }
}

function onCountdown(event) {
    event.cancel();
}

// ---------------------------------------------------------------------
// Polaroid
// ---------------------------------------------------------------------
function makePhoto(string:String) {
    var photo = new FlxSprite();
    photo.loadGraphic(Paths.image("stages/slender-forest/polaroids/" + string));

    photo.scale.set(polaroidScale, polaroidScale);
    photo.updateHitbox();
    photo.moves = false;

    photo.angle = FlxG.random.float(-20, 20);

    var centerX:Float = camGame.scroll.x + FlxG.width / 2;
    var centerY:Float = camGame.scroll.y + FlxG.height / 2;

    if (camHUD.downscroll)
        centerY -= 50;
    else
        centerY += 50;

    var positionIndex:Int = photoIndex % 3;
    if (appOrder == -1)
        positionIndex = 2 - positionIndex;

    photoIndex++;

    var targetPhotoX:Float = centerX + (positionIndex - 1) * photoSpacing;
    var targetPhotoY:Float = centerY;

    var h:Float = Math.sqrt(Math.pow(FlxG.width / 2, 2) + Math.pow(FlxG.height / 2, 2)) * 1.5;
    var angle:Float = FlxG.random.float(0, Math.PI * 2);
    var radius:Float = h + Math.sqrt(Math.pow(photo.width / 2, 2) + Math.pow(photo.height / 2, 2));

    photo.x = centerX + Math.cos(angle) * radius - photo.width / 2;
    photo.y = centerY + Math.sin(angle) * radius - photo.height / 2;

    add(photo);
    photos.push({sprite: photo});

    FlxTween.tween(photo, {
        x: targetPhotoX - photo.width / 2,
        y: targetPhotoY - photo.height / 2 + FlxG.random.float(-20, 20),
        angle: FlxG.random.float(-10, 10)
    }, 1, {ease: FlxEase.quartOut});
}

// Hapus polaroid tertua
function photoWipe() {
    if (photos.length == 0) return;

    var spr = photos.shift().sprite;

    tweenAlpha(spr, 0, 0.25);
    new FlxTimer().start(0.3, function(t:FlxTimer) {
        remove(spr, true);
        spr.destroy();
    });
}

function invertOrder() {
    appOrder = -appOrder;
}

// ---------------------------------------------------------------------
// Teks nama rute
// ---------------------------------------------------------------------
function routeText(text:String) {
    var charSize:Int = 40;
    var charSpacing:Float = 1;
    var duration:Float = 1;
    var stagger:Float = 0.1;
    var margin:Float = 40;
    var fontPath:String = Paths.font("pokemon-b-w.otf");

    var centerY:Float = FlxG.height * routeTextTargetY;

    // Satu FlxText dipakai ulang untuk mengukur
    var measure = new FlxText(0, 0, 0, "A", charSize);
    measure.setFormat(fontPath, charSize, FlxColor.WHITE, "left");
    measure.updateHitbox();
    var textHeight:Float = measure.height + 12;

    var totalWidth:Float = 0;
    var widths:Array<Float> = [];

    for (i in 0...text.length) {
        measure.text = text.charAt(i);
        measure.updateHitbox();
        widths.push(measure.width);
        totalWidth += measure.width + charSpacing;
    }
    measure.destroy();

    if (text.length > 0)
        totalWidth -= charSpacing;

    // Strip latar (10x10 di-scale)
    var bar = new FlxSprite(0, centerY - textHeight / 2);
    bar.makeGraphic(10, 10, FlxColor.fromRGB(10, 10, 10));
    bar.scale.set(FlxG.width / 10, textHeight / 10);
    bar.updateHitbox();
    bar.x = 0;
    bar.y = centerY - textHeight / 2;
    bar.cameras = [camHUD];
    bar.scrollFactor.set(0, 0);
    bar.alpha = 0;
    add(bar);

    tweenAlpha(bar, 0.75, 0.15);

    var currentX:Float = routeTextAlignRight ? FlxG.width - totalWidth - margin : margin;

    var letters:Array<Dynamic> = [];

    for (i in 0...text.length) {
        var letter = new FlxText(currentX, centerY, 0, text.charAt(i), charSize);
        letter.setFormat(fontPath, charSize, FlxColor.WHITE, "left");
        letter.updateHitbox();

        letter.y = centerY - letter.height / 2;
        letter.cameras = [camHUD];
        letter.scrollFactor.set(0, 0);

        var targetLetterX:Float = currentX;

        letter.x = FlxG.width + 50;
        letter.alpha = 0;

        add(letter);
        letters.push(letter);

        FlxTween.tween(letter, {x: targetLetterX}, duration, {
            ease: FlxEase.quartOut,
            startDelay: i * stagger
        });
        tweenAlpha(letter, 1, duration);

        currentX += widths[i] + charSpacing;
    }

    // Satu timer saja untuk fade + hapus
    new FlxTimer().start(4, function(timer:FlxTimer) {
        tweenAlpha(bar, 0, 0.5);
        for (letter in letters)
            tweenAlpha(letter, 0, 0.5);

        new FlxTimer().start(0.6, function(t2:FlxTimer) {
            remove(bar, true);
            bar.destroy();
            for (letter in letters) {
                remove(letter, true);
                letter.destroy();
            }
        });
    });
}

// ---------------------------------------------------------------------
// Panel intro
// ---------------------------------------------------------------------
function showIntroPanel(rawId:Dynamic) {
    var id:Int = Std.parseInt(Std.string(rawId));
    if (id == null) id = 1;

    var panel = new FlxSprite();
    panel.loadGraphic(Paths.image("stages/slender-forest/intro/foto" + id));

    var panelScale:Float = 0.5 * ASSET_MUL;
    panel.scale.set(panelScale, panelScale);
    panel.updateHitbox();
    panel.moves = false;

    panel.alpha = 0;
    panel.camera = camHUD;
    add(panel);

    panel.screenCenter();
    panel.y -= 20;

    tweenAlpha(panel, 1, 0.5);
    latestPanel = panel;

    var targetMessage:String = "DEFAULT";

    switch (id) {
        case 1:
            targetMessage = "Ughh, another assignment.";
        case 2:
            targetMessage = "Guess I'll walk the beasts while at it...";
        case 3:
            targetMessage = "Cool forest :D";
    }

    var text:FlxText = new FlxText(0, 0, 0, targetMessage);
    text.setFormat(Paths.font("pokemon-b-w.otf"), 30, FlxColor.WHITE, "center");
    text.updateHitbox();
    text.alpha = 0;
    text.camera = camHUD;
    add(text);

    text.screenCenter();
    text.y = panel.y + panel.height + text.height;

    tweenAlpha(text, 1, 0.5);
    latestText = text;
}

function hideIntroPanel(rawId:Dynamic) {
    var txt = latestText;
    var pnl = latestPanel;

    tweenAlpha(txt, 0, 0.5);
    tweenAlpha(pnl, 0, 0.5);

    new FlxTimer().start(0.6, function(t:FlxTimer) {
        if (txt != null) {
            remove(txt, true);
            txt.destroy();
        }
        if (pnl != null) {
            remove(pnl, true);
            pnl.destroy();
        }
    });

    latestText = null;
    latestPanel = null;
}

// ---------------------------------------------------------------------
// Fade HUD
// ---------------------------------------------------------------------
function fade(rawVal:Dynamic) {
    var val:Float = Std.parseFloat(Std.string(rawVal));
    if (Math.isNaN(val)) val = 1;

    tweenAlpha(scoreTxt, val, 1);
    tweenAlpha(missesTxt, val, 1);
    tweenAlpha(accuracyTxt, val, 1);

    for (strum in playerStrums.members)
        tweenAlpha(strum, val, 1);
}

// Tween alpha lewat FlxTween.num (FlxTween.tween(obj, {alpha}) crash di 0.1.0
// kalau objeknya tidak punya properti alpha yang bisa dibaca reflection).
function tweenAlpha(obj:Dynamic, val:Float, time:Float) {
    if (obj == null) return;

    var start:Float = 1;
    try {
        start = obj.alpha;
    } catch (e:Dynamic) {
        return;
    }

    FlxTween.num(start, val, time, {}, function(v:Float) {
        obj.alpha = v;
    });
}
