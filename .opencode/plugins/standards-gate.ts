// Repo-local плагин opencode — вторичный слой гейта стандартов Swift (после
// pre-commit/pre-push/Stop-хука). Файл распространяется копированием в
// <репо>/.opencode/plugins/standards-gate.ts; править в каноне (репо
// my-tools), не в этой копии — обновление приходит повторным копированием.
// Контракт opencode v2.6 (проверен по исходникам opencode, 2026-12-22):
// default-экспорт { id, setup }, хуки внутри setup через context.tool.hook,
// throw из execute.before даёт Tool.Error — вызов инструмента отклоняется до
// запуска.
//
// На Bash/Shell-вызовах `git commit` — check-swift-standards-for-petprojects
// --files по staged *.swift (пустой staged — no-op), на `git push` — --repo
// (тот же быстрый прогон без сборки, что pre-push/Stop; гейт по staged на push
// не нужен — после commit индекс пуст). Guard: без my-tools плагин — no-op,
// вызовы не блокирует. Команды — node:child_process (плагин живёт в
// Bun-рантайме, node API доступны); SDK @opencode-ai/plugin не используется.
import { execFile } from "node:child_process"
import { promisify } from "node:util"

const CHECKER = "check-swift-standards-for-petprojects"
const exec = promisify(execFile)

// git commit / git push как самостоятельная команда (начало строки или после
// разделителя шелла, включая перевод строки в многострочных вызовах), чтобы
// не ловить «git push» внутри сообщений коммитов.
const GIT_COMMIT_RE = /(?:^|[;&|(\n\r]\s*)git\s+commit\b/
const GIT_PUSH_RE = /(?:^|[;&|(\n\r]\s*)git\s+push\b/

// Минимальные инлайн-типы: SDK v1-эпохи не подключаем — его type-only импорты
// в проекте не резолвятся.
interface SetupContext {
	location: { directory: string }
	tool: {
		hook: (
			name: "execute.before",
			callback: (event: ExecuteBeforeEvent) => void | Promise<void>,
		) => unknown
	}
}
interface ExecuteBeforeEvent {
	tool: string
	input: unknown
}

export default {
	id: "standards-gate",
	setup: async (context: SetupContext) => {
		const dir = context.location.directory

		// Ненулевой код чекера — нарушения (output и есть перечень). ENOENT после
		// guard почти невозможен — трактуем как no-op, не как блокировку.
		const run = async (args: string[]) => {
			try {
				const { stdout, stderr } = await exec(CHECKER, args, { cwd: dir })
				return { failed: false, output: `${stdout}${stderr}`.trim() }
			} catch (err) {
				const e = err as { code?: number | string; stdout?: string; stderr?: string }
				if (e.code === "ENOENT") return { failed: false, output: "" }
				return { failed: true, output: `${e.stdout ?? ""}${e.stderr ?? ""}`.trim() }
			}
		}

		// Guard: без my-tools — no-op, вызовы не блокирует (публичные клоны).
		const have = await exec("/bin/sh", ["-c", `command -v ${CHECKER}`], { cwd: dir }).then(
			() => true,
			() => false,
		)
		if (!have) return

		context.tool.hook("execute.before", async (event) => {
			const tool = (event.tool ?? "").toLowerCase()
			// В v2 bash-инструмент переименован в shell — матчим оба имени.
			if (tool !== "bash" && tool !== "shell") return
			const command = String((event.input as { command?: string } | undefined)?.command ?? "")
			const isCommit = GIT_COMMIT_RE.test(command)
			const isPush = GIT_PUSH_RE.test(command)
			if (!isCommit && !isPush) return

			if (isCommit) {
				// Pathspec "*.swift" уходит в git напрямую (execFile без шелла):
				// глоб раскрывает сам git по индексу.
				const stagedOut = await exec(
					"git",
					["diff", "--cached", "--name-only", "--diff-filter=ACMR", "--", "*.swift"],
					{ cwd: dir },
				)
				const staged = stagedOut.stdout
					.split("\n")
					.map((s) => s.trim())
					.filter(Boolean)
				if (staged.length === 0) return
				const res = await run(["--files", ...staged])
				if (res.failed) {
					throw new Error(
						`Стандарты Swift не пройдены (git commit):\n${res.output}\nИсправь нарушения и закоммить снова.`,
					)
				}
			}

			if (isPush) {
				const res = await run(["--repo", dir])
				if (res.failed) {
					throw new Error(
						`Стандарты Swift не пройдены (git push):\n${res.output}\nИсправь нарушения и запушь снова.`,
					)
				}
			}
		})
	},
}
