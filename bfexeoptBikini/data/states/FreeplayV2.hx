import BaseFreeplay;
import funkin.savedata.FunkinSave;

var rewatchButton:FunkinSprite;
var replayingDialogue:Bool = false;
var rewatchButtonShown:Bool = false;
var rewatchButtonHovered:Bool = false;

var rewatchFadeTween:FlxTween;
var rewatchHoverTween:FlxTween;

var dialogueScript = importScript("data/scripts/DialogueManager");
var baseFree:BaseFreeplay;
var dialogue;

var phanes:FunkinSprite;
var splat:FunkinSprite;

var blackOverlay;
var whiteBg;
var unheardMode:Bool = false;
var unheardSong;

var pendingSong:String = null;
var enteringSong:Bool = false;
var dialogueActive:Bool = false;

var totalTime:Float = 0;
var uiOffsetX:Float = 0;
var uiOffsetY:Float = 0;
var uiTween:FlxTween;
var uiTween2:FlxTween;
var lastSelection:Int = -1;
var ui:Dynamic = {x: 0, y: 0, rot: 0};

// Dideklarasikan di sini supaya aman dicek sebelum createBG() jalan
var bgSprite:FlxSprite;
var signSprite:FlxSprite;
var border:FlxSprite;

var correCorreMode:Bool = false;
var songColors:Map<String, FlxColor> = [];
var infoTexts:Array<Dynamic> = [];

// RINGAN: kotak warna polos = 1 pixel putih (cache bersama) yang diperbesar & diwarnai.
// Bitmap 1280x720 ~3,6 MB, ini cuma 4 byte.
function kotakPolos(warna:FlxColor):FlxSprite {
    var s = new FlxSprite();
    s.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
    s.scale.set(FlxG.width, FlxG.height);
    s.updateHitbox();
    s.color = warna;
    s.scrollFactor.set(0, 0);
    s.active = false;
    return s;
}

// Gaya teks skor/miss/akurasi cukup di-set SEKALI.
// Dulu di-set tiap frame -> teks digambar ulang 3x per frame (berat).
function styleInfoTexts():Void {
    var source = baseFree.songTitle;
    infoTexts = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];
    for (target in infoTexts) {
        if (target == null) continue;
        target.font = source.font;
        target.size = 18;
        target.color = source.color;
        target.alignment = source.alignment;
        target.borderStyle = source.borderStyle;
        target.borderSize = source.borderSize;
        target.borderColor = source.borderColor;
    }
}

function normalizeSongName(name:String):String {
    return name.toLowerCase().split(" ").join("-");
}

function selectedSongName():String {
    if (baseFree == null || baseFree.curSelected < 0 || baseFree.curSelected >= baseFree.songs.length) return null;
    return normalizeSongName(baseFree.songs[baseFree.curSelected].name);
}

function dialogueSaveKey(songName:String):String {
    return "seenDialogue_" + songName;
}

function hasDialogue(songName:String):Bool {
    if (dialogue == null || songName == null) return false;

    var data = Reflect.field(dialogue, "fullJsonData");
    return data != null && Reflect.hasField(data, songName);
}

function hasDialogueForSelectedSong():Bool {
    return hasDialogue(selectedSongName());
}

function hasSeenDialogue(songName:String):Bool {
    return songName != null && Reflect.field(FlxG.save.data, dialogueSaveKey(songName)) == true;
}

function markDialogueSeen(songName:String):Void {
    Reflect.setField(FlxG.save.data, dialogueSaveKey(songName), true);
    FlxG.save.flush();
}

function setFreeplayFrozen(frozen:Bool):Void {
    if (baseFree == null) return;

    baseFree.moveFreeze = frozen;
    baseFree.selectFreeze = frozen;
}

function animatePhanesOut():Void {
    if (phanes == null) return;

    phanes.playAnim("wave", true);
    FlxTween.tween(phanes, {y: phanes.y + 500}, 1, {ease: FlxEase.expoIn});
}

function enterSelectedSong():Void {
    pendingSong = null;
    enteringSong = false;
    replayingDialogue = false;
    dialogueActive = false;

    setFreeplayFrozen(false);
    baseFree.enterSong();
    animatePhanesOut();
}

