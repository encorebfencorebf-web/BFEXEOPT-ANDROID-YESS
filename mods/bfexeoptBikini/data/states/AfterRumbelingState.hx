import funkin.backend.week.Week;
import flixel.util.FlxColor;
import hxvlc.flixel.FlxVideoSprite;
import flixel.util.FlxTimer;

var videoTimer:FlxTimer;
var randomVideos:Array<String> = [
    "joder/A",
    "joder/D",
    "joder/I",
    "joder/O",
    "joder/S"
];

var vid:FlxVideoSprite;

var bgSprite:FlxSprite;
var godhand:FlxSprite;
var daimago:FlxSprite;
var pacma:FlxSprite;
var nombres:FlxSprite;
var left:FunkinSprite;
var right:FunkinSprite;

var curSelected:Int = 0;
var coversArray:Array<FlxSprite> = [];
var coverSpacing:Float = 280;
var baseScale:Float = 0.9;
var selectedScale:Float = 0.95;

var blackOverlay:FlxSprite;

var randomVideosEnabled:Bool = true;
var selectedDirection:Int = 0;
var freezeControls:Bool = false;

function create() {
    bgSprite = new FlxSprite(-280, -150).loadGraphic(Paths.image('states/rumbeling/suelo'));
    bgSprite.scale.set(0.7, 0.7);
    bgSprite.updateHitbox();
    bgSprite.active = false;
    add(bgSprite);

    godhand = new FlxSprite(290, 50);
    godhand.frames = Paths.getSparrowAtlas('states/rumbeling/godhand');
    godhand.animation.addByPrefix('idle', 'idle', 24, true);
    godhand.scale.set(0.7, 0.7);
    godhand.updateHitbox();
    godhand.animation.play('idle');
    add(godhand);

    daimago = new FlxSprite(-150, 140);
    daimago.frames = Paths.getSparrowAtlas('states/rumbeling/daimago_final');
    daimago.animation.addByPrefix('idle', 'daimago_idle', 24, true);
    daimago.animation.addByPrefix('ready', 'daimago_ready', 24, true);
    daimago.scale.set(0.7, 0.7);
    daimago.updateHitbox();
    daimago.alpha = 0.5;
    daimago.animation.play('idle');
    add(daimago);

    pacma = new FlxSprite(600, 20);
    pacma.frames = Paths.getSparrowAtlas('states/rumbeling/pacma_final');
    pacma.animation.addByPrefix('idle', 'pacma_idle', 24, true);
    pacma.animation.addByPrefix('ready', 'pacma_ready', 24, true);
    pacma.scale.set(0.7, 0.7);
    pacma.updateHitbox();
    pacma.alpha = 0.5;
    pacma.animation.play('idle');
    add(pacma);

    nombres = new FlxSprite(-80, 380).loadGraphic(Paths.image('states/rumbeling/nombres'));
    nombres.scale.set(0.62, 0.62);
    nombres.updateHitbox();
    nombres.active = false;
    add(nombres);

    // FunkinSprite dengan Paths.image sudah memuat atlas-nya,
    // jadi baris "left.frames = ..." yang memuat ulang dihapus
    left = new FunkinSprite(520, 600, Paths.image("states/rumbeling/leftArrow"));
    left.addAnim('idle', 'leftIdle', 24, true);
    left.addAnim('leftConfirm', 'leftConfirm', 24, false);
    left.scale.set(0.7, 0.7);
    left.addOffset("leftConfirm", 10, 10);
    left.updateHitbox();
    left.playAnim('idle');
    add(left);

    right = new FunkinSprite(660, 600, Paths.image("states/rumbeling/rightArrow"));
    right.addAnim('idle', 'rightIdle', 24, true);
    right.addAnim('rightConfirm', 'rightConfirm', 24, false);
    right.scale.set(0.7, 0.7);
    right.addOffset("rightConfirm", 10, 10);
    right.updateHitbox();
    right.playAnim('idle');
    add(right);

    if (FlxG.sound.music == null || FlxG.sound.music.assetPath != Paths.music('party_hard')) {
        FlxG.sound.playMusic(Paths.music('party_hard'), 1.0, true);
    }

    changeSelection(0, false);

    // RINGAN: 1x1 pixel diperbesar (dulu bitmap 1280x720)
    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
    blackOverlay.scale.set(FlxG.width, FlxG.height);
    blackOverlay.updateHitbox();
    blackOverlay.color = FlxColor.BLACK;
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.active = false;
    add(blackOverlay);

    // PENTING: fade hitam sekarang dibuat SEKALI di sini.
    // Dulu timer + tween ini dibuat di update() SETIAP FRAME
    // (60 timer baru per detik) = penyebab utama lag & boros memori.
    new FlxTimer().start(1, function(timer:FlxTimer) {
        FlxTween.tween(blackOverlay, {alpha: 0}, 5, {
            onComplete: function(twn:FlxTween) {
                remove(blackOverlay);
                blackOverlay.destroy();
                blackOverlay = null;
            }
        });
    });

    startRandomVideoLoop();
}

