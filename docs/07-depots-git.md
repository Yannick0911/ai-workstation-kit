# 07. Dépôts Git à télécharger

Cet environnement repose sur des dépôts tiers. Ce dépôt ne les copie pas : ton Claude les clone chez toi depuis leur source officielle. Le tableau donne la source, la version de l'auteur (commit épinglé quand elle est connue) et la destination.

> Convention : les sources sont clonées dans `~/dev/_sources/<nom>`, puis les skills utiles sont copiés dans `~/dev/saas-starter-kit/.claude/skills/`.

## A. Plugins (installés via Claude Code / Antigravity)

| Dépôt | Rôle | Installation |
|---|---|---|
| https://github.com/obra/superpowers | Méthode SDLC (brainstorm → plan → TDD → review) | Claude : `/plugin marketplace add https://github.com/obra/superpowers.git` puis `/plugin install superpowers@superpowers-dev`. Antigravity : `agy plugin install https://github.com/obra/superpowers` |
| https://github.com/DietrichGebert/ponytail | Anti-sur-ingénierie | Claude : `/plugin marketplace add DietrichGebert/ponytail` puis `/plugin install ponytail@ponytail`. Antigravity : `agy plugin install https://github.com/DietrichGebert/ponytail` |

Version de l'auteur : superpowers 6.3.0, ponytail 4.9.0 (la dernière version convient).

## B. Skills (dossiers à copier dans le kit)

| Dépôt | Skills à récupérer | Commit de l'auteur | Licence |
|---|---|---|---|
| https://github.com/pbakaus/impeccable | `impeccable` (v4.3.1) et ses 4 sous-agents `impeccable-*` | non épinglé (version 4.3.1) | voir le dépôt |
| https://github.com/greensock/gsap-skills | `gsap-core`, `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-plugins`, `gsap-utils`, `gsap-performance` | `aed9cfd3277740755f6bfc1155c7aa645403b760` | MIT |
| https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | `ui-ux-pro-max` (scripts Python hors ligne + données CSV) | `09170eec67eefd46a7ae85de61b40c194020f997` | MIT |
| https://github.com/anthropics/claude-code | `frontend-design` (skill officiel Anthropic) | `6160717d8994f236ab381cf534fc1cde5347c12f` | conditions Claude Code |
| https://github.com/nidhinjs/prompt-master | `prompt-master` (dans `~/.claude/skills/`, global) | dernière version (v1.8.0 chez l'auteur) | MIT |

Impeccable s'installe aussi proprement **par projet** avec `npx impeccable install` (c'est ce que fait `init-project.sh`). Le cloner n'est utile que pour récupérer le dossier du skill dans le kit.

Procédure type pour un dépôt de skills :
```bash
mkdir -p ~/dev/_sources && cd ~/dev/_sources
git clone https://github.com/greensock/gsap-skills.git
cd gsap-skills && git checkout aed9cfd3277740755f6bfc1155c7aa645403b760
find . -name SKILL.md        # repère les dossiers de skills, puis copie-les :
cp -r <dossier-du-skill> ~/dev/saas-starter-kit/.claude/skills/
```
Avant de copier, parcours chaque skill (`SKILL.md`, scripts) : un skill est du texte que l'agent suivra, et ses scripts s'exécutent chez toi. L'auteur a audité chacun (aucun appel réseau, aucun binaire) ; refais ce contrôle sur ce que tu télécharges.

## C. Outils en ligne de commande

| Dépôt / paquet | Rôle | Installation |
|---|---|---|
| https://github.com/gitleaks/gitleaks | Détection de secrets (v8.21.2 dans pre-commit) | `sudo apt install gitleaks` ou binaire des releases |
| https://github.com/pre-commit/pre-commit | Exécute gitleaks avant chaque commit | `pipx install pre-commit` |
| https://github.com/nvm-sh/nvm | Gestion de Node (kit : Node ≥ 20) | script officiel (voir `install.sh`) |
| https://github.com/microsoft/playwright | Extraction de design et captures (`^1.63`) | `npm ci` dans `tools/extract-design-system`, puis `npx playwright install chromium` |
| https://github.com/ryoppippi/ccusage | Suivi des coûts/tokens (Claude Code + Antigravity) | `npx ccusage@latest daily` (voir [08](08-optimisation-et-observabilite.md)) |
| https://github.com/safishamsi/graphify | Graphe de connaissances du code | `uv tool install graphifyy` (voir [08](08-optimisation-et-observabilite.md)) |
| https://github.com/astral-sh/uv | Gestionnaire d'outils Python, requis pour Graphify | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| https://github.com/n8n-io/n8n | Pipeline d'orchestration (optionnel) | voir [05-pipeline-n8n.md](05-pipeline-n8n.md) |
| https://github.com/github/github-mcp-server | Serveur MCP GitHub (Antigravity) | voir [02-outils-et-plugins.md](02-outils-et-plugins.md#mcp) |

## D. Références de lecture (inspirations des règles)

Ces dépôts ont nourri les règles du kit ; rien à installer, à consulter si tu veux comprendre ou enrichir :

- https://github.com/VoltAgent/awesome-design-md et https://github.com/VoltAgent/awesome-claude-design : bibliothèques de `DESIGN.md`
- https://github.com/hesreallyhim/awesome-claude-code : ressources Claude Code
- https://github.com/obviousworks/vibe-coding-ai-rules et https://github.com/yerdaulet-damir/vibe-coding-rules : règles de vibe coding
- https://github.com/Khalidabdi1/design-ai : design assisté par IA
- https://github.com/ykdojo/claude-code-tips : 45 conseils Claude Code, status line

Évalués et non installés (voir [08](08-optimisation-et-observabilite.md)) : rtk-ai/rtk (optionnel), JuliusBrussee/caveman, multica-ai/andrej-karpathy-skills, kepano/obsidian-skills.

Décisions de l'auteur : `emilkowalski/skills` (usage ponctuel seulement), `taste-skill` (non installé, redondant avec impeccable), `orca` et `loop-engineering` (écartés pour l'instant).

## E. Ce qui n'est PAS sur Git public : le starter kit de l'auteur

Les 11 règles `.agents/rules/`, les scripts `tools/`, le motion kit, le skill `direction-artistique-premium` et les workflows n8n sont le travail personnel de l'auteur. Ils sont fournis à part (dépôt privé du kit) dont l'URL est :

`STARTER_KIT_REPO=https://github.com/Yannick0911/harness-starter-kit-2026-yannick.git`

C'est un dépôt privé : il faut avoir **accepté l'invitation de collaborateur** (email GitHub ou https://github.com/notifications) et être connecté avec `gh auth login`. `install.sh --kit` le clone dans `~/dev/saas-starter-kit`.

L'instantané publié est assaini : pas d'historique git, pas de sauvegardes n8n, pas de rapport de run client, identité git du workflow n8n remplacée par un placeholder (`Votre Nom <vous@example.com>`), chemins personnels remplacés par `$HOME`.

Les docs de ce dépôt ([03-starter-kit.md](03-starter-kit.md)) décrivent ce qu'il contient pour que tu puisses aussi le reconstruire toi-même.