function clearOldDialogueText():Void {
    if (dialogue == null || dialogue.display == null) return;

    var display = dialogue.display;

    if (Reflect.hasField(display, "text")) Reflect.setField(display, "text", "");

    var textField = Reflect.field(display, "textField");
    if (textField != null && Reflect.hasField(textField, "text")) Reflect.setField(textField, "text", "");
}

function recoverDialogue():Void {
    dialogueActive = false;
    enteringSong = false;
    replayingDialogue = false;
    pendingSong = null;

    setFreeplayFrozen(false);

    if (phanes != null) phanes.playAnim("idle", true);

    if (rewatchButton != null) {
        rewatchButton.active = false;
        rewatchButton.visible = false;
        rewatchButton.alpha = 0;
    }

    rewatchButtonShown = false;
    rewatchButtonHovered = false;
}

function createRewatchButton():Void {
    rewatchButton = new FunkinSprite(0, 0);
    rewatchButton.frames = Paths.getSparrowAtlas("menus/chat");
    rewatchButton.addAnim("idle", "idle", 4, true);
    rewatchButton.playAnim("idle", true);
    rewatchButton.antialiasing = true;
    rewatchButton.scrollFactor.set(0, 0);
    rewatchButton.scale.set(0.5, 0.5);
    rewatchButton.updateHitbox();

    rewatchButton.x = phanes.x - 40;
    rewatchButton.y = phanes.y + 210;
    rewatchButton.alpha = 0;
    rewatchButton.visible = false;
    rewatchButton.active = false;

    add(rewatchButton);
}

function updateRewatchButton():Void {
    if (rewatchButton == null) return;

    var songName = selectedSongName();
    var shouldShow = hasDialogue(songName)
        && hasSeenDialogue(songName)
        && !dialogueActive
        && !enteringSong
        && !replayingDialogue
        && !baseFree.selectFreeze
        && !baseFree.moveFreeze;

    rewatchButton.active = shouldShow;
    if (shouldShow == rewatchButtonShown) return;

    rewatchButtonShown = shouldShow;

    if (rewatchFadeTween != null) rewatchFadeTween.cancel();
    if (rewatchHoverTween != null) rewatchHoverTween.cancel();

    if (shouldShow) {
        rewatchButton.visible = true;
        rewatchButton.alpha = 0;
        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 1}, 0.25, {ease: FlxEase.quadOut});
    } else {
        rewatchButtonHovered = false;
        rewatchFadeTween = FlxTween.tween(rewatchButton, {alpha: 0}, 0.2, {
            ease: FlxEase.quadIn,
            onComplete: function(tween:FlxTween) {
                if (!rewatchButtonShown && rewatchButton != null) rewatchButton.visible = false;
            }
        });

        rewatchHoverTween = FlxTween.tween(rewatchButton.scale, {x: 0.5, y: 0.5}, 0.12, {ease: FlxEase.quadOut});
    }
}

function updateRewatchHover(elapsed:Float):Void {
    if (rewatchButton == null) return;

    var hovering = rewatchButtonShown
        && rewatchButton.visible
        && rewatchButton.active
        && FlxG.mouse.overlaps(rewatchButton)
        && rewatchButton.alpha > 0.9;

    rewatchButtonHovered = hovering;

    var targetScale = hovering ? 0.56 : 0.5;
    var lerpAmount = 1 - Math.exp(-12 * elapsed);

    rewatchButton.scale.x = FlxMath.lerp(rewatchButton.scale.x, targetScale, lerpAmount);
    rewatchButton.scale.y = FlxMath.lerp(rewatchButton.scale.y, targetScale, lerpAmount);
}

function replaySelectedDialogue():Void {
    if (dialogueActive || enteringSong || replayingDialogue) return;
    if (baseFree.selectFreeze || baseFree.moveFreeze || dialogue == null) return;

    var songName = selectedSongName();
    if (!hasDialogue(songName) || !hasSeenDialogue(songName)) return;

    clearOldDialogueText();

    replayingDialogue = true;
    enteringSong = false;
    pendingSong = null;
    dialogueActive = true;
    setFreeplayFrozen(true);

    if (rewatchButton != null) {
        rewatchButton.active = false;
        rewatchButton.visible = false;
        rewatchButton.alpha = 0;
    }

    rewatchButtonShown = false;

    try {
        dialogue.finished = false;
        dialogue.yap(dialogue, songName);
    } catch (e:Dynamic) {
        trace("Replay failed for " + songName + ": " + e);
        recoverDialogue();
    }
}

