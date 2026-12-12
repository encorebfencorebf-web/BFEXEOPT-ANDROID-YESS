// ===== CLONE DAD (versi ringan) =====
// Efek sama seperti aslinya: 9 clone dad muncul bertahap lalu menyebar, plus 1 clone bf.
// Yang dihemat:
// - Clone yang belum waktunya muncul TIDAK di-update, TIDAK digambar, dan TIDAK di-sync
//   (versi lama mengurus 10 karakter penuh sejak detik pertama, walau alpha 0).
// - Sync animasi hanya bekerja kalau animasi/frame-nya memang berubah.
// - 9 variabel clone diganti satu array, jadi kodenya pendek.
// - blackOverlay memakai gambar 1x1 yang di-scale, bukan gambar 1280x720.

// Urutan clone: step muncul dan posisi tujuan (selisih x dari dad).
var CLONE_STEPS:Array<Int> = [128, 316, 608, 704, 800, 928, 1056, 1072, 1088];
var CLONE_OFFSETS:Array<Float> = [-300, 100, -500, -700, 200, -900, -400, -600, -800];

var dadClones:Array<Dynamic> = [];
var cloneTargets:Array<Float> = [];
var spawnedClones:Array<Dynamic> = [];

var boyfriendClone:Character = null;
var boyfriendCloneTargetX:Float = 0;
var bfCloneSpawned:Bool = false;

function create() {
    camGame.pixelPerfectRender = true;

    pixelScript = scripts.getByName("pixel.hx");
    if (pixelScript == null) return;

    pixelScript.set("enablePixelUI", false);
    pixelScript.set("enableCameraHacks", false);
    pixelScript.set("enablePauseMenu", false);
    pixelScript.set("pixelNotesForDad", false);
}

// Buat clone, tersembunyi dan tidak aktif sampai waktunya muncul.
function makeDadClone(index:Int) {
    var clone = new Character(dad.x, dad.y + 130, dad.curCharacter);
    clone.scale.set(1, 1);
    // sama seperti skrip asli: hanya 2 clone pertama yang di-updateHitbox
    if (index < 2) clone.updateHitbox();

    clone.alpha = 0;
    clone.visible = false;
    clone.active = false;

    cloneTargets.push(dad.x + CLONE_OFFSETS[index]);

    // urutan gambar sama persis dengan skrip asli
    if (index < 2) {
        insert(members.indexOf(dad), clone);
    } else {
        insert(members.indexOf(dadClones[index - 1]), clone);
    }

    dadClones.push(clone);
}

function postCreate() {
    for (i in 0...CLONE_STEPS.length) {
        makeDadClone(i);
    }

    boyfriendClone = new Character(boyfriend.x + 30, boyfriend.y + 80, boyfriend.curCharacter);
    boyfriendClone.scale.set(1, 1);
    boyfriendClone.updateHitbox();
    boyfriendClone.alpha = 0;
    boyfriendClone.visible = false;
    boyfriendClone.active = false;
    boyfriendClone.flipX = false;

    boyfriendCloneTargetX = boyfriend.x + 150;

    insert(members.indexOf(boyfriend), boyfriendClone);

    blackOverlay = new FlxSprite();
    blackOverlay.makeGraphic(1, 1, FlxColor.BLACK);
    blackOverlay.origin.set(0, 0);
    blackOverlay.scale.set(FlxG.width, FlxG.height);
    blackOverlay.scrollFactor.set(0, 0);
    blackOverlay.alpha = 1;
    blackOverlay.cameras = [camHUD];
    add(blackOverlay);
}

function update(elapsed:Float) {
    // hanya clone yang sudah muncul
    var anim = dad.animation.curAnim;
    if (anim != null) {
        var animName:String = anim.name;
        var frame:Int = anim.curFrame;

        for (clone in spawnedClones) {
            syncClone(clone, animName, frame);
        }
    }

    if (bfCloneSpawned) syncboyfriendClone(boyfriendClone);
}

