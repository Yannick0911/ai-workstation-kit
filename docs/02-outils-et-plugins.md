# 02. Outils, plugins, extensions et MCP

Pour chaque outil : à quoi il sert, comment l'installer, comment vérifier.

## Socle système

| Outil | Rôle | Installation (Ubuntu/Debian) | Vérification |
|---|---|---|---|
| git | versionnage | `sudo apt install git` | `git --version` |
| gh | CLI GitHub, auth des dépôts privés | `sudo apt install gh` puis `gh auth login` | `gh auth status` |
| Node via **nvm** | runtimes Node (le kit exige Node ≥ 20 pour Playwright) | `curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh \| bash` puis `nvm install 22 && nvm alias default 22` | `node -v` |
| **pnpm** | gestionnaire de paquets des projets générés | `corepack enable pnpm` | `pnpm -v` |
| python3 + pipx | outils Python (pre-commit) | `sudo apt install python3 pipx` | `python3 --version` |
| **gitleaks** | détection de secrets | `sudo apt install gitleaks` (sinon binaire des *releases* officielles) | `gitleaks version` |
| **pre-commit** | exécute gitleaks avant chaque commit | `pipx install pre-commit` | `pre-commit --version` |
| Docker (optionnel) | bases de données locales, services | `sudo apt install docker.io` | `docker --version` |

## Claude Code

Installation : installateur natif (`curl -fsSL https://claude.ai/install.sh | bash`) ou `npm i -g @anthropic-ai/claude-code`. Connexion au premier lancement. L'extension VS Code s'appelle `anthropic.claude-code`.

Réglages de l'auteur (voir [config/claude-settings.example.json](../config/claude-settings.example.json)) :

| Clé | Valeur | Pourquoi |
|---|---|---|
| `model` | `sonnet` | modèle par défaut équilibré coût/qualité |
| `effortLevel` | `high` | effort de raisonnement par défaut |
| `modelSettings` | effort par modèle | affine l'effort selon le modèle utilisé |
| `enabledPlugins` | superpowers, ponytail | active les deux plugins |
| `extraKnownMarketplaces` | deux dépôts git | déclare d'où viennent les plugins |
| `permissions.allow` | commandes git | évite les confirmations répétitives sur git |

### Plugins

**superpowers** ([obra/superpowers](https://github.com/obra/superpowers))
```
/plugin marketplace add https://github.com/obra/superpowers.git
/plugin install superpowers@superpowers-dev
```
Skills principaux : `brainstorming`, `writing-plans`, `executing-plans`, `test-driven-development`, `systematic-debugging`, `requesting-code-review`, `verification-before-completion`, `subagent-driven-development`, `using-git-worktrees`.

**ponytail** ([DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail))
```
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```
(Deux prompts séparés.) Modes : `/ponytail lite|full|ultra`. Commandes : `/ponytail-review`, `/ponytail-audit`, `/ponytail-debt`, `/ponytail-gain`, `/ponytail-help`.

Vérification : redémarre Claude Code, ouvre une session. Les skills `superpowers:*` et `ponytail:*` sont listés et ponytail annonce son mode actif au démarrage.

### Skills hors plugin

**prompt-master** ([nidhinjs/prompt-master](https://github.com/nidhinjs/prompt-master), MIT)
```bash
git clone https://github.com/nidhinjs/prompt-master.git ~/.claude/skills/prompt-master
```
S'active seulement quand tu demandes explicitement d'écrire ou d'améliorer un prompt pour un outil précis.

**Skills du starter kit** (dans le starter kit `.claude/skills/`, récupérés depuis leurs dépôts : voir [06-depots-git.md](06-depots-git.md) ; copiés dans chaque projet par `n8n-init-project.sh`) : `impeccable`, `frontend-design`, `ui-ux-pro-max`, `direction-artistique-premium`, `gsap-core`, `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-plugins`, `gsap-utils`, `gsap-performance`.

**impeccable** s'installe aussi par projet : `npx impeccable install`, puis `/impeccable init` (projet neuf) ou `/impeccable document` (projet existant). Autres commandes utiles : `/impeccable audit`, `/impeccable doctor`.

## Extension VS Code

Installe l'extension **Claude Code** (`anthropic.claude-code`) depuis le panneau Extensions de VS Code. Elle utilise le même `~/.claude/settings.json`, les mêmes plugins, skills et règles de projet que le CLI. Autres extensions utiles : [config/extensions.txt](../config/extensions.txt).

## MCP

Un **MCP** (Model Context Protocol) donne à l'agent des outils externes (GitHub, bases de données, navigateur…). Aucun n'est requis par ce harness. Ajoute-en un avec :

```bash
claude mcp add <nom> --scope user -- <commande>        # global, pour toi
claude mcp add <nom> --scope project -- <commande>     # partagé via .mcp.json du projet
```

Candidats utiles : GitHub MCP server ([github/github-mcp-server](https://github.com/github/github-mcp-server), exige un token que tu crées toi-même avec les droits minimaux) ; un MCP de navigateur (Playwright MCP ou Chrome DevTools MCP) pour la vérification visuelle. Vérifie le nom et la syntaxe exacts dans la documentation officielle de chacun avant de les ajouter.

Règle de sécurité : ne colle jamais un token dans un fichier versionné, et refuse à un agent non supervisé le droit d'éditer `.mcp.json` (un MCP ajouté par un agent est une porte d'entrée).

## Vérification globale

```bash
./scripts/doctor.sh
```
