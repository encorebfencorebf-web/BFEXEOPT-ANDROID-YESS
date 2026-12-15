import haxe.ds.StringMap;

// Those Who Shop
import funkin.menus.FreeplayState.FreeplaySonglist;
import funkin.backend.assets.ModsFolder;
import BaseFreeplay;
import PackManager;
import BundleLoader;
import ShopkeeperManager;

var dialogueScript = importScript("data/scripts/DialogueManager");
var shopkeeperManager:ShopkeeperManager;

var baseFree:BaseFreeplay;
var behaviours:Map<String, Dynamic> = new StringMap();
var bundles:Map<String, Dynamic> = new StringMap();
var currentBundle:String = null;

var bundleSprites:Map<String, FlxSprite> = new StringMap();
var bundleShadows:Map<String, FlxSprite> = new StringMap();

var bgSprite:FlxSprite;
var frontSprite:FlxSprite;

var dialogue:Dynamic;
var pendingSong:String = null;
var enteringSong:Bool = false;
var dialogueActive:Bool = false;
var replayingDialogue:Bool = false;

var previousSelected:Int = -1;
var vroomSound;
var carSound;

// Dialogue rewatch button
var rewatchButton:FunkinSprite;
var rewatchButtonShown:Bool = false;
var rewatchButtonHovered:Bool = false;
var rewatchFadeTween:FlxTween;
var rewatchHoverTween:FlxTween;

var moneyText:FlxText = new FlxText(0, 0, 0, "", 32);

// --- RINGAN ---
// Script behaviour lagu yang sedang dipilih disimpan di sini,
// jadi update() tidak perlu mencari & membuat objek baru setiap frame.
var curScript:Dynamic = null;
var curHasUpdate:Bool = false;
var infoTexts:Array<Dynamic> = [];
var updateParams:Array<Dynamic> = [0, null, null];

function toSongId(name:String):String {
    return name.toLowerCase().split(" ").join("-");
}

function startShopIntro() {
    FlxG.save.data.hasEnteredShop = true;

    FlxG.save.flush();

    moneyText.setFormat(Paths.font("KrabbyPatty.otf"), 52, FlxColor.YELLOW);
    moneyText.text = "9934019099134$";
    moneyText.alpha = 0;
    moneyText.antialiasing = true;
    moneyText.x = FlxG.width;
    add(moneyText);
    if (shopkeeperManager.activeShopkeeper == null) return;

    createDialogue(shopkeeperManager.activeShopkeeper, moneyText);

    if (dialogue == null) return;

    dialogue.finished = false;

    pendingSong = null;
    enteringSong = false;
    replayingDialogue = true;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    try {
        dialogue.yap(dialogue, "intro");
    } catch (e:Dynamic) {
        trace("Shop intro failed: " + e);
        recoverShopDialogue();
        return;
    }
}

function postCreate() {
    FlxG.save.data.selectedVersion = 3;

    baseFree = new BaseFreeplay(this, 4);
    shopkeeperManager = new ShopkeeperManager();

    var modPath = ModsFolder.modsPath + ModsFolder.currentModFolder;
    try {
        var loader = new BundleLoader();
        bundles = loader.loadBundles(modPath, FlxG.save.data.packList);
    } catch (e:Dynamic) {
        trace("BundleLoader.loadBundles gagal: " + e);
        bundles = new StringMap();
    }
    if (bundles == null) bundles = new StringMap();

    for (bundleName in bundles.keys()) {
        var bundleData = bundles.get(bundleName);
        if (bundleData != null && bundleData.songs != null && bundleData.songs.length > 0) {
            baseFree.forceUnlockSongs.push(bundleData.songs[0]);
        }
    }

    baseFree.songs = getSongs();

    buildBehavMap();
    showSongs();

    if (baseFree.songs.length == 0) {
        trace("No songs are in the shop");
        var emptyText = new FlxText(0, FlxG.height / 2 - 20, FlxG.width, "SHOP KOSONG - tekan BACK", 32);
        emptyText.alignment = "center";
        add(emptyText);
        addShopButtons();
        return;
    }

    for (song in baseFree.songs) {
        tryCallFunc(toSongId(song.name), "onCreate", [this, baseFree]);
    }

    baseFree.createEyes();
    createBG();

    for (song in baseFree.songs) {
        tryCallFunc(toSongId(song.name), "postBgCreate", [this, baseFree]);
    }

    baseFree.createUI();
    infoTexts = [baseFree.songScore, baseFree.songMiss, baseFree.songAcc];
    updateParams[1] = this;
    updateParams[2] = baseFree;
    moveCovers();
    createBundleSprites();
    createRewatchButton();

    baseFree.onSelectionChanged = onSelectionChanged;
    baseFree.onSongTransitionStarted = onSongTransitionStarted;
    baseFree.onSongTransitionFinished = onSongTransitionFinished;
    baseFree.onAccept = onAccept;
    baseFree.onCustomSongLoad = onCustomSongLoad;

    var lastSong:String = FlxG.save.data.lastShopSong != null ? FlxG.save.data.lastShopSong : "sorry-missclick";

    if (!baseFree.selectSong(lastSong)) {
        baseFree.changeSelection(0);
    }

    baseFree.songTitle.color = FlxColor.BLACK;

    handleIntroSounds();

    if (! FlxG.save.data.hasEnteredShop == true)
        startShopIntro();

    addShopButtons();
}

