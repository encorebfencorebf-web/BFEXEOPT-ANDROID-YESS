// Versi ringan + frame skip

var strums:Array<Dynamic> = [];
var baseYs:Array<Float> = [];
var phases:Array<Float> = [];
var waveApplied:Bool = false;
var waveTime:Float = 0;
var waveStrength:Float = 0;
var waveSpeed:Float = 2.0;
var needReset:Bool = false;

var skipFrames:Int = 2;   // 1 = tiap frame, 2 = tiap 2 frame, 3 = tiap 3 frame
var frameCount:Int = 0;

function postCreate() {
    for (a in 0...strumLines.length) {
        var line = strumLines.members[a];
        var baseY = line.members[0].y;
        for (b in 0...line.length) {
            strums.push(line.members[b]);
            baseYs.push(baseY);
            phases.push(b);
        }
    }
}

function stepHit(curStep:Int) {
    if (curStep == 959) {
        waveApplied = true;
        waveSpeed = 2.0;
    } else if (curStep == 1087) {
        waveSpeed = 6.0;
    } else if (curStep == 1215) {
        waveApplied = false;
    }
}

function update(elapsed:Float) {
    // Idle: tidak ada kerja
    if (!waveApplied && waveStrength <= 0) {
        if (needReset) {
            for (i in 0...strums.length) strums[i].y = baseYs[i];
            needReset = false;
        }
        return;
    }

    // Waktu & strength tetap jalan tiap frame supaya animasi tidak melambat
    waveTime += elapsed;
    if (waveApplied)
        waveStrength = Math.min(1, waveStrength + elapsed * 2.5);
    else
        waveStrength = Math.max(0, waveStrength - elapsed * 2.5);

    needReset = true;

    // Lewati frame sesuai skipFrames
    frameCount++;
    if (frameCount < skipFrames) return;
    frameCount = 0;

    var t = waveTime * waveSpeed;
    var amp = 20 * waveStrength;

    for (i in 0...strums.length)
        strums[i].y = baseYs[i] + Math.sin(t + phases[i]) * amp;
}