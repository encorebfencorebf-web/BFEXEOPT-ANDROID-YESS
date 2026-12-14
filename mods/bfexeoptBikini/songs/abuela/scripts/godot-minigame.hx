// Saat lagu Abuela selesai: buka mini game Godot, lalu lanjutkan akhir lagu setelah kembali.
import funkin.backend.utils.GodotMiniGame;

// 0 = belum, 1 = Godot dipanggil, 2 = Godot berjalan (Codename kehilangan fokus), 3 = selesai
var godotState = 0;
var lastLogSec = -1;

function create() {
	GodotMiniGame.log("script Abuela dimuat (create)");
}

function postCreate() {
	GodotMiniGame.log("script Abuela postCreate");
	try {
		GodotMiniGame.log("panjang lagu: " + Std.int(inst.length / 1000) + " detik");
	} catch (e:Dynamic) {
		GodotMiniGame.log("panjang lagu tidak terbaca");
	}
}

function postUpdate(elapsed) {
	// catat posisi lagu tiap 10 detik; setelah detik ke-55 tiap 1 detik, supaya terlihat
	// kapan terakhir game masih hidup tepat sebelum keluar
	var pos = Std.int(Conductor.songPosition / 1000);
	var sec = Std.int(pos / 10) * 10;
	if (pos >= 55) sec = pos;
	if (sec != lastLogSec) {
		lastLogSec = sec;
		GodotMiniGame.log("lagu berjalan: " + pos + " detik");
	}
}

function destroy() {
	GodotMiniGame.log("PlayState ditutup normal (destroy)");
}

// true kalau engine memberi event yang bisa ditahan (event.cancel). Di engine versi lama
// onSongEnd dipanggil TANPA event, jadi akhir lagu tidak bisa ditahan.
var canHold = false;

function finishGodot() {
	if (godotState == 3) return;
	godotState = 3;
	if (!canHold) {
		GodotMiniGame.log("finishGodot: akhir lagu sudah berjalan sendiri, tidak perlu endSong()");
		return;
	}
	GodotMiniGame.log("finishGodot: lanjut endSong()");
	endSong();
}

// Tanda "?" membuat parameter event opsional, jadi fungsi tetap jalan
// baik engine memanggil dengan event maupun tanpa event.
function onSongEnd(?event) {
	GodotMiniGame.log("onSongEnd dipanggil, state=" + godotState + ", event=" + (event != null));

	// Sudah kembali dari Godot: biarkan lagu berakhir normal.
	if (godotState == 3) return;

	// Tahan akhir lagu yang normal (kalau engine mengizinkan).
	if (event != null) {
		canHold = true;
		event.cancel();
	}

	// Hindari memanggil Godot dua kali.
	if (godotState != 0) return;

	godotState = 1;
	if (!GodotMiniGame.launch()) {
		// Bukan Android atau gagal: lewati mini game dan akhiri lagu seperti biasa.
		finishGodot();
		return;
	}

	// Cadangan: kalau layar tidak pernah berpindah ke Godot, jangan biarkan lagu macet.
	if (canHold) {
		new FlxTimer().start(20, function(t) {
			if (godotState == 1) {
				GodotMiniGame.log("timer 20 detik: Godot tidak mengambil layar, lanjut");
				finishGodot();
			}
		});
	}
}

function onFocusLost() {
	GodotMiniGame.log("onFocusLost, state=" + godotState);
	if (godotState == 1) godotState = 2;
}

function onFocus() {
	GodotMiniGame.log("onFocus, state=" + godotState);
	// Kembali dari Godot: lanjutkan akhir lagu.
	if (godotState == 2) finishGodot();
}