function addShopButtons() {
    addDPad("LEFT_RIGHT");
    addButton("A_B");
    addDPadCamera();
    addButtonCamera();
}

function handleIntroSounds() {
    FlxG.sound.play(Paths.sound("menu/shop/engine_start"), 0.7, false).pitch = FlxG.random.float(0.7, 1);

    new FlxTimer().start(1, function(_) {
        vroomSound = FlxG.sound.play(Paths.sound("menu/shop/engine_vroom"), 2, true);
        vroomSound.pitch = 0.7;
        // Dulu suara loop ini tetap jalan selamanya di volume 0.
        // Sekarang dihentikan setelah hilang.
        FlxTween.tween(vroomSound, {volume: 0}, 10, {
            onComplete: function(_) {
                if (vroomSound != null) vroomSound.stop();
                vroomSound = null;
            }
        });
    });
}

function getSongs():Array {
    var finalArray:Array = [];
    var list = FreeplaySonglist.get(false).songs;

    for (bundleName in bundles.keys()) {
        var bundle = bundles.get(bundleName);
        if (bundle == null || bundle.songs == null) continue;

        for (songId in bundle.songs) {
            for (song in list) {
                if (toSongId(song.name) != songId) continue;

                var alreadyAdded = false;
                for (existing in finalArray) {
                    if (toSongId(existing.name) == songId) {
                        alreadyAdded = true;
                        break;
                    }
                }

                if (!alreadyAdded) finalArray.push(song);
                break;
            }
        }
    }

    return finalArray;
}

function buildBehavMap() {
    for (song in baseFree.songs) {
        var songId = toSongId(song.name);
        var path = "songs/" + songId + "/shop_data/behaviour";

        if (Assets.exists(path + ".hx")) behaviours.set(songId, importScript(path));
    }
}

function onSelectionChanged(change:Int) {
    playBounceAnim(change);

    if (previousSelected >= 0 && previousSelected < baseFree.songs.length) {
        var previousSong = baseFree.songs[previousSelected];
        tryCallFunc(toSongId(previousSong.name), "onDeselect", [
            this,
            baseFree,
            baseFree.getSongState(previousSelected)
        ]);
    }

    var currentSong = baseFree.songs[baseFree.curSelected];

    // Simpan script lagu ini sekali saat pindah pilihan
    curScript = behaviours.get(toSongId(currentSong.name));
    curHasUpdate = curScript != null && Reflect.isFunction(curScript.get("update"));

    updateBundleSprite();
    updateBundleMusic();

    if (currentBundle != null) {
        var bundleData = bundles.get(currentBundle);
        if (bundleData != null && bundleData.shopkeeper != null) {
            shopkeeperManager.switchTo(bundleData.shopkeeper, this);
        }
    }

    tryCallFunc(toSongId(currentSong.name), "onSelect", [
        this,
        baseFree,
        baseFree.getSongState(baseFree.curSelected)
    ]);

    previousSelected = baseFree.curSelected;
    positionRewatchButton();
    updateRewatchButton();

    saveSelectedSong();
}

