// ===== PENGATURAN =====
var imageNames:Array<String> = ["BFEXEOPT1", "BFEXEOPT2"]; // daftar sprite, dipilih acak
var spriteScale:Float = 0.45;
var posX:Float = -50;          // posisi X akhir
var posY:Float = 500;         // posisi Y akhir
var startDelay:Float = 3;

var enterDistance:Float = 300; // jarak muncul dari bawah
var enterTime:Float = 1;       // durasi muncul

var spinTime:Float = 9.2;      // durasi spin
var stayTime:Float = 5;        // diam setelah spin, sebelum menghilang

var waveHeight:Float = 5;      // tinggi gelombang (pixel)
var waveTime:Float = 1.6;      // durasi satu gelombang penuh (naik + turun)

var exitDistance:Float = 400;  // jarak turun saat menghilang
var exitTime:Float = 2;        // durasi menghilang
// =====================

var sprite:FlxSprite = null;
var waveTween:FlxTween = null;
var baseOffsetY:Float = 0;

function postCreate() {
    // pilih acak: BFEXEOPT1 atau BFEXEOPT2
    var imageName:String = imageNames[FlxG.random.int(0, imageNames.length - 1)];

    sprite = new FlxSprite();
    sprite.loadGraphic(Paths.image(imageName));
    sprite.antialiasing = false;
    sprite.cameras = [camHUD];
    sprite.scale.set(spriteScale, spriteScale);
    sprite.updateHitbox();
    sprite.x = posX;
    sprite.y = posY + enterDistance;
    sprite.alpha = 0;
    baseOffsetY = sprite.offset.y;
    add(sprite);
}

function onSongStart() {
    new FlxTimer().start(startDelay, function(t) {
        enter();
    });
}

function startWave() {
    if (sprite == null) return;
    // gelombang sinus, jalan terus (LOOPING = 2), tanpa update()
    waveTween = FlxTween.num(0, Math.PI * 2, waveTime, {
        type: 2
    }, function(v:Float) {
        if (sprite != null)
            sprite.offset.y = baseOffsetY - Math.sin(v) * waveHeight;
    });
}

function enter() {
    if (sprite == null) return;
    startWave(); // gelombang mulai sejak muncul
    FlxTween.tween(sprite, {y: posY, alpha: 1}, enterTime, {
        ease: FlxEase.quadOut,
        onComplete: function(tw) {
            spin();
        }
    });
}

function spin() {
    if (sprite == null) return;

    FlxTween.num(0, Math.PI, spinTime, {
        ease: FlxEase.sineInOut,
        onComplete: function(tw) {
            if (sprite == null) return;
            sprite.scale.x = spriteScale; // pastikan kembali menghadap depan
            new FlxTimer().start(stayTime, function(t) {
                slideOut();
            });
        }
    }, function(v:Float) {
        if (sprite != null)
            sprite.scale.x = spriteScale * Math.abs(Math.cos(v));
    });
}

function slideOut() {
    if (sprite == null) return;
    FlxTween.tween(sprite, {y: posY + exitDistance, alpha: 0}, exitTime, {
        ease: FlxEase.quadIn,
        onComplete: function(tw) {
            if (waveTween != null) {
                waveTween.cancel();
                waveTween = null;
            }
            if (sprite == null) return;
            remove(sprite);
            sprite.destroy();
            sprite = null;
        }
    });
}