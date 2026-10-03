# Runbook d'installation (destiné à Claude)

Tu installes sur la machine de l'utilisateur l'environnement décrit dans ce dépôt. Lis d'abord [README.md](README.md) et [docs/01-architecture.md](docs/01-architecture.md) pour comprendre le but, puis exécute les phases ci-dessous **dans l'ordre**.

## Règles non négociables

1. **Demande avant d'agir sur ce qui est irréversible ou hors du dossier du dépôt** : `sudo`, installation de paquets système, modification de `~/.claude/`, `~/.gemini/`, `~/.bashrc`/`~/.zshrc`.
2. **N'écrase jamais** un fichier existant. S'il existe, affiche la différence, propose une fusion, attends la validation.
3. **Ne demande jamais de secret dans le chat et ne les écris jamais dans un fichier versionné.** Les clés vont dans `.env.local` (ignoré par git) ou dans le gestionnaire d'authentification de l'outil (`gh auth login`, `claude` login).
4. **Pas de `git push` sans accord explicite** de l'utilisateur.
5. **Vérifie avant de déclarer réussi** : chaque phase finit par une commande de contrôle. Montre sa sortie. Si une étape échoue, dis-le et propose une correction, ne passe pas à la suite en silence.
6. Si une commande documentée ici n'existe pas ou a changé (les CLI évoluent vite), cherche la doc officielle de l'outil plutôt que d'improviser, et dis à l'utilisateur ce qui a divergé.

## Phase 0 : état des lieux (lecture seule)

```bash
./scripts/doctor.sh
```

Lis le résultat, résume à l'utilisateur ce qui est déjà installé et ce qui manque. Demande quelles couches il veut (tout par défaut) :

- **A. Socle** : git, gh, node (nvm), pnpm, python3, pipx, gitleaks, pre-commit
- **B. Claude Code** + plugins superpowers et ponytail + skill prompt-master
- **C. Antigravity + Gemini** (`agy`, plugins, extensions)
- **D. Dépôts tiers** (skills) + starter kit cloné dans `~/dev/saas-starter-kit` + dépendances de ses outils
- **E. Pipeline n8n** (optionnel, avancé, voir [docs/05-pipeline-n8n.md](docs/05-pipeline-n8n.md))

## Phase 1 : socle (couche A)

Le plus simple est `./scripts/install.sh --base`. Il est idempotent et affiche chaque commande avant de l'exécuter. Il s'appuie sur `apt` ; sur macOS, remplace par `brew` à la main.

Contrôle : `./scripts/doctor.sh` doit afficher OK pour git, gh, node ≥ 20, pnpm, python3, gitleaks, pre-commit.

Authentification GitHub : demande à l'utilisateur de lancer lui-même `gh auth login` (interactif, navigateur).

## Phase 2 : Claude Code et plugins (couche B)

1. Si `claude` est absent : installation officielle (installateur natif `curl -fsSL https://claude.ai/install.sh | bash`, ou `npm i -g @anthropic-ai/claude-code`). L'utilisateur se connecte lui-même au premier lancement.
2. Plugins (deux commandes distinctes, une par prompt dans Claude Code, ou via le CLI) :

```
/plugin marketplace add https://github.com/obra/superpowers.git
/plugin install superpowers@superpowers-dev
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

   Équivalent CLI : `claude plugin marketplace add <source>` puis `claude plugin install <nom>@<marketplace>`.
3. Skill prompt-master : `git clone https://github.com/nidhinjs/prompt-master.git ~/.claude/skills/prompt-master`
4. Réglages : compare [config/claude-settings.example.json](config/claude-settings.example.json) avec `~/.claude/settings.json` de l'utilisateur et **fusionne** (clés `enabledPlugins`, `extraKnownMarketplaces`, `effortLevel`). Explique chaque clé avant de l'appliquer.
5. Redémarre Claude Code.

Contrôle : dans une nouvelle session, les skills `superpowers:*` et `ponytail:*` apparaissent dans la liste, et le hook de démarrage de ponytail affiche « PONYTAIL MODE ACTIVE ».

## Phase 3 : Antigravity et Gemini (couche C)