// ---------- TOMBOL MOBILE ----------
function postCreate() {
    addDPad("LEFT_RIGHT");
    addButton("A");        // A = konfirmasi
    addDPadCamera();
    addButtonCamera();
}

function startRandomVideoLoop()
{
    if (!randomVideosEnabled) return;

    if (videoTimer != null) videoTimer.cancel();

    videoTimer = new FlxTimer().start(20, function(tmr:FlxTimer) {
        playRandomVideo();
    });
}

function playRandomVideo()
{
    if (!randomVideosEnabled) return;
    startRandomLoopVideo(randomVideos[FlxG.random.int(0, randomVideos.length - 1)]);
}

function hapusVideo()
{
    if (vid != null) {
        vid.stop();
        remove(vid);
        vid.destroy();
        vid = null;
    }
}

function startRandomLoopVideo(name:String)
{
    hapusVideo(); // jangan sampai ada 2 video sekaligus

    vid = new FlxVideoSprite();
    vid.antialiasing = false;
    add(vid);

    vid.bitmap.onFormatSetup.add(function() {
        vid.setGraphicSize(FlxG.width, FlxG.height);
        vid.updateHitbox();
        vid.screenCenter();
    });

    if (vid.load(Paths.video(name, "mp4"))) {
        vid.bitmap.onEndReached.add(function() {
            hapusVideo();
            startRandomVideoLoop();
        });
        vid.play();
    } else {
        hapusVideo();
        startRandomVideoLoop();
    }
}

function stopRandomVideoLoop()
{
    randomVideosEnabled = false;

    if (videoTimer != null) {
        videoTimer.cancel();
        videoTimer = null;
    }

    hapusVideo();
}

function update(elapsed:Float) {
    if (freezeControls) return;

    // controls.* supaya tombol di layar ikut terbaca (FlxG.keys hanya keyboard)
    if (controls.LEFT_P) {
        left.playAnim('leftConfirm');
        right.playAnim('idle');
        daimago.animation.play('ready');
        pacma.animation.play('idle');
        selectedDirection = -1;
    }

    if (controls.RIGHT_P) {
        right.playAnim('rightConfirm');
        left.playAnim('idle');
        daimago.animation.play('idle');
        pacma.animation.play('ready');
        selectedDirection = 1;
    }

    // Hanya bisa konfirmasi kalau sudah memilih kiri/kanan
    // (dulu Enter tanpa pilihan membuat layar kosong & macet)
    if (controls.ACCEPT && selectedDirection != 0)
    {
        stopRandomVideoLoop();

        startVideo(selectedDirection == -1 ? "rumbeling/daimago_culo" : "rumbeling/pacma_culo");

        // Hapus dan lepas dari memori, bukan cuma disembunyikan
        for (s in [right, left, daimago, pacma, godhand, bgSprite, nombres]) {
            remove(s);
            s.destroy();
        }
    }
}

function changeSelection(change:Int = 0, playSound:Bool = true) {
    if (coversArray.length == 0) return;
    curSelected += change;
    if (curSelected < 0) curSelected = coversArray.length - 1;
    if (curSelected >= coversArray.length) curSelected = 0;
}

function selectVersion(index:Int) {
    if (index == 1 && !isV2Unlocked) return;

    publicArray[0] = index;
    FlxG.switchState(new ModState("VersionHandler"));
}

function startVideo(name:String) {
    freezeControls = true;
    if (FlxG.sound.music != null) FlxG.sound.music.stop();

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

function onFinish() {
    hapusVideo();
    FlxG.switchState(new ModState("VersionHandler"));
}
