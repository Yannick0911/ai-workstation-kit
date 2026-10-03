#!/usr/bin/env bash
# doctor.sh : lecture seule. Affiche ce qui est installé et ce qui manque.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"; [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" >/dev/null 2>&1

miss=0
chk() { # nom  commande-de-version
  if command -v "$1" >/dev/null 2>&1; then
    printf 'OK       %-12s %s\n' "$1" "$($2 2>&1 | head -1)"
  else
    printf 'MANQUANT %-12s\n' "$1"; miss=$((miss+1))
  fi
}

echo "== Socle"
chk git       "git --version"
chk gh        "gh --version"
chk node      "node -v"
chk pnpm      "pnpm -v"
chk python3   "python3 --version"
chk pipx      "pipx --version"
chk gitleaks  "gitleaks version"
chk pre-commit "pre-commit --version"
export PATH="$HOME/.local/bin:$PATH"
chk uv        "uv --version"
chk graphify  "graphify --help"
chk docker    "docker --version"

if command -v node >/dev/null 2>&1; then
  major=$(node -v | sed 's/v\([0-9]*\).*/\1/')
  [ "$major" -ge 20 ] || { echo "ATTENTION Node $major < 20 : Playwright exigera Node >= 20"; miss=$((miss+1)); }
fi
gh auth status >/dev/null 2>&1 && echo "OK       gh auth" || { echo "MANQUANT gh auth (lance : gh auth login)"; miss=$((miss+1)); }

echo "== Agents"
chk claude "claude --version"
chk agy    "agy --version"

echo "== Plugins et skills Claude Code"
S="$HOME/.claude/settings.json"
for p in superpowers ponytail; do
  if [ -f "$S" ] && grep -q "\"$p@" "$S"; then echo "OK       plugin $p"; else echo "MANQUANT plugin $p"; miss=$((miss+1)); fi
done
[ -d "$HOME/.claude/skills/prompt-master" ] && echo "OK       skill prompt-master" || { echo "MANQUANT skill prompt-master"; miss=$((miss+1)); }

echo "== Starter kit"
K="$HOME/dev/saas-starter-kit"
if [ -d "$K/.agents/rules" ]; then echo "OK       $K ($(ls "$K/.agents/rules" | wc -l) règles)"; else echo "MANQUANT $K"; miss=$((miss+1)); fi
[ -d "$K/tools/extract-design-system/node_modules" ] && echo "OK       extract-design-system (deps)" || echo "A FAIRE  npm ci dans tools/extract-design-system"

echo
[ "$miss" -eq 0 ] && echo "Tout est en place." || echo "$miss élément(s) à traiter."
exit 0
