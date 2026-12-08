// Paso de GitHub Actions: detiene la corrida si otra que ya está jugando usa alguna de sus cuentas.
//   node src/ci/cuentasLibres.js <corridas.json> <id de esta corrida>
// corridas.json sale de: gh run list --workflow jugar-torneo.yml --status in_progress --json databaseId,displayTitle
// Lee BOT_DESDE y BOT_JUGADORES como cli.js.
import fs from "node:fs";
import { accountRange, conflictingRuns, parseFirstAccount } from "../config/accountRange.js";

function main([file, runId], env) {
	const count = Number(env.BOT_JUGADORES);
	if (!Number.isInteger(count) || count < 1) throw new Error("El número de jugadores debe ser un entero de 1 o más.");
	const range = accountRange(parseFirstAccount(env.BOT_DESDE), count);
	const runs = JSON.parse(fs.readFileSync(file, "utf8"));
	const conflicts = conflictingRuns(range, runs, runId);
	if (conflicts.length) {
		const list = conflicts.map((r) => `  - "${r.displayTitle}" (torneo${r.range.first} a torneo${r.range.last})`).join("\n");
		console.error(
			`Las cuentas torneo${range.first} a torneo${range.last} ya están jugando en otra corrida:\n${list}\n` +
				"Usa otras cuentas (cambia «desde») o espera a que termine esa corrida.",
		);
		return 1;
	}
	console.log(`Cuentas libres: torneo${range.first} a torneo${range.last}.`);
	return 0;
}

try {
	process.exitCode = main(process.argv.slice(2), process.env);
} catch (error) {
	console.error(error.message);
	process.exitCode = 1;
}
