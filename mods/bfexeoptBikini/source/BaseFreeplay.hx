import haxe.ds.StringMap;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.group.FlxSpriteGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextBorderStyle;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import funkin.savedata.FunkinSave;
import funkin.menus.FreeplayState.FreeplaySonglist;

class BaseFreeplay {
    public var state:FlxState;
    public var v:Int;

    
    static public var v1List:Array = [
        "guater-game",
        "f-is-for-fevil",
        "infinete",
        "sunderwater",
        "catch-and-fish",
        "bubbletwister"
    ];

    static public var v3List:Array = [
        "vash-a-morir",
        "paracetamol",
        "ups-me-caigo",
        "rent-due",
        "rumbeling",
        "powerscaling",
        "barnacles",
        "made-in-china",
        "steamunlocked",
        "flintstone",
        "pool-parti",
        "mega-mortal-madness"
    ];

    static public var v2List:Array = [
        "i-am-back",
        "wordle",
        "fertility",
        "so-retro",
        "no-phone-zone",
        "chromosome",
        "daddatel",
        "try-and-trong",
        "aloha-aloha",
        "unheard",
        "go-to-eat",
        "pneumonoultramicroscopicsilicovolcanoconiosis",
        "carmaland-retake",
        "pop-a-corn",
        "spotting",
        "kaka",
        "ayuda-por-favor",
        "la-playa",
        "for-you-someday",
        "corre-corre-que-te-pillo"
    ];

    public var visibleSongList:Array<String> = [];
    public var forceUnlockSongs:Array<String> = [];
    public var songs:Array<Dynamic> = [];
    public var curSelected:Int = 0;
    public var moveFreeze:Bool = false;
    public var selectFreeze:Bool = false;

    public var music:String = "";

    public var songMixes:Map<String, Array<String>> = new StringMap();
    public var songCutscenes:Map<String, String> = new StringMap();

    public var border:FlxSprite;
    public var covers:Array<FlxSprite> = [];
    public var eyes:Array<FlxSprite> = [];

    public var songTitle:FlxText;
    public var titleOffsetX:Float;
    public var titleOffsetY:Float;
    public var songScore:FlxText;
    public var songAcc:FlxText;
    public var songMiss:FlxText;

    public var tweenProgress:FlxTween;

    public var onSelectionChanged:Int->Void = null;
    public var onAccept:Void->Void = null;
    public var onEscape:Void->Void = null;

    public var onSongTransitionStarted:Void->Void = null;
    public var onSongTransitionFinished:Void->Void = null;
    public var onCustomSongLoad:String->Bool = null;

    public var selectingSong:Bool = false;

    public var targetZoom:Float = 2.2;
    public var moveAmount:Float = 300;
    public var moveUpAmount:Float = -110;

    public var alertStory:Bool = false;
    public var canSkip:Bool = false;
    public var skipSong:FlxSprite;

    public function new(s:FlxState, _v:Int) {
        FlxG.mouse.visible = true;

        // "== []" selalu false di Haxe, jadi cek panjangnya.
        // .copy() supaya push ke clearedSongs tidak ikut mengubah v1List.
        if (FlxG.save.data.clearedSongs == null || FlxG.save.data.clearedSongs.length == 0) {
            FlxG.save.data.clearedSongs = v1List.copy();
            FlxG.save.flush();
        }

        state = s;
        v = _v;

        var lastSelectedSong:Int = Reflect.field(FlxG.save.data, "lastSelectedSongV" + Std.string(v));
        songs = getSongs(v);

        if (lastSelectedSong != null) {
            curSelected = lastSelectedSong;

            if (curSelected >= songs.length || curSelected < 0) curSelected = 0;
        }
        else {
            curSelected = 0;
        }

        skipSong = new FlxSprite(FlxG.width/2, 10, Paths.image("menus/skip"));
        skipSong.scale.set(0.7,0.7);
        skipSong.updateHitbox();
        skipSong.x -= skipSong.width / 2;
        skipSong.alpha = 0.75;

        playSong();
    }

    public function playSong() {
        if (music == null || music == "") return;

        if (FlxG.sound.music != null) FlxG.sound.music.stop();
        FlxG.sound.playMusic(Paths.music(music), 1, true);
    }

    public function getSongs(v) {
        var finalArray:Array = [];
        var list = FreeplaySonglist.get().songs;
        var targetArray:Array = [];

        switch (v) {
            case 1:
                targetArray = v1List;
            case 2:
                targetArray = v2List;
            case 3:
                targetArray = v3List;
            case 4:
                return [];
        }

        visibleSongList = targetArray.copy(); // salinan, jangan ubah daftar static

        for (song in list) {
            if (targetArray.contains(song.name.toLowerCase())) finalArray.push(song);
        }

        return finalArray;
    }

