#!/usr/bin/env bash
# Instalação idempotente do Antigravity CLI (agy) para o Cloud Agent.
# Instalador oficial: https://antigravity.google/cli/install.sh
# Documentação: https://antigravity.google/docs/getting-started/
# A chave GEMINI_API_KEY vem do Runtime Secret do painel. Este script
# não lê, grava, imprime nem registra o valor.
set -euo pipefail

if [ ! -x "${HOME}/.local/bin/agy" ]; then
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

sudo ln -sfn "${HOME}/.local/bin/agy" /usr/local/bin/agy

python3 - <<'PY'
import json
from pathlib import Path

path = Path.home() / ".gemini" / "antigravity-cli" / "settings.json"
path.parent.mkdir(parents=True, exist_ok=True)
data = {}
if path.exists():
    raw = path.read_text(encoding="utf-8").strip()
    if raw:
        loaded = json.loads(raw)
        if not isinstance(loaded, dict):
            raise SystemExit("settings.json não é um objeto JSON")
        data = loaded
data["modelProvider"] = "gemini"
path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
PY