Antigravity est un IDE à installer depuis le site officiel de Google (pas de gestionnaire de paquets fiable : guide l'utilisateur vers la page de téléchargement, ne télécharge pas de binaire inconnu). Il fournit le CLI `agy`.

```bash
agy plugin install https://github.com/obra/superpowers
agy plugin install https://github.com/DietrichGebert/ponytail
```

Réglages : voir [config/antigravity-config.example.json](config/antigravity-config.example.json) et les avertissements dans [docs/04-securite.md](docs/04-securite.md) sur `autoExecutionPolicy`. **Recommande la valeur prudente par défaut** ; l'auteur utilise un mode agressif en connaissance de cause.

Extensions : liste dans [config/extensions.txt](config/extensions.txt). Installe le noyau (section `core`) ; propose les extensions de langage (Java, Go, PHP, Ruby, C/C++) uniquement si l'utilisateur utilise ces langages.

MCP : voir [docs/02-outils-et-plugins.md](docs/02-outils-et-plugins.md#mcp). Le serveur GitHub MCP demande un token personnel que l'utilisateur crée lui-même avec les droits minimaux.

Contrôle : `agy --version` répond, les plugins superpowers et ponytail sont listés comme activés.

## Phase 4 : dépôts tiers et starter kit (couche D)

Lis [docs/07-depots-git.md](docs/07-depots-git.md) : c'est la liste de **tous les dépôts git** à télécharger. Ne les invente pas, n'en ajoute pas.

```bash
./scripts/install.sh --kit
```

Le script clone les dépôts de skills dans `~/dev/_sources` aux commits épinglés, clone le starter kit privé (`STARTER_KIT_REPO`, URL par défaut dans le script ; si le clone échoue, vérifie `gh auth status` et que l'invitation de collaborateur est acceptée, ne contourne pas), puis installe les dépendances Playwright.

Ensuite, **toi** : pour chaque dépôt de skills, repère les `SKILL.md` (`find ~/dev/_sources/<dépôt> -name SKILL.md`), **lis-les et inspecte leurs scripts**, résume à l'utilisateur ce qu'ils font, puis copie dans `~/dev/saas-starter-kit/.claude/skills/` (et `.claude/agents/` pour impeccable) ceux de la section B. `prompt-master` et les plugins ont leur propre installation (Phase 2).

Puis **personnalisation guidée** (pose les questions, ne devine pas) :

- Pays et cadre légal : `15-privacy-legal-checklist.md` cible la Côte d'Ivoire (loi 2013-450 / ARTCI) + RGPD. Adapte à la juridiction de l'utilisateur.
- Profil de goût : `.claude/skills/direction-artistique-premium/references/JUGE_YANNICK.md` est le profil artistique de l'auteur. Aide l'utilisateur à écrire le sien (ou à le désactiver), puis renomme le fichier.
- Contexte personnel : crée son `CONTEXT.md` à partir de [config/CONTEXT.template.md](config/CONTEXT.template.md).
- Registre de ports : crée `~/dev/PORTS.md` vide (voir `25-project-conventions.md`).

Contrôle :
```bash
cd ~/dev/saas-starter-kit && gitleaks detect --no-git -s . --redact   # doit finir par "no leaks found"
ls .agents/rules | wc -l                                              # 11
```

## Phase 4 bis : coûts et contexte

Lis [docs/08-optimisation-et-observabilite.md](docs/08-optimisation-et-observabilite.md). `install.sh --base` installe `uv` et Graphify ; ccusage s'utilise via `npx`. **Ne lance pas `graphify install` ni `graphify hook install`** sans l'accord de l'utilisateur : ils modifient `CLAUDE.md` et les hooks. Les outils « optionnels » ou « écartés » de ce document ne s'installent pas sauf demande explicite.

Contrôle : `npx ccusage@latest daily` affiche un tableau ; `graphify update .` dans un petit dossier de code produit `graphify-out/`.

## Phase 5 : test de bout en bout

Propose à l'utilisateur de créer un projet jetable :

```bash
mkdir -p ~/dev/test-kit && cd ~/dev/test-kit
~/dev/saas-starter-kit/tools/init-project.sh        # SaaS Next.js
```

Vérifie : projet scaffoldé, `.agents/rules/` copié, hook pre-commit gitleaks installé, premier commit fait. Supprime le projet de test seulement si l'utilisateur le confirme.

## Phase 6 : pipeline n8n (optionnel)

À ne proposer qu'à un utilisateur à l'aise. Lis [docs/05-pipeline-n8n.md](docs/05-pipeline-n8n.md), explique d'abord le risque (exécution de commandes par un worker) et le sandbox, puis installe pas à pas.

## Fin

Termine par un récapitulatif : ce qui est installé (sortie de `doctor.sh`), ce qui a été sauté et pourquoi, les fichiers modifiés hors du dépôt, et les trois premières commandes à essayer :

1. `claude` dans un dossier projet, puis décrire une idée : le skill `brainstorming` démarre.
2. `/ponytail-help` pour voir les modes de sobriété.
3. `~/dev/saas-starter-kit/tools/init-project.sh` dans un dossier vide.
