import flixel.FlxG;
import flixel.FlxSprite;

var done:Bool = false;

function create() {
    // 1x1 lalu diperbesar, jauh lebih hemat memori daripada 1280x720
    var bg:FlxSprite = new FlxSprite().makeGraphic(1, 1, 0xFF000000);
    bg.scale.set(FlxG.width, FlxG.height);
    bg.updateHitbox();
    add(bg);
}

function update(elapsed:Float) {
    if (done) return;
    done = true;

    var target:String = switch (FlxG.save.data.selectedVersion) {
        case 0: "FreeplayV1";
        case 1: "FreeplayV2";
        case 2: "FreeplayV3";
        case 3: "ShopState";
        default: "BHTitleState";
    };

    FlxG.switchState(new ModState(target));
}