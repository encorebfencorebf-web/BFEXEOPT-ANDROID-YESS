// helper script for creating and managing basic FlxVideoSprites

/*
var videoHandler:Script = importScript('data/scripts/VideoSpriteHandler');
var exampleVideo:FlxVideoSprite = videoHandler.call("createVideo", ["exampleVideoFileName", ["example", "options"] ]);

Opsi: notPerfectAutoSize, noAutoSize, audio, persist, loop, noQuickStart
*/
import funkin.backend.scripting.Script;
import hxvlc.flixel.FlxVideoSprite;

var videos:Array<FlxVideoSprite> = [];
var videoInfos:Array<Dynamic> = [];   // status tiap video (bendera, timer, dll)

var isPlayState:Bool = this is PlayState;

function isVideoPlaying(v:FlxVideoSprite):Bool {
	var p:Bool = false;
	try { p = v.bitmap.isPlaying; } catch (e:Dynamic) {}
	return p;
}

function getVideoPos(v:FlxVideoSprite):Float {
	var p:Float = -1;
	try { p = v.bitmap.position; } catch (e:Dynamic) {}
	return p;
}

function createVideo(name:String, o:Array<String>) {
	var notPerfect:Bool = o.contains('notPerfectAutoSize');
	var noAuto:Bool = o.contains('noAutoSize');
	var hasAudio:Bool = o.contains('audio');
	var persist:Bool = o.contains('persist');
	var loop:Bool = o.contains('loop');
	var quickStart:Bool = !o.contains('noQuickStart');

	var video:FlxVideoSprite = new FlxVideoSprite(0, 0);
	video.antialiasing = true;
	if (isPlayState) video.cameras = [camHUD];

	// PERBAIKAN: video disembunyikan sampai benar-benar diputar,
	// supaya frame pertama (saat di-pause) tidak menutupi stage.
	video.visible = false;

	var info:Dynamic = {
		video: video,
		persist: persist,
		loop: loop,
		quickStart: quickStart,
		notPerfect: notPerfect,
		noAuto: noAuto,
		hasAudio: hasAudio,
		ended: false,      // dinaikkan oleh event, diproses di update() (thread utama)
		failed: false,
		layout: false,
		hasPlayed: false,
		wasPlaying: false,
		age: 0.0,
		stall: 0.0,
		lastPos: -1.0
	};

	// Event video bisa datang dari thread lain: hanya naikkan bendera di sini,
	// jangan menyentuh/menghancurkan sprite langsung.
	video.bitmap.onFormatSetup.add(function():Void {
		info.layout = true;
	});

	video.bitmap.onEndReached.add(function():Void {
		info.ended = true;
	});

	video.bitmap.onEncounteredError.add(function(msg:String):Void {
		trace("VIDEO ERROR (" + name + "): " + msg);
		info.failed = true;
		info.ended = true;
	});

	var ok:Bool = video.load(Paths.video(name), loop ? ["input-repeat=65535"] : null);

	if (!ok) {
		trace("VIDEO gagal dimuat: " + name);
		info.failed = true;
		info.ended = true;
	} else if (quickStart) { // disable if you're not starting the video as soon as you add() it to PlayState.
		video.play();
		video.pause();
	}

	videos.push(video);
	videoInfos.push(info);

	return video;
}

function applyLayout(info:Dynamic) {
	var video:FlxVideoSprite = info.video;
	if (video == null || video.bitmap == null) return;
	var bd = video.bitmap.bitmapData;
	if (bd == null) return;

	if (info.notPerfect) {
		video.setGraphicSize(FlxG.width, FlxG.height);
		video.updateHitbox();
		video.screenCenter();
	} else if (!info.noAuto) {
		var scale:Float = Math.min(FlxG.width / bd.width, FlxG.height / bd.height);
		video.setGraphicSize(bd.width * scale, bd.height * scale);
		video.updateHitbox();
		video.screenCenter();
	}
	video.bitmap.mute = !info.hasAudio;
}

function disposeVideo(info:Dynamic) {
	var v:FlxVideoSprite = info.video;
	videos.remove(v);
	videoInfos.remove(info);
	if (v == null) return;
	try { v.stop(); } catch (e:Dynamic) {}
	if (members.indexOf(v) >= 0) remove(v);
	v.destroy();
}

function onGamePause() {
	// PERBAIKAN: ingat video mana yang sedang jalan, hanya itu yang nanti dilanjutkan
	for (info in videoInfos) {
		var playing:Bool = isVideoPlaying(info.video);
		info.wasPlaying = playing;
		if (playing) info.video.pause();
	}
}

function onSubstateClose() {
	if (!isPlayState || !paused) return;
	// PERBAIKAN: dulu SEMUA video di-resume, termasuk yang belum pernah dimulai
	// (itu yang bikin video tiba-tiba jalan setelah pause/resume).
	for (info in videoInfos) {
		if (info.wasPlaying && members.indexOf(info.video) >= 0) info.video.resume();
		info.wasPlaying = false;
	}
}

function onFocus() {
	if (!FlxG.autoPause) return;
	var pausedNow:Bool = isPlayState && paused;
	for (info in videoInfos) {
		if ((pausedNow || members.indexOf(info.video) < 0) && isVideoPlaying(info.video))
			info.video.pause();
	}
}

var lastSpeed:Float = 1;

function update(elapsed:Float) {
	// sinkron kecepatan video dengan timeScale (probably just avoid exiting super speed during a video.)
	if (lastSpeed != FlxG.timeScale) {
		lastSpeed = FlxG.timeScale;
		for (v in videos) {
			if (v != null && v.bitmap != null) v.bitmap.rate = FlxG.timeScale;
		}
	}

	var i:Int = videoInfos.length - 1;
	while (i >= 0) {
		var info:Dynamic = videoInfos[i];
		i--;

		var v:FlxVideoSprite = info.video;
		if (v == null) continue;

		info.age += elapsed;

		if (info.layout) {
			info.layout = false;
			applyLayout(info);
		}

		var playing:Bool = isVideoPlaying(v);

		// Tampilkan video begitu mulai diputar (abaikan 0.5 detik pertama karena play()+pause() bawaan quickStart)
		if (playing && !info.hasPlayed && !(info.quickStart && info.age < 0.5)) {
			info.hasPlayed = true;
			v.visible = true;
		}

		// Deteksi freeze: video sedang main tapi posisi tidak bergerak (termasuk macet di akhir)
		if (playing && info.hasPlayed && !info.loop && !info.ended) {
			var pos:Float = getVideoPos(v);
			if (pos > 0 && pos == info.lastPos) {
				info.stall += elapsed;
				var limit:Float = (pos >= 0.97) ? 1 : 4;
				if (info.stall >= limit) {
					trace("VIDEO macet di posisi " + pos + ", dianggap selesai");
					info.ended = true;
				}
			} else {
				info.stall = 0;
				info.lastPos = pos;
			}
		}

		if (info.ended) {
			if (info.failed || !info.persist) {
				disposeVideo(info);
			} else {
				info.ended = false; // video persist: biarkan di frame terakhir
			}
		}
	}
}

function destroy() {
	var i:Int = videoInfos.length - 1;
	while (i >= 0) {
		var v:FlxVideoSprite = videoInfos[i].video;
		if (v != null) {
			try { v.stop(); } catch (e:Dynamic) {}
		}
		i--;
	}
	videos = [];
	videoInfos = [];
}