function onSongTransitionStarted() {
    tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onSongTransitionStarted", [this, baseFree]);
}

function onSongTransitionFinished() {
    tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onSongTransitionFinished", [this, baseFree]);
}

function onAccept() {
    var call = tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onAccept", [this, baseFree]);

    if (call.status != "called") tryStartDialogue();
}

function hasSeenDialogue(songName:String):Bool {
    return songName != null && Reflect.field(FlxG.save.data, "seenDialogue_" + songName) == true;
}

function hasDialogue(songName:String):Bool {
    if (songName == null || dialogueScript == null) return false;

    var data = Reflect.field(dialogue, "fullJsonData");
    return data != null && Reflect.hasField(data, songName);
}

function tryStartDialogue() {
    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);

    if (hasSeenDialogue(songName)) {
        tryEnterSong();
        return;
    }

    if (shopkeeperManager.activeShopkeeper == null) {
        tryEnterSong();
        return;
    }

    createDialogue(shopkeeperManager.activeShopkeeper);

    if (dialogue == null) {
        tryEnterSong();
        return;
    }

    dialogue.finished = false;
    pendingSong = songName;
    enteringSong = true;
    replayingDialogue = false;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    try {
        dialogue.yap(dialogue, songName);
        Reflect.setField(FlxG.save.data, "seenDialogue_" + songName, true);
        FlxG.save.flush();
    } catch (e:Dynamic) {
        trace("Dialogue failed for " + songName + ": " + e);
        recoverShopDialogue();
        tryEnterSong();
    }
}

function tryEnterSong() {
    for (eye in baseFree.eyes) {
        eye.updateHitbox();
        eye.x = FlxG.width - eye.width - 170;
        //eye.y = 150;
    }

    // Simpan ke disk sekali di sini, bukan setiap kali scroll
    FlxG.save.flush();

    var call = tryCallFunc(toSongId(baseFree.songs[baseFree.curSelected].name), "onEnter", [this, baseFree]);

    if (call.status != "called") {
        baseFree.enterSong();
        shopkeeperManager.playAnim("wave");
        FlxTween.tween(shopkeeperManager.activeShopkeeper, {y: shopkeeperManager.activeShopkeeper.y + 500}, 0.75, {ease:FlxEase.backIn});
    }
}

function createDialogue(targetSprite:Dynamic, hands:Dynamic = null) {
    var shopkeeperName = shopkeeperManager.currentShopkeeperName;
    var charTextColor:FlxColor = shopkeeperManager.getTextColor(shopkeeperName);
    var charAnimType:String = shopkeeperManager.getAnimType(shopkeeperName);
    var charVoiceBleep:String = shopkeeperManager.getVoiceBleep(shopkeeperName);

    // Buang kotak dialog lama dulu. Dulu tiap dialog baru menambah
    // textbox + teks baru tanpa menghapus yang lama (menumpuk di memori).
    if (dialogue != null) {
        if (dialogue.textBox != null) { remove(dialogue.textBox); dialogue.textBox.destroy(); }
        if (dialogue.display != null) { remove(dialogue.display); dialogue.display.destroy(); }
        dialogue = null;
    }

    dialogue = dialogueScript.call("newDialogueManager", [
        currentBundle,
        targetSprite,
        hands,
        {
            yVisibleOffset: -25,
            textboxGraphic: "menus/v2freeplay/textbox",
            boxYVisible: FlxG.height - 215,
            boxYHidden: FlxG.height + 200,
            textPaddingX: 50,
            textAlign: "left",
            animType: charAnimType,
            stopWhenFinish: true,
            textColor: charTextColor,
            voiceBleep: charVoiceBleep
        }
    ]);

    if (dialogue == null) return;
    if (dialogue.textBox != null) add(dialogue.textBox);
    if (dialogue.display != null) add(dialogue.display);
}

function onCustomSongLoad(songName:String) {
    var call = tryCallFunc(toSongId(songName), "customLoad", [baseFree]);
    return call.status == "called";
}

