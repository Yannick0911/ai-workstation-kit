#!/usr/bin/env bash
# install.sh : installation idempotente. N'écrase jamais l'existant.
# Usage : ./install.sh [--base] [--claude] [--kit] [--all]   (défaut : --all)
# Ubuntu/Debian (apt). Chaque commande est affichée avant d'être exécutée.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KIT_DST="$HOME/dev/saas-starter-kit"
NVM_VERSION="v0.40.3"
STARTER_KIT_REPO="${STARTER_KIT_REPO:-https://github.com/Yannick0911/harness-starter-kit-2026-yannick.git}"

say()  { printf '\n==> %s\n' "$*"; }
run()  { printf '    $ %s\n' "$*"; "$@"; }
warn() { printf 'ATTENTION: %s\n' "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

do_base=0; do_claude=0; do_kit=0
[ $# -eq 0 ] && set -- --all
for a in "$@"; do
  case "$a" in
    --base) do_base=1 ;; --claude) do_claude=1 ;; --kit) do_kit=1 ;;
    --all) do_base=1; do_claude=1; do_kit=1 ;;
    *) echo "Option inconnue : $a" >&2; exit 2 ;;
  esac
done

base() {
  say "Socle système (sudo requis pour apt)"
  have apt-get || { warn "apt introuvable : installe git, gh, python3, pipx, gitleaks à la main (voir docs/02)"; return 0; }
  pkgs=()
  for p in git gh python3 pipx curl rsync; do have "$p" || pkgs+=("$p"); done
  have gitleaks || pkgs+=(gitleaks)
  if [ ${#pkgs[@]} -gt 0 ]; then
    run sudo apt-get update
    # gitleaks peut être absent des dépôts de ta version : on ne bloque pas
    run sudo apt-get install -y "${pkgs[@]}" || warn "installation apt partielle : vérifie avec doctor.sh (gitleaks : https://github.com/gitleaks/gitleaks/releases)"
  fi

  say "Node via nvm"
  if [ ! -s "$HOME/.nvm/nvm.sh" ]; then
    run bash -c "curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh | bash"
  fi
  export NVM_DIR="$HOME/.nvm"; \. "$NVM_DIR/nvm.sh"
  have node && [ "$(node -v | sed 's/v\([0-9]*\).*/\1/')" -ge 20 ] || { run nvm install 22; run nvm alias default 22; }
  have corepack && run corepack enable pnpm || warn "corepack indisponible : npm i -g pnpm"

  say "uv + Graphify (sans sudo)"
  have uv || run bash -c "curl -LsSf https://astral.sh/uv/install.sh | sh"
  export PATH="$HOME/.local/bin:$PATH"
  have graphify || run uv tool install graphifyy || warn "Graphify non installé (voir docs/07)"
  echo "    ccusage : aucun install, utilise : npx ccusage@latest daily"
  echo "    Graphify : 'graphify install' NON lancé (modifie CLAUDE.md et hooks) : voir docs/07"

  say "pre-commit"
  have pre-commit || run pipx install pre-commit
  pipx ensurepath >/dev/null 2>&1 || true
}

claude_layer() {
  say "Claude Code, plugins, skill prompt-master"
  if ! have claude; then
    warn "claude absent : installe-le d'abord (curl -fsSL https://claude.ai/install.sh | bash), puis relance --claude"
    return 0
  fi
  # Le CLI plugin peut varier selon les versions : en cas d'échec, utilise les commandes /plugin dans Claude Code.
  claude plugin marketplace add https://github.com/obra/superpowers.git || warn "à faire dans Claude Code : /plugin marketplace add https://github.com/obra/superpowers.git"
  claude plugin install superpowers@superpowers-dev || warn "à faire dans Claude Code : /plugin install superpowers@superpowers-dev"
  claude plugin marketplace add DietrichGebert/ponytail || warn "à faire dans Claude Code : /plugin marketplace add DietrichGebert/ponytail"
  claude plugin install ponytail@ponytail || warn "à faire dans Claude Code : /plugin install ponytail@ponytail"

  if [ ! -d "$HOME/.claude/skills/prompt-master" ]; then
    run git clone https://github.com/nidhinjs/prompt-master.git "$HOME/.claude/skills/prompt-master"
  fi

  if [ ! -f "$HOME/.claude/settings.json" ]; then
    mkdir -p "$HOME/.claude"
    run cp "$REPO/config/claude-settings.example.json" "$HOME/.claude/settings.json"
  else
    echo "    ~/.claude/settings.json existe : fusion manuelle avec config/claude-settings.example.json (rien écrasé)"
  fi

}

kit() {
  say "Dépôts tiers (voir docs/06-depots-git.md) dans ~/dev/_sources"
  mkdir -p "$HOME/dev/_sources"; cd "$HOME/dev/_sources"
  # nom|url|commit épinglé (vide = dernière version)
  for r in \
    "gsap-skills|https://github.com/greensock/gsap-skills.git|aed9cfd3277740755f6bfc1155c7aa645403b760" \
    "ui-ux-pro-max-skill|https://github.com/nextlevelbuilder/ui-ux-pro-max-skill.git|09170eec67eefd46a7ae85de61b40c194020f997" \
    "impeccable|https://github.com/pbakaus/impeccable.git|" \
    "claude-code|https://github.com/anthropics/claude-code.git|6160717d8994f236ab381cf534fc1cde5347c12f"; do
    IFS='|' read -r name url sha <<<"$r"
    [ -d "$name" ] || run git clone "$url" "$name" || { warn "clone $name échoué"; continue; }
    [ -z "$sha" ] || ( cd "$name" && git checkout -q "$sha" ) || warn "commit $sha introuvable pour $name"
  done
  echo "    Skills à copier dans le kit : voir docs/06-depots-git.md (parcours chaque SKILL.md avant de copier)."

  say "Starter kit vers $KIT_DST"
  if [ -d "$KIT_DST" ]; then
    echo "    $KIT_DST existe déjà : rien cloné"
  else
    run git clone "$STARTER_KIT_REPO" "$KIT_DST" || { warn "clone du kit impossible (gh auth login fait ? invitation de collaborateur acceptée ?)"; return 0; }
  fi
  [ -f "$HOME/dev/PORTS.md" ] || printf '# Registre des ports\n\n| Port | Projet | Service | Type |\n|---|---|---|---|\n' > "$HOME/dev/PORTS.md"
  mkdir -p "$HOME/dev/references-maison/gout"
  [ -f "$HOME/dev/references-maison/INDEX.md" ] || printf '# Références visuelles\n\n(Une ligne par référence : nom, fichier de capture, ce que tu admires.)\n' > "$HOME/dev/references-maison/INDEX.md"
  [ -f "$HOME/dev/references-maison/LIVRES.md" ] || printf '# Projets livrés (registre anti-clone)\n\n| Date | Slug | Polices | Couleur dominante |\n|---|---|---|---|\n' > "$HOME/dev/references-maison/LIVRES.md"

  export NVM_DIR="$HOME/.nvm"; [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  if have npm && [ -f "$KIT_DST/tools/extract-design-system/package.json" ]; then
    say "Dépendances de l'extracteur de design + Chromium (Playwright)"
    ( cd "$KIT_DST/tools/extract-design-system" && run npm ci && run npx playwright install chromium )
  fi
  chmod +x "$KIT_DST"/tools/*.sh 2>/dev/null || true
}

[ $do_base -eq 1 ]   && base
[ $do_claude -eq 1 ] && claude_layer
[ $do_kit -eq 1 ]    && kit
say "Terminé. Vérifie avec : $REPO/scripts/doctor.sh"