function create():Void {
    baseFree = new BaseFreeplay(this, 2);

    songColors = [
        "i-am-back" => 0xFFFF0000,
        "wordle" => 0xFF00A500,
        "fertility" => 0xFFFF0700,
        "so-retro" => 0xFFF8BE35,
        "no-phone-zone" => 0xFF745603,
        "chromosome" => 0xFF151515,
        "daddatel" => 0xFF0021FC,
        "try-and-trong" => 0xFFFFFFFF,
        "sorry-missclick" => 0xFFAC0E0E,
        "aloha-aloha" => 0xFFE3C8AA,
        "unheard" => 0xFFFFFFFF,
        "go-to-eat" => 0xFF7C0004,
        "pneumonoultramicroscopicsilicovolcanoconiosis" => 0xFF525E45,
        "carmaland-retake" => 0xFF2CFF6A,
        "pop-a-corn" => 0xFFE309FF,
        "spotting" => 0xFF009494,
        "kaka" => 0xFFFFE461,
        "ayuda-por-favor" => 0xFFE43D74,
        "la-playa" => 0xFFFFE461,
        "for-you-someday" => 0xFFFFFFFF,
        "corre-corre-que-te-pillo" => 0xFF139BCC
    ];
}

function postCreate():Void {
    baseFree.visibleSongList = [
        "i-am-back", "wordle", "fertility", "so-retro", "no-phone-zone", "chromosome"
    ];

    var cleared = FlxG.save.data.clearedSongs;
    if (cleared == null) cleared = [];

    if (cleared.contains("so-retro")) baseFree.visibleSongList.push("daddatel");
    if (cleared.contains("no-phone-zone")) baseFree.visibleSongList.push("try-and-trong");
    if (cleared.contains("try-and-trong")) baseFree.visibleSongList.push("sorry-missclick");

    baseFree.visibleSongList.push("aloha-aloha");

    if (cleared.contains("aloha-aloha")) baseFree.visibleSongList.push("unheard");

    if (cleared.contains("unheard")) {
        baseFree.visibleSongList = baseFree.visibleSongList.concat([
            "go-to-eat", "pneumonoultramicroscopicsilicovolcanoconiosis"
        ]);
    }

    if (cleared.contains("go-to-eat")) {
        baseFree.visibleSongList = baseFree.visibleSongList.concat([
            "carmaland-retake", "pop-a-corn", "spotting"
        ]);
    }

    if (cleared.contains("spotting")) baseFree.visibleSongList.push("kaka");

    if (cleared.contains("kaka")) {
        baseFree.visibleSongList = baseFree.visibleSongList.concat(["ayuda-por-favor", "la-playa"]);
    }

    if (cleared.contains("la-playa")) baseFree.visibleSongList.push("for-you-someday");
    if (cleared.contains("for-you-someday")) baseFree.visibleSongList.push("corre-corre-que-te-pillo");

    // Kode rahasia: tampilkan semua lagu V2
    // (BaseFreeplay juga sudah membuka kuncinya lewat allUnlocked())
    // (Variabel static di class script seperti BaseFreeplay.v2List tidak bisa
    //  dibaca dari luar -> dulu error "Invalid access to field copy".
    //  Jadi daftar diambil dari lagu yang sudah dimuat baseFree.)
    if (FlxG.save.data.allSongsUnlocked == true) {
        baseFree.visibleSongList = [];
        for (song in baseFree.songs)
            baseFree.visibleSongList.push(song.name.toLowerCase());
    }

    whiteBg = kotakPolos(FlxColor.WHITE);
    whiteBg.alpha = 0;
    add(whiteBg);

    blackOverlay = kotakPolos(FlxColor.BLACK);
    blackOverlay.alpha = 0;

    correCorreMode = FlxG.save.data.CorreCorreMode;

    if (correCorreMode) {
        baseFree.moveFreeze = true;
        baseFree.selectSong("corre-corre-que-te-pillo");
    }

    baseFree.songCutscenes = [
        "pool-parti" => "pizza_tower",
        "for-you-someday" => "for-you-someday",
        "fertility" => "fertility-5",
        "kaka" => "vent-art",
        "steamunlocked" => "sirope/cinematicaintrosirope"
    ];

    checkStoryProgression();

    baseFree.music = cleared.contains("unheard") ? "dim_light" : "gnomes_garden";
    baseFree.playSong();
    baseFree.createEyes();

    createBG();
    baseFree.createUI();
    createSplat();

    baseFree.border.makeGraphic(1, 1, 0xFF000000);
    baseFree.border.setGraphicSize(Std.int(1667 * 0.20 + 10), Std.int(1667 * 0.20 + 10));
    baseFree.border.updateHitbox();
    baseFree.border.screenCenter();
    baseFree.border.x = 105;
    baseFree.border.y = 145;

    baseFree.songTitle.setFormat(Paths.font("KrabbyPatty.otf"), 35, 0xFF000000, "center");
    styleInfoTexts();

    for (cover in baseFree.covers) {
        cover.scale.set(0.20, 0.20);
        cover.updateHitbox();
        cover.x = 110;
        cover.y = 150;
    }

    createPhanes();
    createDialogue();
    createRewatchButton();

    baseFree.onAccept = function() {
        tryEnterSong();
    };

    // "rot" WAJIB ada sejak awal. Dulu hanya {x, y}, jadi update() membaca
    // ui.rot yang belum ada -> error "Invalid access to field rot" tiap frame
    // (console penuh error = FPS anjlok).
    ui = {x: 0, y: 0, rot: 0};
    baseFree.onSelectionChanged = onSelectionChanged;

    add(blackOverlay);

    // Harus MENGEMBALIKAN nilai. Dulu tidak ada "return", jadi BaseFreeplay
    // selalu lanjut ke StartCredits walau so-retro sudah memuat lagunya sendiri.
    baseFree.onCustomSongLoad = function(name:String):Bool {
        return onCustomSongLoad() == true;
    };

    baseFree.changeSelection(0);

    // ---------- TOMBOL MOBILE ----------
    addDPad("LEFT_RIGHT");   // arah (dipakai BaseFreeplay untuk pindah lagu)
    addButton("A_B");  // A = pilih lagu / lanjut dialog, B = kembali
    addDPadCamera();
    addButtonCamera();
}