function update(elapsed:Float) {
    if (baseFree == null || baseFree.songs == null || baseFree.songs.length == 0) {
        if (controls.BACK || FlxG.keys.justPressed.ESCAPE) FlxG.switchState(new ModState("BHTitleState"));
        return;
    }

    // PENYEBAB UTAMA BERAT: dulu semua gaya teks di-set ulang tiap frame,
    // termasuk size yang bolak-balik (source.size lalu 25), jadi 3 teks
    // digambar ulang dari nol tiap frame. Sekarang hanya diubah kalau beda.
    var source = baseFree.songTitle;
    var i:Int = 0;

    for (target in infoTexts) {
        if (target == null) continue;

        if (target.font != source.font) target.font = source.font;
        if (target.size != 25) target.size = 25;
        if (target.color != source.color) target.color = source.color;
        if (target.alignment != source.alignment) target.alignment = source.alignment;
        if (target.borderStyle != source.borderStyle) target.borderStyle = source.borderStyle;
        if (target.borderSize != source.borderSize) target.borderSize = source.borderSize;
        if (target.borderColor != source.borderColor) target.borderColor = source.borderColor;

        target.scale.set(source.scale.x, source.scale.y);
        target.x = source.x;
        target.y = source.y + 40 * source.scale.y + i * 25;
        i++;
    }

    baseFree.update(elapsed);

    if (curHasUpdate) {
        updateParams[0] = elapsed;
        curScript.call("update", updateParams);
    }

    updateRewatchButton();
    updateRewatchHover(elapsed);

    if (rewatchButton != null
        && rewatchButtonShown
        && rewatchButton.active
        && rewatchButton.visible
        && FlxG.mouse.justPressed
        && FlxG.mouse.overlaps(rewatchButton)) {
        replaySelectedDialogue();
    }

    if (dialogue != null && !dialogue.finished) dialogue.update(dialogue, elapsed);

    if (dialogue != null && dialogue.finished && dialogueActive) {
        dialogueActive = false;
        if (shopkeeperManager != null) shopkeeperManager.playAnim("idle", true);

        if (enteringSong && pendingSong != null && !replayingDialogue) {
            enteringSong = false;
            pendingSong = null;
            tryEnterSong();
        } else {
            enteringSong = false;
            pendingSong = null;
            replayingDialogue = false;
            baseFree.moveFreeze = false;
            baseFree.selectFreeze = false;
            FlxTween.tween(shopkeeperManager.activeShopkeeper, {alpha:1},0.25);
        }

        updateRewatchButton();
    }
}

function createBG() {
    var scaleFactor:Float = 1.75; // 0.7 x 2.5 (back/front 40%)
    var hDisplace:Float = 140;

    bgSprite = new FlxSprite(-95, -430);
    bgSprite.loadGraphic(Paths.image("states/shop/back"));
    bgSprite.scale.set(scaleFactor, scaleFactor);
    bgSprite.updateHitbox();
    bgSprite.screenCenter();
    bgSprite.x += hDisplace;
    add(bgSprite);

    shopkeeperManager.addShopkeepers(this);

    frontSprite = new FlxSprite(50, -150);
    frontSprite.loadGraphic(Paths.image("states/shop/front"));
    frontSprite.scale.set(scaleFactor, scaleFactor);
    frontSprite.updateHitbox();
    frontSprite.screenCenter();
    frontSprite.x += hDisplace;
    add(frontSprite);
}

function showSongs() {
    for (song in baseFree.songs) {
        var songId = toSongId(song.name);
        var call = tryCallFunc(songId, "doShow");

        if (call.status != "called") {
            baseFree.visibleSongList.push(songId);
            continue;
        }

        if (call.value) baseFree.visibleSongList.push(songId);
    }
}

function tryCallFunc(song:String, name:String, params:Array<Dynamic> = null):Dynamic {
    var script = behaviours.get(song);

    if (script == null) return {status: "no_script", value: null};

    var func = script.get(name);
    if (func == null || !Reflect.isFunction(func)) return {status: "no_function", value: null};

    return {
        status: "called",
        value: script.call(name, params)
    };
}

