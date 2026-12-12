import hxvlc.flixel.FlxVideoSprite;
import funkin.game.PlayState;

var vid:FlxVideoSprite;
var isCustom:Bool = false;
var exiting:Bool = false;
var cam;

// Fortnite stuff
var jumpBg:FlxSprite;
var jumpSprite:FunkinSprite;
var jumpVoiceSound:FlxSound;
var isJumpscareActive:Bool = false;

function create(event) {
    var meta = PlayState.SONG.meta;

    if (meta != null && meta.customGameOver != null) {
        isCustom = true;
        event.cancel();

        if (meta.customGameOver == "fortnite")
            triggerFortnite();
        else
            startVideo(meta.customGameOver);

        addGameOverButtons();
    }
}

// ---------- TOMBOL MOBILE ----------
// Hanya muncul di game over custom. Game over biasa tetap pakai bawaan engine.
function addGameOverButtons() {
    addButton("A_B");   // A = ulangi lagu, B = keluar ke menu
    addButtonCamera();
}

function triggerFortnite() {
    if (isJumpscareActive) return;
    isJumpscareActive = true;

    cam = FlxG.cameras.list[FlxG.cameras.list.length - 1];

    // RINGAN: 1x1 pixel diperbesar selebar layar (dulu bitmap seukuran layar)
    jumpBg = new FlxSprite();
    jumpBg.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
    jumpBg.scale.set(FlxG.width, FlxG.height);
    jumpBg.updateHitbox();
    jumpBg.color = FlxColor.BLACK;
    jumpBg.scrollFactor.set(0, 0);
    jumpBg.active = false;
    jumpBg.cameras = [cam];
    add(jumpBg);

    jumpSprite = new FunkinSprite();
    jumpSprite.frames = Paths.getSparrowAtlas('fortnite/jumpscare');
    jumpSprite.animation.addByPrefix('jump', 'jumpscare', 24, false);
    jumpSprite.screenCenter();
    jumpSprite.scrollFactor.set(0, 0);
    jumpSprite.cameras = [cam];
    add(jumpSprite);

    jumpSprite.animation.play('jump', true);
    FlxG.sound.play(Paths.sound('fortnite/jumpscare'));

    jumpSprite.animation.finishCallback = function(name:String) {
        if (name == 'jump') {
            // Sprite jumpscare tidak terlihat lagi -> lepas dari memori
            remove(jumpSprite);
            jumpSprite.destroy();
            jumpSprite = null;
            playJumpscareVoiceline();
        }
    };
}

function playJumpscareVoiceline() {
    if (exiting) return;

    jumpVoiceSound = FlxG.sound.play(Paths.sound('fortnite/v_' + FlxG.random.int(1, 3)));

    if (jumpVoiceSound != null)
        jumpVoiceSound.onComplete = retrySong;
    else
        retrySong();
}

function startVideo(name:String) {
    cam = FlxG.cameras.list[FlxG.cameras.list.length - 1];
    vid = new FlxVideoSprite();
    vid.antialiasing = false;
    vid.scrollFactor.set(0, 0);
    vid.cameras = [cam];
    add(vid);

    vid.bitmap.onFormatSetup.add(function() {
        vid.setGraphicSize(FlxG.width, FlxG.height);
        vid.updateHitbox();
        vid.setPosition(0, 0);
    });

    if (vid.load(Paths.video(name, "mp4"))) {
        vid.bitmap.onEndReached.add(retrySong);
        vid.play();
    } else {
        retrySong();
    }
}

function update(elapsed:Float) {
    if (!isCustom || exiting) return;

    // controls.* = keyboard (Enter/Esc) + tombol di layar
    if (controls.ACCEPT)
        retrySong();
    else if (controls.BACK)
        exitToFreeplay();
}

function cleanupVideo() {
    if (vid != null) {
        vid.stop();
        remove(vid);
        vid.destroy();
        vid = null;
    }
}

function stopVoice() {
    if (jumpVoiceSound != null) {
        jumpVoiceSound.onComplete = null;
        jumpVoiceSound.stop();
        jumpVoiceSound = null;
    }
}

function retrySong() {
    // Cegah dipanggil dua kali (misal video selesai + tombol A bersamaan)
    if (exiting) return;
    exiting = true;
    stopVoice();

    var go = function() {
        cleanupVideo();
        PlayState.loadSong(PlayState.instance.curSong, PlayState.difficulty);
        FlxG.switchState(new PlayState());
    };

    if (cam != null) cam.fade(FlxColor.BLACK, 0.5, false, go);
    else go();
}

function exitToFreeplay() {
    if (exiting) return;
    exiting = true;
    stopVoice();

    var go = function() {
        cleanupVideo();
        FlxG.switchState(new ModState("VersionHandler"));
    };

    if (cam != null) cam.fade(FlxColor.BLACK, 0.5, false, go);
    else go();
}