function playUIMoveWobble(change:Int):Void {
    var selectedName = selectedSongName();

    if (selectedName != "unheard") {
        var sound = FlxG.sound.play(Paths.sound("splat"), 0.3, false);
        sound.pitch = FlxG.random.float(0.8, 1.25);

        FlxTween.cancelTweensOf(splat);
        FlxG.camera.shake(0.005, 0.1);

        splat.playAnim("splat", true);
        splat.alpha = 0.7;
        splat.color = songColors[selectedName];
    }

    new FlxTimer().start(0.1, function(tmr:FlxTimer) {
        FlxTween.tween(splat, {alpha: 0}, 0.3);
    });

    if (uiTween != null) uiTween.cancel();
    if (uiTween2 != null) uiTween2.cancel();

    ui.x = 0;
    ui.y = -15 - FlxG.random.int(0, 10);
    ui.rot = FlxG.random.float(0.5, 1.5) * change;

    uiTween = FlxTween.tween(ui, {x: 0, y: 0, rot: 0}, 0.35, {ease: FlxEase.bounceOut});
}

function update(elapsed:Float):Void {
    if (baseFree == null || baseFree.border == null || signSprite == null) return;

    baseFree.update(elapsed);
    updateRewatchButton();
    updateRewatchHover(elapsed);

    // The button only handles clicks when it is actually available for this song.
    if (rewatchButton != null && rewatchButtonShown && rewatchButton.visible && rewatchButton.active
        && hasDialogueForSelectedSong() && !dialogueActive && !enteringSong && !replayingDialogue
        && FlxG.mouse.justPressed && FlxG.mouse.overlaps(rewatchButton)) {
        replaySelectedDialogue();
    }

    baseFree.border.angle = ui.rot;
    baseFree.songTitle.angle = ui.rot;
    signSprite.angle = ui.rot;

    for (cover in baseFree.covers) cover.angle = ui.rot;

    baseFree.songTitle.x = -360 + ui.x;
    baseFree.songTitle.y = 465 + ui.y;

    // Tiap frame cukup posisi & skala (murah), gaya sudah di styleInfoTexts()
    var source = baseFree.songTitle;
    var i:Int = 0;

    for (target in infoTexts) {
        if (target == null) continue;

        target.scale.set(source.scale.x, source.scale.y);
        target.x = source.x;
        target.y = source.y + 40 * source.scale.y + i * 18;
        i++;
    }

    baseFree.border.x = 105 + ui.x;
    baseFree.border.y = 115 + ui.y;

    signSprite.x = 50 + ui.x;
    signSprite.y = -20 + ui.y;

    splat.x = signSprite.x - 58;
    splat.y = signSprite.y + 7;
    splat.angle = signSprite.angle;

    for (cover in baseFree.covers) {
        cover.x = 110 + ui.x;
        cover.y = 120 + ui.y;
    }

    totalTime += elapsed;

    if (dialogue != null && !dialogue.finished) dialogue.update(dialogue, elapsed);
    if (dialogue != null && dialogue.finished && dialogueActive) onDialogueFinished();
}