function moveCovers() {
    var scale:Float = 0.18;
    var displaceX:Float = -5;
    var displaceY:Float = -10;

    for (cover in baseFree.covers) {
        cover.scale.set(scale, scale);
        cover.updateHitbox();
        cover.x += displaceX;
        cover.y += displaceY;
    }

    var selectedCover = baseFree.covers[baseFree.curSelected];

    baseFree.border.setGraphicSize(Std.int(selectedCover.width + 10), Std.int(selectedCover.height + 10));
    baseFree.border.updateHitbox();
    baseFree.border.makeGraphic(1, 1, FlxColor.BLACK);
    baseFree.titleOffsetY -= 120;
    baseFree.border.x = selectedCover.x - 5;
    baseFree.border.y = selectedCover.y - 5;
}

function clearProgress() {
    for (song in baseFree.songs) {
        FlxG.save.data.clearedSongs.remove(song.name);
    }

    FlxG.save.flush();
}

function getBundleForSong(songName:String):String {
    var songId = toSongId(songName);

    for (bundleName in bundles.keys()) {
        var bundle = bundles.get(bundleName);
        if (bundle != null && bundle.songs != null && bundle.songs.contains(songId)) return bundleName;
    }

    return null;
}

// RINGAN: gambar bundle tidak lagi dimuat semua di awal.
// Dibuat hanya saat bundle itu pertama kali dipilih (lihat getBundleSprite).
function createBundleSprites() {}

function getBundleSprite(bundleName:String) {
    if (bundleSprites.exists(bundleName)) return;

    var posX:Float = 5;
    var posY:Float = 10;
    var scale:Float = 0.2;
    var angle:Float = -10;

    // Sisipkan di bawah tombol rewatch supaya urutan gambar sama seperti dulu
    var pos:Int = rewatchButton != null ? members.indexOf(rewatchButton) : -1;

    {
        var shadow = new FlxSprite();
        shadow.loadGraphic(Paths.image("menus/bundles/" + bundleName));
        shadow.scrollFactor.set(1, 1);
        shadow.scale.set(scale, scale);
        shadow.updateHitbox();
        shadow.visible = false;
        shadow.angle = angle;
        shadow.x = posX + scale * 20;
        shadow.y = posY + scale * 20;
        shadow.antialiasing = true;
        shadow.color = FlxColor.BLACK;
        shadow.alpha = 0.4;
        shadow.active = false;

        if (pos >= 0) { insert(pos, shadow); pos++; } else add(shadow);
        bundleShadows.set(bundleName, shadow);

        var sprite = new FlxSprite();
        sprite.loadGraphic(Paths.image("menus/bundles/" + bundleName));
        sprite.scrollFactor.set(1, 1);
        sprite.scale.set(scale, scale);
        sprite.updateHitbox();
        sprite.visible = false;
        sprite.angle = angle;
        sprite.x = posX;
        sprite.y = posY;
        sprite.antialiasing = true;
        sprite.active = false;

        if (pos >= 0) insert(pos, sprite); else add(sprite);
        bundleSprites.set(bundleName, sprite);
    }
}

function updateBundleSprite() {
    for (bundleName in bundleSprites.keys()) {
        var sprite = bundleSprites.get(bundleName);
        var shadow = bundleShadows.get(bundleName);

        if (sprite != null) sprite.visible = false;
        if (shadow != null) shadow.visible = false;
    }

    var currentSong = baseFree.songs[baseFree.curSelected];
    currentBundle = getBundleForSong(currentSong.name);

    if (currentBundle == null) return;

    getBundleSprite(currentBundle);
    var sprite = bundleSprites.get(currentBundle);
    var shadow = bundleShadows.get(currentBundle);

    if (sprite != null) sprite.visible = true;
    if (shadow != null) shadow.visible = true;
}

function createRewatchButton() {
    rewatchButton = new FunkinSprite(0, 0);
    rewatchButton.frames = Paths.getSparrowAtlas("menus/chat");
    rewatchButton.addAnim("idle", "idle", 4, true);
    rewatchButton.playAnim("idle", true);
    rewatchButton.antialiasing = true;
    rewatchButton.scrollFactor.set(0, 0);
    rewatchButton.scale.set(0.5, 0.5);
    rewatchButton.updateHitbox();
    rewatchButton.alpha = 0;
    rewatchButton.visible = false;
    rewatchButton.active = false;

    add(rewatchButton);
    positionRewatchButton();
}

function positionRewatchButton() {
    if (rewatchButton == null || shopkeeperManager.activeShopkeeper == null) return;

    rewatchButton.x = FlxG.width - rewatchButton.width * 1.1;
    rewatchButton.y = 10;
}

