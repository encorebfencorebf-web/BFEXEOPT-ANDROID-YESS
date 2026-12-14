import haxe.Timer;
import openfl.Lib;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;
import mobile.backend.MobileUtil;

/**
 * Layar "Menyiapkan file..." yang muncul hanya saat pertama kali game dibuka
 * (atau setelah MODS_REV diubah). Mengekstrak mods sedikit demi sedikit per frame,
 * jadi layar tidak membeku. Setelah selesai memanggil onDone (membuat game).
 */
class ModsLoadingScreen extends Sprite {
	var onDone:Void->Void;
	var total:Int = 0;
	var index:Int = 0;
	var started:Bool = false;

	var bg:Sprite;
	var bar:Sprite;
	var title:TextField;
	var info:TextField;
	var w:Float;
	var h:Float;

	public function new(onDone:Void->Void) {
		super();
		this.onDone = onDone;

		var st = Lib.current.stage;
		w = st.stageWidth;
		h = st.stageHeight;
		if (w <= 0) w = 1280;
		if (h <= 0) h = 720;

		bg = new Sprite();
		bg.graphics.beginFill(0x000000);
		bg.graphics.drawRect(0, 0, w, h);
		bg.graphics.endFill();
		addChild(bg);

		title = makeText(Math.max(20, h * 0.06), 0xFFFFFF);
		title.text = "Menyiapkan file...";
		title.y = h * 0.36;
		addChild(title);

		info = makeText(Math.max(14, h * 0.04), 0xBBBBBB);
		info.text = "Hanya sekali saat pertama kali dibuka. Jangan tutup game.";
		info.y = h * 0.62;
		addChild(info);

		bar = new Sprite();
		addChild(bar);
		drawBar(0);

		addEventListener(Event.ENTER_FRAME, onFrame);
	}

	function makeText(size:Float, color:Int):TextField {
		var t = new TextField();
		t.defaultTextFormat = new TextFormat("_sans", Std.int(size), color, true, null, null, null, null, TextFormatAlign.CENTER);
		t.selectable = false;
		t.mouseEnabled = false;
		t.width = w;
		t.height = size * 1.6;
		return t;
	}

	function drawBar(p:Float) {
		var bw = w * 0.7;
		var bh = Math.max(10, h * 0.03);
		var bx = (w - bw) / 2;
		var by = h * 0.5;
		bar.graphics.clear();
		bar.graphics.beginFill(0x333333);
		bar.graphics.drawRect(bx, by, bw, bh);
		bar.graphics.endFill();
		bar.graphics.beginFill(0xFFFFFF);
		bar.graphics.drawRect(bx, by, bw * p, bh);
		bar.graphics.endFill();
	}

	function onFrame(_:Event) {
		if (!started) {
			// frame pertama hanya menampilkan layar; pekerjaan mulai di frame berikutnya
			started = true;
			total = MobileUtil.modsExtractBegin();
			return;
		}

		var t0 = Timer.stamp();
		while (index < total && Timer.stamp() - t0 < 0.03) {
			MobileUtil.modsExtractStep(index);
			index++;
		}

		var p:Float = total > 0 ? index / total : 1;
		drawBar(p);
		title.text = "Menyiapkan file... " + Std.int(p * 100) + "%";

		if (index >= total) {
			removeEventListener(Event.ENTER_FRAME, onFrame);
			MobileUtil.modsExtractEnd();
			if (parent != null) parent.removeChild(this);
			if (onDone != null) onDone();
		}
	}
}
