import funkin.backend.week.Week;
import flixel.util.FlxColor;
import flixel.FlxG;
import flixel.FlxSprite;

var bgSprite:FlxSprite;
var curSelected:Int = 0;
var coversArray:Array<FlxSprite> = [];
var versionPaths:Array<String> = ["v1", "v2", "v3"];
var coverSpacing:Float = 280;
var baseScale:Float = 2.25; // 0.9 x 2.5 (v1-v3 40%)
var selectedScale:Float = 2.375; // 0.95 x 2.5
var isV2Unlocked:Bool = true;
var keluar:Bool = false;

function create() {
    // V2 terbuka kalau cerita sudah sampai sana ATAU kode rahasia sudah dimasukkan
    isV2Unlocked = FlxG.save.data.unlockedV2 == true || FlxG.save.data.allSongsUnlocked == true;

    // Mouse / sentuhan dimatikan, hanya tombol yang dipakai
    FlxG.mouse.visible = false;

    bgSprite = new FlxSprite(0, 0).loadGraphic(Paths.image("states/vselection/bg"));
    bgSprite.scale.set(1.75, 1.75); // 0.7 x 2.5 (bg 40%)
    bgSprite.updateHitbox();
    bgSprite.screenCenter();
    bgSprite.active = false;
    add(bgSprite);

    var totalGroupWidth:Float = (versionPaths.length - 1) * coverSpacing;
    var startX:Float = (FlxG.width / 2) - (totalGroupWidth / 2);

    for (i in 0...versionPaths.length) {
        var cover:FlxSprite = new FlxSprite();
        cover.loadGraphic(Paths.image('states/vselection/' + versionPaths[i]));

        // RINGAN: dulu dibuat bitmap hitam baru seukuran cover (boros memori).
        // Sekarang gambar yang sama cukup diwarnai hitam = siluet.
        if (i == 1 && !isV2Unlocked)
            cover.color = FlxColor.BLACK;

        cover.antialiasing = true;
        cover.scale.set(baseScale, baseScale);
        cover.updateHitbox();

        var currentItemCenter:Float = startX + (i * coverSpacing);
        cover.x = currentItemCenter - (cover.width / 2);
        cover.y = (FlxG.height / 2) - (cover.height / 2);

        add(cover);
        coversArray.push(cover);
    }

    changeSelection(0, false);

    addDPad("FULL");
    addButton("A_B");
    addDPadCamera();
    addButtonCamera();
}

function update(elapsed:Float) {
    if (keluar) return;

    // Hanya controls.*: sudah termasuk panah/Enter/Esc di keyboard + tombol di layar.
    // Dulu FlxG.keys juga dicek -> satu tekan panah bergeser 2x.
    if (controls.BACK) {
        keluar = true;
        FlxG.switchState(new ModState("BHTitleState"));
        return;
    }

    if (controls.LEFT_P) changeSelection(-1, true);
    if (controls.RIGHT_P) changeSelection(1, true);

    if (controls.ACCEPT) selectVersion(curSelected);

    var lerp:Float = Math.min(elapsed * 8, 1);

    for (i in 0...coversArray.length) {
        var spr = coversArray[i];
        var dipilih:Bool = i == curSelected;
        var targetScale:Float = dipilih ? selectedScale : baseScale;
        var targetAlpha:Float = dipilih ? 1.0 : 0.6;

        if (i == 1 && !isV2Unlocked) {
            targetScale = baseScale;
            targetAlpha = 1;
        }

        spr.scale.x += (targetScale - spr.scale.x) * lerp;
        spr.scale.y += (targetScale - spr.scale.y) * lerp;
        spr.alpha += (targetAlpha - spr.alpha) * lerp;
    }

    if (FlxG.keys.pressed.V && FlxG.keys.justPressed.FOUR) {
        keluar = true;
        PlayState.loadWeek(Week.loadWeek('v4', false), "hard");
        FlxG.switchState(new PlayState());
    }
}

function changeSelection(change:Int = 0, playSound:Bool = true) {
    curSelected += change;

    if (curSelected < 0) curSelected = coversArray.length - 1;
    if (curSelected >= coversArray.length) curSelected = 0;

    if (playSound && change != 0) FlxG.sound.play(Paths.sound("menu/scroll"), 0.6);
}

function selectVersion(index:Int) {
    if (index == 1 && !isV2Unlocked) {
        // beri tanda kalau masih terkunci
        FlxG.sound.play(Paths.sound("block"), 0.7);
        FlxG.camera.shake(0.005, 0.1);
        return;
    }

    keluar = true;
    FlxG.save.data.selectedVersion = index;
    FlxG.save.flush();

    FlxG.switchState(new ModState("VersionHandler"));
}