    // ---------- KODE RAHASIA ----------
    // Diisi oleh BHTitleState saat kode "bfexeopt" dimasukkan.
    public function allUnlocked():Bool {
        return FlxG.save.data.allSongsUnlocked == true;
    }

    public function isSongSkip(index:Int):Bool {
        if (allUnlocked()) return false; // semua lagu tampil
        var currentSongName:String = songs[index].name.toLowerCase();
        return !visibleSongList.contains(currentSongName);
    }

    public function isSongUnlocked(index:Int):Bool {
        if (index < 0 || index >= songs.length) return false;
        if (index == 0 || allUnlocked()) return true;

        var currentSongName:String = songs[index].name.toLowerCase();
        if (forceUnlockSongs.contains(currentSongName)) return true;

        var clearedList:Array<String> = FlxG.save.data.clearedSongs;
        var previousIndex:Int = index - 1;

        while (previousIndex >= 0 && isSongSkip(previousIndex)) {
            previousIndex--;
        }

        if (previousIndex < 0) return true;

        var previousSongName:String = songs[previousIndex].name.toLowerCase();
        return clearedList != null && clearedList.contains(previousSongName);
    }

    public function isSongBeaten(index:Int):Bool {
        // Dengan kode rahasia: nama & cover asli langsung terlihat (bukan "???")
        if (allUnlocked()) return true;

        var currentSongName:String = songs[index].name.toLowerCase();
        var clearedList:Array<String> = FlxG.save.data.clearedSongs;

        return clearedList != null && clearedList.contains(currentSongName);
    }

    public function createEyes() {
        eyes = [];

        for (i => song in songs) {
            var name = song.displayName.toLowerCase().split(" ").join("-");
            var ojo = new FlxSprite(805, 100);

            ojo.loadGraphic(Paths.image("ojitos/" + name));
            ojo.scale.set(0.28, 0.28);
            ojo.updateHitbox();
            ojo.alpha = 0;
            ojo.ID = i;

            eyes.push(ojo);
            state.add(ojo);
        }
    }

    public function updateEyes() {
        for (o in eyes) {
            FlxTween.cancelTweensOf(o);
            o.alpha = 0;

            if (o.ID == curSelected) o.x = 807;
        }
    }

    public function createUI() {
        border = new FlxSprite(0, 0);
        border.makeGraphic(1, 1, 0xFF592004);
        border.setGraphicSize(Std.int(1667 * 0.25 + 10), Std.int(1667 * 0.25 + 10));
        border.updateHitbox();
        border.screenCenter();
        border.x = 105;
        border.y = 155 - 20;

        state.add(border);

        for (i => song in songs) {
            var cover = new FlxSprite();

            if (!isSongUnlocked(i)) {
                cover.loadGraphic(Paths.image("menus/covers/locked"));
            }
            else if (!isSongBeaten(i)) {
                cover.loadGraphic(Paths.image("menus/covers/unknown"));
            }
            else {
                var name = song.displayName.toLowerCase().split(" ").join("-");
                cover.loadGraphic(Paths.image("menus/covers/" + name));
            }

            cover.scale.set(0.25, 0.25);
            cover.updateHitbox();
            cover.screenCenter();
            cover.x = 110;
            cover.y = 140;
            cover.alpha = 0;
            cover.ID = i;

            covers.push(cover);
            state.add(cover);
        }

        songTitle = new FlxText(0, 50, FlxG.width, "SONG");
        songScore = new FlxText(0, 50, FlxG.width, "SCORE");
        songMiss = new FlxText(0, 50, FlxG.width, "MISSES");
        songAcc = new FlxText(0, 50, FlxG.width, "ACC");
        
        songTitle.antialiasing = true;
        songScore.antialiasing = true;
        songAcc.antialiasing = true;
        songMiss.antialiasing = true;

        songTitle.setFormat(Paths.font("KrabbyPatty.otf"), 35, 0xFF592004, "center");

        if (covers.length > 0) {
            songTitle.x = covers[0].x + covers[0].width / 2 - songTitle.width / 2 + titleOffsetX;
            songTitle.y = covers[0].y + 300 + titleOffsetY;
        }

        state.add(songTitle);
        state.add(songScore);
        state.add(songMiss);
        state.add(songAcc);

        state.add(skipSong);
    }

