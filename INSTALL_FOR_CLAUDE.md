# Runbook d'installation (destiné à Claude)

Tu installes sur la machine de l'utilisateur l'environnement décrit dans ce dépôt. Lis d'abord [README.md](README.md) et [docs/01-architecture.md](docs/01-architecture.md), puis exécute les phases ci-dessous **dans l'ordre**. Ce dépôt est agnostique : l'utilisateur l'utilisera pour **ses propres projets**.

## Règles non négociables

1. **Demande avant d'agir sur ce qui est irréversible ou hors du dossier du dépôt** : `sudo`, paquets système, modification de `~/.claude/`, `~/.bashrc`/`~/.zshrc`.
2. **N'écrase jamais** un fichier existant. S'il existe, affiche la différence, propose une fusion, attends la validation.
3. **Ne demande jamais de secret dans le chat et ne les écris jamais dans un fichier versionné.** Les clés vont dans `.env.local` (ignoré par git) ou dans l'authentification de l'outil (`gh auth login`, connexion Claude).
4. **Pas de `git push` sans accord explicite** de l'utilisateur.
5. **Vérifie avant de déclarer réussi** : chaque phase finit par une commande de contrôle. Montre sa sortie. Si une étape échoue, dis-le et propose une correction.
6. Si une commande documentée ici n'existe pas ou a changé (les CLI évoluent vite), consulte la documentation officielle de l'outil plutôt qu'improviser, et dis à l'utilisateur ce qui a divergé.

## Phase 0 : état des lieux (lecture seule)

```bash
./scripts/doctor.sh
```

Résume à l'utilisateur ce qui est installé et ce qui manque. Demande quelles couches il veut (tout par défaut) :

- **A. Socle** : git, gh, node (nvm), pnpm, python3, pipx, uv, gitleaks, pre-commit
- **B. Claude Code** + plugins superpowers et ponytail + skill prompt-master
- **C. Dépôts tiers** (skills) + starter kit cloné dans `~/dev/saas-starter-kit`

## Phase 1 : socle (couche A)

`./scripts/install.sh --base` (idempotent, affiche chaque commande avant de l'exécuter, s'appuie sur `apt` ; sur macOS adapte avec `brew`).

Contrôle : `./scripts/doctor.sh` affiche OK pour git, gh, node ≥ 20, pnpm, python3, gitleaks, pre-commit. Demande à l'utilisateur de lancer lui-même `gh auth login` (interactif).

## Phase 2 : Claude Code et plugins (couche B)

1. Si `claude` est absent : installateur officiel (`curl -fsSL https://claude.ai/install.sh | bash` ou `npm i -g @anthropic-ai/claude-code`). L'utilisateur se connecte lui-même. Pour VS Code : extension `anthropic.claude-code`.
2. Plugins (une commande par prompt dans Claude Code, ou via le CLI) :

```
/plugin marketplace add https://github.com/obra/superpowers.git
/plugin install superpowers@superpowers-dev
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

   Équivalent CLI : `claude plugin marketplace add <source>` puis `claude plugin install <nom>@<marketplace>`.
3. Skill prompt-master : `git clone https://github.com/nidhinjs/prompt-master.git ~/.claude/skills/prompt-master`
4. Réglages : compare [config/claude-settings.example.json](config/claude-settings.example.json) avec `~/.claude/settings.json` et **fusionne** (`enabledPlugins`, `extraKnownMarketplaces`, `effortLevel`). Explique chaque clé avant de l'appliquer.
5. Redémarre Claude Code.

Contrôle : dans une nouvelle session, les skills `superpowers:*` et `ponytail:*` sont listés.

## Phase 3 : dépôts tiers et starter kit (couche C)

Lis [docs/06-depots-git.md](docs/06-depots-git.md) : c'est la liste de **tous les dépôts git** à télécharger. N'en invente pas, n'en ajoute pas.

```bash
./scripts/install.sh --kit
```

Le script clone les dépôts de skills dans `~/dev/_sources` aux commits épinglés, clone le starter kit privé (`STARTER_KIT_REPO`, URL par défaut dans le script ; si le clone échoue, vérifie `gh auth status` et que l'invitation de collaborateur est acceptée, ne contourne pas), crée les dossiers de travail vides puis installe les dépendances Playwright.

Ensuite, **toi** : pour chaque dépôt de skills, repère les `SKILL.md` (`find ~/dev/_sources/<dépôt> -name SKILL.md`), **lis-les et inspecte leurs scripts**, résume à l'utilisateur ce qu'ils font, puis copie dans `~/dev/saas-starter-kit/.claude/skills/` (et `.claude/agents/` pour impeccable) ceux de la section B du document. `prompt-master` et les plugins ont leur propre installation (Phase 2).

Puis **personnalisation guidée** (pose les questions, ne devine pas), voir [docs/03-starter-kit.md](docs/03-starter-kit.md#à-personnaliser) :

- **Cadre légal** : `15-privacy-legal-checklist.md` contient un gabarit à compléter avec le pays des utilisateurs de l'utilisateur, plus des exemples (Côte d'Ivoire, RGPD).
- **Profil de goût** : `.claude/skills/direction-artistique-premium/references/JUGE.md` est un gabarit vide ; aide l'utilisateur à écrire ses préférences.
- **Profil personnel** : crée son `CONTEXT.md` à partir de [config/CONTEXT.template.md](config/CONTEXT.template.md) et de `tools/INIT_TEMPLATE.md`.
- **Compte GitHub** : renseigne-le dans `tools/INIT_TEMPLATE.md`.

Contrôle :
```bash
cd ~/dev/saas-starter-kit && gitleaks detect --no-git -s . --redact   # doit finir par "no leaks found"
ls .claude/rules | wc -l                                               # 11
```

## Phase 3 bis : coûts et contexte

Lis [docs/07-optimisation-et-observabilite.md](docs/07-optimisation-et-observabilite.md). `install.sh --base` installe `uv` et Graphify ; ccusage s'utilise via `npx`. **Ne lance pas `graphify install` ni `graphify hook install`** sans l'accord de l'utilisateur : ils modifient `CLAUDE.md` et les hooks. Les outils « optionnels » ou « écartés » de ce document ne s'installent pas sauf demande explicite.

Contrôle : `npx ccusage@latest daily` affiche un tableau ; `graphify update .` dans un petit dossier de code produit `graphify-out/`.

## Phase 4 : test de bout en bout

Propose un projet jetable :

```bash
mkdir -p ~/dev/test-kit && cd ~/dev/test-kit
~/dev/saas-starter-kit/tools/init-project.sh        # SaaS Next.js
```

Vérifie : projet scaffoldé, `.claude/rules/` copié, `CLAUDE.md` créé, hook gitleaks installé, premier commit fait. Supprime le projet de test seulement si l'utilisateur le confirme.

## Fin

Récapitulatif : ce qui est installé (sortie de `doctor.sh`), ce qui a été sauté et pourquoi, les fichiers modifiés hors du dépôt, et trois premières commandes à essayer :

1. `claude` dans un dossier projet, puis décrire une idée : le skill `brainstorming` démarre.
2. `/ponytail-help` pour voir les modes de sobriété.
3. `~/dev/saas-starter-kit/tools/init-project.sh` dans un dossier vide.