function syncClone(clone:Character, animName:String, frame:Int) {
    var cur = clone.animation.curAnim;

    if (cur == null || cur.name != animName) {
        clone.animation.play(animName, true);
        cur = clone.animation.curAnim;
    }

    if (cur != null && cur.curFrame != frame) {
        cur.curFrame = frame;
    }
}

function syncboyfriendClone(clone:Character) {
    var anim = boyfriend.animation.curAnim;
    if (anim == null) return;

    var animName = anim.name;

    switch (animName) {
        case "singLEFT":
            animName = "singRIGHT";
        case "singRIGHT":
            animName = "singLEFT";
    }

    var cur = clone.animation.curAnim;

    if (cur == null || cur.name != animName) {
        clone.animation.play(animName, true);
        cur = clone.animation.curAnim;
    }

    if (cur != null && cur.curFrame != anim.curFrame) {
        cur.curFrame = anim.curFrame;
    }
}

// Munculkan clone ke-index: aktifkan, lalu geser + fade in seperti aslinya.
function spawnDadClone(index:Int) {
    var clone = dadClones[index];

    clone.x = dad.x;
    clone.alpha = 0;
    clone.visible = true;
    clone.active = true;
    spawnedClones.push(clone);

    FlxTween.tween(clone, { x: cloneTargets[index], alpha: 1 }, 0.6, { ease: FlxEase.cubeOut });
}

function stepHit(curStep:Int) {
    for (i in 0...CLONE_STEPS.length) {
        if (curStep == CLONE_STEPS[i]) spawnDadClone(i);
    }

    switch (curStep) {
        case 1:
            FlxTween.tween(blackOverlay, { alpha: 0 }, 0.5, {
                onComplete: function(twn:FlxTween) {
                    remove(blackOverlay);
                    blackOverlay.destroy();
                }
            });

        case 1112:
            boyfriendClone.x = boyfriend.x;
            boyfriendClone.alpha = 0;
            boyfriendClone.visible = true;
            boyfriendClone.active = true;
            bfCloneSpawned = true;
            FlxTween.tween(
                boyfriendClone,
                { x: boyfriendCloneTargetX, alpha: 1 },
                0.6,
                { ease: FlxEase.cubeOut }
            );

        case 788:
            indexano.scale.set(1, 1);
            indexano.visible = true;
            indexano.alpha = 1;

            FlxTween.tween(indexano.scale, { x: 4.2, y: 4.2 }, 0.15, {
                ease: FlxEase.quadOut,
                onComplete: function(twn) {
                    FlxTween.tween(indexano.scale, { x: 4, y: 4 }, 0.15, { ease: FlxEase.quadIn });
                }
            });

        case 799:
            FlxTween.tween(indexano.scale, { x: 1, y: 1 }, 0.3, { ease: FlxEase.quadOut });
            FlxTween.tween(indexano, { alpha: 0 }, 0.3, {
                ease: FlxEase.quadOut,
                onComplete: function(twn) {
                    indexano.visible = false;
                }
            });
    }
}

function onStrumCreation(event) {
    if (event.player == 1) return;

    event.cancel();

    var strum = event.strum;
    strum.loadGraphic(Paths.image('stages/fatal/ui/arrows-pixels'), true, 17, 17);
    strum.animation.add("static", [event.strumID]);
    strum.animation.add("pressed", [4 + event.strumID, 8 + event.strumID], 12, false);
    strum.animation.add("confirm", [12 + event.strumID, 16 + event.strumID], 24, false);

    strum.scale.set(daPixelZoom, daPixelZoom);
    strum.updateHitbox();
}

function onNoteCreation(event) {
    if (event.note.strumLine) return;

    event.cancel();

    var note = event.note;
    if (event.note.isSustainNote) {
        note.loadGraphic(Paths.image('stages/fatal/ui/arrowEnds'), true, 7, 6);
        note.animation.add("hold", [event.strumID]);
        note.animation.add("holdend", [4 + event.strumID]);
    } else {
        note.loadGraphic(Paths.image('stages/fatal/ui/arrows-pixels'), true, 17, 17);
        note.animation.add("scroll", [4 + event.strumID]);
    }
    note.scale.set(daPixelZoom, daPixelZoom);
    note.updateHitbox();
}
