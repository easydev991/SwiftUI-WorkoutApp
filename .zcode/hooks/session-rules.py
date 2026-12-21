#!/usr/bin/env python3
import json, os, sys

project = os.environ.get("ZCODE_PROJECT_DIR") or os.getcwd()
sources = [".agents/rules/simulator-mcp.md", ".agents/rules/test-execution.md"]
parts = []
for path in sources:
    try:
        with open(os.path.join(project, path), encoding="utf-8") as f:
            parts.append(f.read().strip())
    except OSError:
        pass
context = "Проектные правила (автоинжект):\n\n" + "\n\n---\n\n".join(parts) if parts else \
    "Внимание: session-rules.py не нашёл ни одного файла правил — проверь пути."
json.dump({"hookSpecificOutput": {"hookEventName": "SessionStart",
    "additionalContext": context}}, sys.stdout, ensure_ascii=False)
