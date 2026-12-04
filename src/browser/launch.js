import { chromium } from "playwright";
import { LANGUAGE, WINDOW } from "../config/defaults.js";

// Con varias ventanas en una sola máquina, Chromium puede congelar las que quedan tapadas u ocultas.
const KEEP_ALIVE_FLAGS = [
	"--disable-renderer-backgrounding",
	"--disable-background-timer-throttling",
	"--disable-backgrounding-occluded-windows",
];

// Opcional (BOT_CHROMIUM_ARGS): banderas extra para Chromium, como arreglo JSON. Por ejemplo, en el
// ensayo del respaldo: '["--host-resolver-rules=MAP prueba-*.amigosxeldomino.com 104.21.48.41"]'
// mientras el DNS del proveedor de internet todavía no ve el cambio de nameservers.
const EXTRA_FLAGS = (() => {
	try {
		const extra = JSON.parse(process.env.BOT_CHROMIUM_ARGS ?? "[]");
		return Array.isArray(extra) ? extra.map(String) : [];
	} catch {
		return [];
	}
})();

const FALLBACK_SCREEN = { width: 1440, height: 900 };
let screenSize = null; // se mide con la primera ventana visible

/** Reparte las ventanas por la pantalla: juntas si caben, solapadas (pero del mismo tamaño) si no. */
function placement(index, total) {
	const cols = total <= 4 ? 2 : 4;
	const rows = Math.ceil(total / cols);
	const screen = screenSize ?? FALLBACK_SCREEN;
	const spanX = Math.max(0, screen.width - WINDOW.width);
	const spanY = Math.max(0, screen.height - WINDOW.height);
	const col = index % cols;
	const row = Math.floor(index / cols);
	return {
		x: cols > 1 ? Math.round(Math.min(col * WINDOW.width, (col * spanX) / (cols - 1))) : 0,
		y: rows > 1 ? Math.round(Math.min(row * WINDOW.height, (row * spanY) / (rows - 1))) : 0,
	};
}

/** Opcional (BOT_ESPEJO_URL): envía lo que ve el jugador 1, cuadro por cuadro, para grabar demostraciones. */
async function espejar(context, page, url) {
	const cdp = await context.newCDPSession(page);
	cdp.on("Page.screencastFrame", ({ data, sessionId }) => {
		fetch(url, { method: "POST", body: Buffer.from(data, "base64") }).catch(() => {});
		cdp.send("Page.screencastFrameAck", { sessionId }).catch(() => {});
	});
	await cdp.send("Page.startScreencast", { format: "jpeg", quality: 85, maxWidth: 1200, maxHeight: 900 });
}

/**
 * Un Chromium propio por jugador: cookies, localStorage y sessionStorage totalmente
 * independientes, y si uno se cae los demás siguen jugando.
 */
export async function launchPlayerBrowser(index, { total = 4, headless = false } = {}) {
	const { x, y } = placement(index, total);

	const browser = await chromium.launch({
		headless,
		args: [
			...KEEP_ALIVE_FLAGS,
			...EXTRA_FLAGS,
			`--window-position=${x},${y}`,
			`--window-size=${WINDOW.width},${WINDOW.height}`,
		],
	});
	const espejo = process.env.BOT_ESPEJO_URL && index === 0 ? process.env.BOT_ESPEJO_URL : null;
	const context = await browser.newContext({
		viewport: headless ? WINDOW : null,
		locale: "es-MX",
		...(espejo && headless ? { deviceScaleFactor: 1.5 } : {}),
	});
	// El juego guarda el idioma en localStorage; los selectores esperan español.
	await context.addInitScript((lang) => {
		try {
			window.localStorage.setItem("amigos-language", lang);
		} catch {
			// almacenamiento no disponible
		}
	}, LANGUAGE);

	const page = await context.newPage();
	if (espejo) espejar(context, page, espejo).catch(() => {});
	if (!headless && !screenSize) {
		screenSize = await page
			.evaluate(() => ({ width: screen.availWidth, height: screen.availHeight }))
			.catch(() => null);
	}
	return { browser, context, page };
}