function onDialogueFinished():Void {
    dialogueActive = false;

    if (phanes != null) phanes.playAnim("idle", true);

    if (enteringSong && pendingSong != null && !replayingDialogue) {
        pendingSong = null;
        enteringSong = false;
        baseFree.enterSong();
        animatePhanesOut();
        return;
    }

    enteringSong = false;
    pendingSong = null;
    replayingDialogue = false;
    setFreeplayFrozen(false);
}

function createSplat():Void {
    splat = new FunkinSprite(0, 0, Paths.image("states/freeplay_v2/paint"));
    splat.addAnim("splat", "white", 24, false);
    splat.scale.set(0.72, 0.72);
    splat.antialiasing = true;
    add(splat);
}

function onCustomSongLoad():Bool {
    if (selectedSongName() != "so-retro") return false;

    var realData = FunkinSave.getSongHighscore("realbobb", "real").score;
    var retroData = FunkinSave.getSongHighscore("so-retro", "hard").score;

    trace("realdata " + realData + " retrodata " + retroData);

    if ((retroData > 0 && realData > 0) || (retroData == 0 && realData == 0)) {
        getRetroVariant(2);
    } else if (realData == 0) {
        getRetroVariant(1);
    } else {
        getRetroVariant(0);
    }

    return true;
}

function tryEnterSong():Void {
    var songName = selectedSongName();
    if (songName == null) return;

    if (hasSeenDialogue(songName) || !hasDialogue(songName) || dialogue == null) {
        // Songs without dialogue should still launch normally.
        baseFree.enterSong();
        animatePhanesOut();
        return;
    }

    clearOldDialogueText();

    pendingSong = songName;
    enteringSong = true;
    replayingDialogue = false;
    dialogueActive = true;
    setFreeplayFrozen(true);

    try {
        dialogue.finished = false;
        dialogue.yap(dialogue, songName);
        markDialogueSeen(songName);
    } catch (e:Dynamic) {
        trace("Dialogue failed for " + songName + ": " + e);
        recoverDialogue();
        baseFree.enterSong();
        animatePhanesOut();
    }
}

function createDialogue():Void {
    dialogue = dialogueScript.call("newDialogueManager", [
        "v2freeplay",
        phanes,
        null,
        {
            yVisibleOffset: -25,
            textboxGraphic: "menus/v2freeplay/textbox",
            boxYVisible: FlxG.height - 215,
            boxYHidden: FlxG.height + 200,
            textPaddingX: 50,
            textAlign: "left",
            animType: "slide",
            stopWhenFinish: true,
            textColor: 0xFFC000B6
        }
    ]);

    if (dialogue == null) {
        trace("Dialogue object is null");
        return;
    }

    if (dialogue.textBox != null) add(dialogue.textBox);
    if (dialogue.display != null) add(dialogue.display);
}

