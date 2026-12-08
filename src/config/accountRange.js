// Rango de cuentas de prueba (torneoN) que usa una corrida, para jugar varios torneos a la vez sin compartir cuentas.

/** torneo99 es la última que cabe en los 8 caracteres que admite el login del juego. */
export const MAX_TEST_ACCOUNT = 99;

/** Primera cuenta: vacío = 1. */
export function parseFirstAccount(value) {
	if (value == null || String(value).trim() === "") return 1;
	const first = Number(String(value).trim());
	if (!Number.isInteger(first) || first < 1) {
		throw new Error(`La primera cuenta debe ser un entero de 1 o más (1 = torneo1).`);
	}
	return first;
}

/** Cuentas first..first+count-1, sin pasar de torneo99. */
export function accountRange(first, count) {
	const last = first + count - 1;
	if (last > MAX_TEST_ACCOUNT) {
		throw new Error(
			`Con ${count} jugadores desde torneo${first} llegaría a torneo${last}; la última cuenta es torneo${MAX_TEST_ACCOUNT}.`,
		);
	}
	return { first, last };
}

/**
 * Lee el rango del título de una corrida de GitHub: "Jugar torneo con 32 jugadores desde torneo33".
 * Las corridas anteriores a esta opción ("Jugar torneo con 32 jugadores") empiezan en torneo1.
 */
export function rangeFromRunTitle(title) {
	const m = /con (\d+) jugadores(?: desde torneo(\d+))?/.exec(String(title ?? ""));
	if (!m) return null;
	const count = Number(m[1]);
	const first = m[2] ? Number(m[2]) : 1;
	return { first, last: first + count - 1 };
}

export const rangesOverlap = (a, b) => a.first <= b.last && b.first <= a.last;

/**
 * Corridas más antiguas que esta y que usan alguna de sus cuentas.
 * La más antigua sigue; la nueva se detiene, así dos corridas que arrancan juntas no se detienen las dos.
 */
export function conflictingRuns(range, runs, currentRunId) {
	const current = Number(currentRunId);
	return runs
		.filter((run) => Number(run.databaseId) < current)
		.map((run) => ({ ...run, range: rangeFromRunTitle(run.displayTitle) }))
		.filter((run) => run.range && rangesOverlap(range, run.range));
}