function updateRewatchButton() {
    if (rewatchButton == null || baseFree == null || baseFree.songs.length == 0) return;

    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);
    var shouldShow = hasSeenDialogue(songName)
        && !dialogueActive
        && !enteringSong
        && !replayingDialogue
        && !baseFree.selectFreeze
        && !baseFree.moveFreeze
        && shopkeeperManager.activeShopkeeper != null;

    rewatchButton.active = shouldShow;
    if (shouldShow == rewatchButtonShown) return;

    rewatchButtonShown = shouldShow;

    if (rewatchFadeTween != null) rewatchFadeTween.cancel();
    if (rewatchHoverTween != null) rewatchHoverTween.cancel();

    if (shouldShow) {
        positionRewatchButton();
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

function updateRewatchHover(elapsed:Float) {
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

function replaySelectedDialogue() {
    if (dialogueActive || enteringSong || replayingDialogue || baseFree.selectFreeze || baseFree.moveFreeze) return;
    if (shopkeeperManager.activeShopkeeper == null) return;

    var songName = toSongId(baseFree.songs[baseFree.curSelected].name);
    if (!hasSeenDialogue(songName)) return;

    createDialogue(shopkeeperManager.activeShopkeeper);
    if (dialogue == null) return;

    dialogue.finished = false;
    pendingSong = null;
    enteringSong = false;
    replayingDialogue = true;
    dialogueActive = true;

    baseFree.moveFreeze = true;
    baseFree.selectFreeze = true;

    rewatchButton.active = false;
    rewatchButton.visible = false;
    rewatchButton.alpha = 0;
    rewatchButtonShown = false;

    try {
        dialogue.yap(dialogue, songName);
    } catch (e:Dynamic) {
        trace("Dialogue replay failed for " + songName + ": " + e);
        recoverShopDialogue();
    }
}

function recoverShopDialogue() {
    dialogueActive = false;
    enteringSong = false;
    replayingDialogue = false;
    pendingSong = null;

    baseFree.moveFreeze = false;
    baseFree.selectFreeze = false;

    if (shopkeeperManager != null) shopkeeperManager.playAnim("idle", true);
}

function playBounceAnim(int:Int) {
    FlxG.camera.shake(0.003, 0.07);
    FlxG.sound.play(Paths.sound("menu/shop/scroll"), 0.6, false).pitch = FlxG.random.float(0.9, 1.1);

    carSound = FlxG.sound.play(
        Paths.sound("menu/shop/car_bounce" + Std.int(FlxG.random.int(1, 5))),
        0.7,
        false
    );
    carSound.pitch = FlxG.random.float(0.8, 1);
    FlxTween.tween(carSound, {volume: 0}, 2);

    FlxTween.cancelTweensOf(FlxG.camera.scroll);
    FlxTween.cancelTweensOf(FlxG.camera);
    FlxG.camera.scroll.y = -10;
    FlxG.camera.angle = int * FlxG.random.float(-0.3, 1);
    FlxTween.tween(FlxG.camera.scroll, {y: 0}, 0.75, {ease: FlxEase.elasticOut});
    FlxTween.tween(FlxG.camera, {angle: 0}, 0.75, {ease: FlxEase.elasticOut});
}

function saveSelectedSong() {
    if (baseFree == null || baseFree.songs.length == 0) return;

    var song = baseFree.songs[baseFree.curSelected];
    FlxG.save.data.lastShopSong = toSongId(song.name);
    // flush() (tulis ke disk) dihapus dari sini: dulu dipanggil SETIAP scroll
    // dan bikin patah-patah di HP. Sekarang flush saat masuk lagu / keluar menu.
}

function destroy() {
    FlxG.save.flush();
    if (vroomSound != null) { vroomSound.stop(); vroomSound = null; }
    curScript = null;
    infoTexts = [];
}

var currentMusicBundle:String = null;

function updateBundleMusic() {
    if (currentBundle == null || currentBundle == currentMusicBundle) return;

    currentMusicBundle = currentBundle;

    FlxG.sound.music.stop();

    baseFree.music = currentBundle;
    baseFree.playSong();
}