function createPhanes():Void {
    phanes = new FunkinSprite(900, 340, Paths.image("menus/v2freeplay/phanes_freeplay"));

    phanes.addAnim("idle", "idle", 24, true);
    phanes.addAnim("cool", "cool", 24, true);
    phanes.addAnim("default_talk", "default_talk", 24, true);
    phanes.addAnim("up_talk", "up_talk", 24, true);
    phanes.addAnim("left_talk", "left_talk", 24, true);
    phanes.addAnim("excited", "excited", 24, true);
    phanes.addAnim("wave", "wave", 24, true);
    phanes.addAnim("sad_wave", "sad_wave", 24, true);
    phanes.addAnim("worried", "worried", 24, true);
    phanes.addAnim("paper", "paper", 24, true);
    phanes.addAnim("look_paper", "look_paper", 12, false);
    phanes.addAnim("playa", "playa", 4, true);
    phanes.addAnim("wait", "wait", 24, true);
    phanes.addAnim("sad_talk", "triste_talk", 24, true);

    phanes.antialiasing = true;
    phanes.scale.set(0.75, 0.75);

    phanes.addOffset("default_talk", 0, 6);
    phanes.addOffset("sad_talk", 0, 6);
    phanes.addOffset("left_talk", 0, 6);
    phanes.addOffset("wave", 120, 230);
    phanes.addOffset("sad_wave", 150, 230);
    phanes.addOffset("uh", 30, 0);
    phanes.addOffset("cool", 100, 0);
    phanes.addOffset("excited", 0, -50);
    phanes.addOffset("wait", 50, 50);

    phanes.playAnim("wave", true);
    add(phanes);

    new FlxTimer().start(2, function(tmr:FlxTimer) {
        if (!baseFree.selectFreeze) phanes.playAnim("idle");
    });
}

function createBG():Void {
    bgSprite = new FlxSprite(-55, -90);
    bgSprite.loadGraphic(Paths.image("states/freeplay_v2/bg"));
    bgSprite.scale.set(0.775, 0.775);
    bgSprite.updateHitbox();
    add(bgSprite);

    signSprite = new FlxSprite(50, -20);
    signSprite.loadGraphic(Paths.image("states/freeplay_v2/painting"));
    signSprite.scale.set(0.775, 0.775);
    signSprite.updateHitbox();
    signSprite.antialiasing = true;
    add(signSprite);

    border = new FlxSprite();
    border.makeGraphic(1, 1, 0xFF532A14);
    add(border);
}

function resetDialogueEvents():Void {
    for (song in baseFree.songs) Reflect.deleteField(FlxG.save.data, dialogueSaveKey(normalizeSongName(song.name)));
    FlxG.save.flush();
}

function updateSongModes():Void {
    var selectedName = selectedSongName();

    if (selectedName == "unheard") {
        if (unheardSong == null) unheardSong = FlxG.sound.play(Paths.music("unheard_fp"), 0.3, true);

        FlxTween.tween(unheardSong, {volume: 0.3}, 2);
        unheardMode = true;
        FlxG.sound.music.volume = 0;
        whiteBg.alpha = 1;
        blackOverlay.alpha = 1;
        FlxTween.tween(blackOverlay, {alpha: 0}, 2);
        bgSprite.alpha = 0;
        phanes.visible = false;
    } else if (unheardMode) {
        if (unheardSong != null) {
            FlxTween.cancelTweensOf(unheardSong);
            unheardSong.volume = 0;
            unheardSong = null;
        }

        phanes.visible = true;
        FlxTween.cancelTweensOf(blackOverlay);
        blackOverlay.alpha = 0;
        whiteBg.alpha = 0;
        unheardMode = false;
        FlxG.sound.music.volume = 1;
        bgSprite.alpha = 1;
    }
}

function onSelectionChanged(change:Int):Void {
    updateSongModes();
    playUIMoveWobble(change);
}

function getRetroVariant(val):Void {
    // Dulu "so-retro" ditambahkan berkali-kali setiap lagu dimainkan
    if (!FlxG.save.data.clearedSongs.contains("so-retro")) {
        FlxG.save.data.clearedSongs.push("so-retro");
        FlxG.save.flush();
    }

    if (val == 2) {
        if (FlxG.random.bool(50)) {
            PlayState.loadSong("realbobb", "real");
            FlxG.switchState(new PlayState());
            return;
        }

        PlayState.loadSong("so-retro", "hard");
        FlxG.switchState(new PlayState());
    } else if (val == 1) {
        PlayState.loadSong("realbobb", "real");
        FlxG.switchState(new PlayState());
    } else if (val == 0) {
        PlayState.loadSong("so-retro", "hard");
        FlxG.switchState(new PlayState());
    }
}