    public function update(elapsed:Float) {
        if (!moveFreeze) {
            if (state.controls.LEFT_P) changeSelection(-1);
            if (state.controls.RIGHT_P) changeSelection(1);

            if (canSkip) {
                // Option A: Click on the skip sprite with the mouse
                var mouseClicked = FlxG.mouse.justPressed && FlxG.mouse.overlaps(skipSong);
                // Option B: Press a specific key (e.g., S or SPACE) to skip
                var keyClicked = FlxG.keys.justPressed.SPACE; // You can change SPACE to another key if you prefer

                if (mouseClicked || keyClicked) {
                    skipCurrentSong();
                }
            }
        }

        if (!selectFreeze) {
            if (state.controls.ACCEPT) {
                if (!isSongUnlocked(curSelected)) {
                    FlxG.sound.play(Paths.sound("block"), 0.7);
                    FlxG.camera.shake(0.005, 0.1);
                    return;
                }

                FlxTween.tween(skipSong, {y: -100}, 0.25, {ease:FlxEase.expoIn});

                if (onAccept != null) onAccept();
                else{
                    enterSong();
                }
            }
        }

        if (state.controls.BACK) {
            switch (v) {
                case 1:
                    FlxG.save.data.lastSelectedSongV1 = curSelected;
                case 2:
                    FlxG.save.data.lastSelectedSongV2 = curSelected;
                case 3:
                    FlxG.save.data.lastSelectedSongV3 = curSelected;
            }

            FlxG.save.flush();

            if (onEscape != null) onEscape();
            else FlxG.switchState(new ModState("BHTitleState"));
        }
    }

    public function changeSelection(change:Int = 0) {
        if (songs.length == 0) return;

        var step:Int = change == 0 ? 1 : (change > 0 ? 1 : -1);
        curSelected += change;

        if (curSelected < 0) curSelected = songs.length - 1;
        if (curSelected >= songs.length) curSelected = 0;

        // Lewati lagu tersembunyi pakai loop (dulu rekursif dan bisa
        // jalan terus tanpa henti kalau semua lagu tersembunyi)
        var tries:Int = 0;
        while (isSongSkip(curSelected) && tries < songs.length) {
            curSelected += step;
            if (curSelected < 0) curSelected = songs.length - 1;
            if (curSelected >= songs.length) curSelected = 0;
            tries++;
        }

        if (!isSongUnlocked(curSelected)) {
            songTitle.text = "[ LOCKED ]";
        }
        else if (!isSongBeaten(curSelected)) {
            songTitle.text = "< ??? >";
        }
        else {
            songTitle.text = "< " + songs[curSelected].displayName.toUpperCase() + " >";
        }

        var cover = covers[curSelected];

        songTitle.x = cover.x + cover.width / 2 - songTitle.width / 2 + titleOffsetX;
        songTitle.y = cover.y + 430 + titleOffsetY;
        songScore.text = "SCORE: " + getSongScore();

        for (cover in covers) {
            cover.alpha = cover.ID == curSelected ? 1 : 0;
        }

        updateEyes();
        updateSkipSong();

        if (onSelectionChanged != null) onSelectionChanged(change);
    }

