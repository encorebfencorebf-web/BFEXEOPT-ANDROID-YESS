var activeEnemyIndex:Int = 0;

var iconBaseScaleX:Float = 1;
var iconBaseScaleY:Float = 1;

var iconTween:FlxTween = null;

// nama icon disimpan sekali di awal: [lawan 0, lawan 2]
var iconNames:Array<String> = ["", ""];

// ambil nama icon dari karakter pertama di strumline
function ambilIcon(memberIndex:Int):String {
    try {
        var line = strumLines.members[memberIndex];
        if (line != null && line.characters != null && line.characters.length > 0) {
            var c = line.characters[0];
            if (c != null) return c.getIcon();
        }
    } catch (e:Dynamic) {}
    return iconP2.curCharacter;
}

function postCreate() {
    iconBaseScaleX = iconP2.scale.x;
    iconBaseScaleY = iconP2.scale.y;

    iconNames[0] = ambilIcon(0);
    iconNames[1] = ambilIcon(2);
}

function switchEnemy(memberIndex:Int) {
    if (activeEnemyIndex == memberIndex) return;
    if (memberIndex < 0 || memberIndex >= strumLines.members.length) return;

    activeEnemyIndex = memberIndex;

    if (iconTween != null) iconTween.cancel();

    var namaBaru:String = (memberIndex == 2) ? iconNames[1] : iconNames[0];
    var sudahGanti:Bool = false;

    // satu tween: 0 -> 1 (mengecil), ganti icon di tengah, 1 -> 0 (membesar)
    iconTween = FlxTween.num(0, 1, 0.4, {ease: FlxEase.sineInOut}, function(v:Float) {
        var k:Float;
        if (v < 0.5) {
            k = 1 - (v * 2);          // 1 -> 0
        } else {
            if (!sudahGanti) {
                sudahGanti = true;
                iconP2.setIcon(namaBaru, false);
            }
            k = (v - 0.5) * 2;        // 0 -> 1
        }
        iconP2.scale.set(iconBaseScaleX * k, iconBaseScaleY * k);
    });

    iconTween.onComplete = function(t:FlxTween) {
        iconP2.scale.set(iconBaseScaleX, iconBaseScaleY);
    };
}

function stepHit(curStep:Int) {
    switch (curStep) {
        case 443, 890, 1585, 2401, 2913, 3201:
            switchEnemy(2);

        case 737, 1057, 1841, 2529, 3041, 3297:
            switchEnemy(0);
    }
}

function destroy() {
    if (iconTween != null) iconTween.cancel();
    iconTween = null;
}