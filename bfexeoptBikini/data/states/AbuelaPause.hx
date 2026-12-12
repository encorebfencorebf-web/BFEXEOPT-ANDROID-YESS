import flixel.FlxG;
import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.util.FlxColor;
import funkin.options.keybinds.KeybindsOptions;
import funkin.options.OptionsMenu;
import funkin.menus.FreeplayState;
import funkin.menus.StoryMenuState;

var pauseCam:FlxCamera;
var canUse:Bool = true;

var menuOptions:Array<String> = [
    "resume",
    "restart",
    "controls",
    "options",
    "pokemon",
    "exit"
];

var buttons:Array<FlxSprite> = [];
var labels:Array<FlxSprite> = [];
var icons:Array<FlxSprite> = [];

var selectedRow:Int = 0;
var selectedColumn:Int = 0;
var lastIndex:Int = -1;
var scale:Float = FlxG.height / 192;
var bounceTime:Float = 0;

// Path gambar tombol disimpan sekali saja
var imgButton:String;
var imgSelected:String;

// Sprite pixel art: tanpa antialiasing, tidak perlu di-update tiap frame
function pixelSprite(x:Float, y:Float, path:String):FlxSprite {
    var s = new FlxSprite(x, y);
    s.loadGraphic(Paths.image(path));
    s.antialiasing = false;
    s.pixelPerfectRender = true;
    s.active = false;
    return s;
}

function create(event) {
    event.cancel();
    event.music = "pause_abuela";
    canUse = true;

    imgButton = "menus/pause/abuela/button";
    imgSelected = "menus/pause/abuela/selected_button";

    camera = pauseCam = new FlxCamera();
    pauseCam.bgColor = FlxColor.TRANSPARENT;
    pauseCam.antialiasing = false;
    FlxG.cameras.add(pauseCam, false);
    cameras = [pauseCam];
    pauseCam.zoom = scale;
    pauseCam.scroll.set(171 - (FlxG.width / 2), 96 - (FlxG.height / 2));

    add(pixelSprite(0, 0, "menus/pause/abuela/pause_bg"));

    var buttonStartX:Float = 6;
    var buttonStartY:Float = 24;
    var columnSpacing:Float = 119;
    var rowSpacing:Float = 48;

    for (i in 0...menuOptions.length) {
        var column:Int = Std.int(i / 3);
        var row:Int = i % 3;
        var buttonX:Float = buttonStartX + column * columnSpacing;
        var buttonY:Float = buttonStartY + row * rowSpacing;

        var button = pixelSprite(buttonX, buttonY, imgButton);
        add(button);
        buttons.push(button);

        var icon = pixelSprite(buttonX + 7, buttonY + 6, "menus/pause/abuela/icons/" + menuOptions[i]);
        add(icon);
        icons.push(icon);

        var label = pixelSprite(buttonX + 45, buttonY + 17, "menus/pause/abuela/text/" + menuOptions[i]);
        add(label);
        labels.push(label);
    }

    pauseCam.y = FlxG.height;
    FlxTween.tween(pauseCam, {y: 0}, 0.5, {ease: FlxEase.quartOut});
    FlxG.sound.play(Paths.sound("menu/abuela/open"), 0.5);

    updateSelection();
    addDPad("FULL");
    addButton("A_B");  // A = pilih, B = tutup pause
    addDPadCamera();
    addButtonCamera();
}

// Ringan: hanya tombol lama & tombol baru yang diganti gambarnya,
// bukan keenam tombol setiap kali pindah pilihan
function updateSelection() {
    bounceTime = 0;
    var index:Int = selectedColumn * 3 + selectedRow;

    if (lastIndex >= 0 && lastIndex != index) {
        buttons[lastIndex].loadGraphic(Paths.image(imgButton));
        icons[lastIndex].y = 24 + (lastIndex % 3) * 48 + 6;
    }

    buttons[index].loadGraphic(Paths.image(imgSelected));
    lastIndex = index;
}

function update(elapsed:Float) {
    var moved:Bool = false;

    if (canUse) {
        if (controls.LEFT_P && selectedColumn != 0) {
            selectedColumn = 0;
            moved = true;
        } else if (controls.RIGHT_P && selectedColumn != 1) {
            selectedColumn = 1;
            moved = true;
        }

        if (controls.UP_P && selectedRow > 0) {
            selectedRow--;
            moved = true;
        } else if (controls.DOWN_P && selectedRow < 2) {
            selectedRow++;
            moved = true;
        }

        if (moved) {
            FlxG.sound.play(Paths.sound("menu/abuela/scroll"), 0.5);
            updateSelection();
        }
    }

    bounceTime += elapsed * 5;

    var baseIconY:Float = 24 + selectedRow * 48 + 6;
    var jumpOffset:Float = -Math.abs(Math.sin(bounceTime)) * 2;
    icons[lastIndex].y = Math.round(baseIconY + jumpOffset);

    if (canUse) {
        if (controls.ACCEPT)
            selectCustomOption();
        else if (controls.BACK_P)
            close();
    }
}

function selectCustomOption() {
    var index:Int = selectedColumn * 3 + selectedRow;

    switch (index) {
        case 0:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/cancel"), 0.5);
            FlxTween.cancelTweensOf(pauseCam);
            FlxTween.tween(pauseCam, {y: FlxG.height}, 0.5, {
                ease: FlxEase.quartIn,
                onComplete: function(_) {
                    close();
                }
            });

        case 1:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                FlxG.switchState(new PlayState());
            });

        case 2:
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                openSubState(new KeybindsOptions());
            });

        case 3:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/accept"), 0.5);
            new FlxTimer().start(0.7, function(_) {
                FlxG.switchState(new OptionsMenu(function(_) {
                    FlxG.switchState(new PlayState());
                }));
            });

        case 4:
            FlxG.sound.play(Paths.sound("menu/abuela/deny"), 0.5);

        case 5:
            canUse = false;
            FlxG.sound.play(Paths.sound("menu/abuela/save"), 0.5);
            new FlxTimer().start(1, function(_) {
                FlxG.game._requestedState = new ModState("VersionHandler");
            });
    }
}

function destroy() {
    buttons = [];
    labels = [];
    icons = [];
    if (pauseCam != null && FlxG.cameras.list.contains(pauseCam))
        FlxG.cameras.remove(pauseCam, true);
}