    public function enterSong() {
        selectingSong = true;
        moveFreeze = true;
        selectFreeze = true;

        var songData = songs[curSelected];

        if (songMixes.exists(songData.name.toLowerCase())) {
            FlxG.save.data.mixList = songMixes.get(songData.name.toLowerCase());
            FlxG.save.data.songData = songData;

            state.persistentUpdate = false;
            state.openSubState(new ModSubState("ChooseSongMix"));
            return;
        }

        switch (v) {
            case 1:
                FlxG.save.data.lastSelectedSongV1 = curSelected;
            case 2:
                FlxG.save.data.lastSelectedSongV2 = curSelected;
            case 3:
                FlxG.save.data.lastSelectedSongV3 = curSelected;
        }

        FlxG.save.flush();
        FlxG.sound.play(Paths.sound("menu/freeplay_select"), 1);

        if (onSongTransitionStarted != null) onSongTransitionStarted();

        var startX = FlxG.camera.scroll.x;
        var startY = FlxG.camera.scroll.y;

        FlxTween.tween(FlxG.camera, {zoom: targetZoom}, 4, {ease: FlxEase.quadInOut});
        FlxTween.num(startX, startX + moveAmount, 4, {ease: FlxEase.quadInOut}, function(v) {
            FlxG.camera.scroll.x = v;
        });
        FlxTween.num(startY, startY + moveUpAmount, 4, {ease: FlxEase.quadInOut}, function(v) {
            FlxG.camera.scroll.y = v;
        });

        for (o in eyes) {
            FlxTween.cancelTweensOf(o);
            o.alpha = 0;
        }

        var selectedEye = eyes[curSelected];
        selectedEye.alpha = 0;

        if (FlxG.sound.music != null) FlxG.sound.music.stop();

        FlxTween.tween(selectedEye, {alpha: 0.35}, 4, {
            ease: FlxEase.quadIn,
            onComplete: function(_) {
                // RINGAN: 1x1 pixel diperbesar (dulu bitmap 1280x720)
                var fadeBlock = new FlxSprite();
                fadeBlock.makeGraphic(1, 1, FlxColor.WHITE, false, "px_putih");
                fadeBlock.scale.set(FlxG.width, FlxG.height);
                fadeBlock.updateHitbox();
                fadeBlock.color = FlxColor.BLACK;
                fadeBlock.active = false;
                fadeBlock.scrollFactor.set(0, 0);
                fadeBlock.alpha = 1;
                state.add(fadeBlock);

                if (onSongTransitionFinished != null) onSongTransitionFinished();

                new FlxTimer().start(2.5, function(_) {
                    setupSong();
                });
            }
        });
    }

    public function setupSong() {
        var songData = songs[curSelected];
        var songName = songData.name.toLowerCase();

        if (songCutscenes.exists(songData.name)) {
            FlxG.save.data.cutsceneToPlay = songCutscenes[songData.name];
        }
        else {
            FlxG.save.data.cutsceneToPlay = null;
        }

        PlayState.loadSong(songData.name, songData.difficulties[0]);

        if (onCustomSongLoad != null && onCustomSongLoad(songData.name)) return;
        
        FlxG.switchState(new ModState("StartCredits"));
    }

    public function selectSong(name:String):Bool {
        var target = name.toLowerCase();

        for (i => song in songs) {
            if (song.name.toLowerCase() == target) {
                curSelected = i;
                changeSelection(0);
                return true;
            }
        }

        return false;
    }

    public function getSongScore():Int {
        if (curSelected < 0 || curSelected >= songs.length) return 0;

        var song = songs[curSelected];
        if (song == null || song.difficulties == null || song.difficulties.length == 0) return 0;

        var saveData = FunkinSave.getSongHighscore(song.name, song.difficulties[0]);
        if (saveData == null) {
            songMiss.text = "MISSES: 0";
            songAcc.text = "ACC: 0%";
            return 0;
        }

        songMiss.text = "MISSES: " + saveData.misses;
        songAcc.text = "ACC: " + (Math.floor(saveData.accuracy * 10000) / 100) + "%";

        return saveData.score != null ? saveData.score : 0;
    }

    public function getSongState(id:Int):Int {
        var selected:Int = id;
        var result:Int = 0;

        if (!isSongUnlocked(selected))
            result = 0;
        else if (!isSongBeaten(selected))
            result = 1;
        else
            result = 2;

        return result;
    }

    public function updateSkipSong() {
        FlxTween.cancelTweensOf(skipSong);
        if (getSongState(curSelected) == 1){
            canSkip = true;
            FlxTween.tween(skipSong, {y: 10}, 0.5, {ease: FlxEase.expoOut});
        }
        else {
            canSkip = false;
            FlxTween.tween(skipSong, {y: -100}, 0.5, {ease: FlxEase.expoOut});
        }
    }

    public function skipCurrentSong() {
        if (!canSkip) return;

        var songData = songs[curSelected];
        var currentSongName:String = songData.name.toLowerCase();
        var clearedList:Array<String> = FlxG.save.data.clearedSongs;

        if (clearedList != null && !clearedList.contains(currentSongName)) {
            clearedList.push(currentSongName);
            FlxG.save.data.clearedSongs = clearedList;
            FlxG.save.flush();
        }

        FlxG.sound.play(Paths.sound("menu/confirm"), 0.8);

        // Save current selection before resetting state
        switch (v) {
            case 1: FlxG.save.data.lastSelectedSongV1 = curSelected;
            case 2: FlxG.save.data.lastSelectedSongV2 = curSelected;
            case 3: FlxG.save.data.lastSelectedSongV3 = curSelected;
        }
        FlxG.save.flush();

        // Reload the current state entirely using Codename Engine / HaxeFlixel's reset function
        FlxG.resetState();
    }
}

