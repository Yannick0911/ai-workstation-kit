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

Installation : installateur natif (`curl -fsSL https://claude.ai/install.sh | bash`) ou `npm i -g @anthropic-ai/claude-code`. Connexion au premier lancement. L'extension IDE existe pour VS Code et Antigravity (`anthropic.claude-code`).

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

**Skills du starter kit** (dans le starter kit `.claude/skills/`, récupérés depuis leurs dépôts : voir [07-depots-git.md](07-depots-git.md) ; copiés dans chaque projet par `n8n-init-project.sh`) : `impeccable`, `frontend-design`, `ui-ux-pro-max`, `direction-artistique-premium`, `gsap-core`, `gsap-timeline`, `gsap-scrolltrigger`, `gsap-react`, `gsap-plugins`, `gsap-utils`, `gsap-performance`.

**impeccable** s'installe aussi par projet : `npx impeccable install`, puis `/impeccable init` (projet neuf) ou `/impeccable document` (projet existant). Autres commandes utiles : `/impeccable audit`, `/impeccable doctor`.

## Antigravity et Gemini

- **Antigravity IDE** : fork de VS Code avec agents intégrés. Télécharge-le depuis le site officiel de Google. Il installe le CLI `agy`.
- **Plugins** (mêmes que côté Claude) :
  ```bash
  agy plugin install https://github.com/obra/superpowers
  agy plugin install https://github.com/DietrichGebert/ponytail
  ```
  Dans Antigravity, les commandes `/ponytail-*` se tapent comme des messages dans le chat.
- **Règles** : le dossier `.agents/rules/` d'un projet est chargé automatiquement.
- **Config globale** : `~/.gemini/config/config.json` (voir [config/antigravity-config.example.json](../config/antigravity-config.example.json)).
- **`GEMINI.md`** global : `~/.gemini/GEMINI.md`, vide chez l'auteur ; sert aux consignes valables pour tous les projets.
- **Skills intégrés** d'Antigravity : `agy-customizations`, `antigravity_guide`, `generative_ui`, `migrate-workflows`, `permissioned-github`.

### Extensions de l'IDE

La liste est dans [config/extensions.txt](../config/extensions.txt), séparée en noyau (`core`) et extensions de langage (`optional`). Installation via le panneau Extensions de l'IDE.

## MCP

Un **MCP** (Model Context Protocol) donne à un agent des outils externes (GitHub, bases de données, navigateur…).

| Serveur | Où | Rôle | Remarque |
|---|---|---|---|
| **GitHub MCP server** | Antigravity (`~/.gemini/antigravity/mcp/`) | créer branches, PR, issues, fichiers | exige un token GitHub : crée-le toi-même avec les droits minimaux, **ne le colle jamais dans un fichier versionné** |
| **ponytail-mcp** | fourni dans le plugin ponytail (`ponytail-mcp/`) | expose les règles ponytail via MCP | à activer seulement si ton client MCP n'a pas déjà le plugin |

Configuration côté Antigravity : `~/.gemini/antigravity/mcp_config.json`. Côté Claude Code, ajoute un serveur avec `claude mcp add` (portée `--scope user` pour global, `project` pour partager via `.mcp.json`).

Règle de sécurité du kit : `Edit(**/.mcp.json)` est refusé aux agents non supervisés, car un MCP malveillant ajouté par un agent serait une porte d'entrée.

## Vérification globale

```bash
./scripts/doctor.sh
```
