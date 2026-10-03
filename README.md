# AI Workstation Kit

Environnement de travail pour construire des **SaaS, applications web, sites vitrines et autres solutions digitales avec Claude Code** (CLI ou extension VS Code). Il combine un harness de règles et de garde-fous, un starter kit réutilisable, des plugins, des skills, des outils d'extraction et de contrôle.

Ce dépôt est **agnostique** : il ne contient aucun projet ni aucune donnée personnelle de son auteur. Il sert à reproduire l'environnement sur ta machine et à l'utiliser pour tes propres projets, avec Claude comme installateur.

> **Si tu es Claude** : lis [INSTALL_FOR_CLAUDE.md](INSTALL_FOR_CLAUDE.md) et suis-le à la lettre. Il est aussi chargé automatiquement via [CLAUDE.md](CLAUDE.md).
>
> **Si tu es un humain** : lis ce README (5 minutes), puis lance Claude Code dans le dossier cloné et dis-lui : *« Installe-moi cet environnement en suivant ce dépôt. »*

---

## Démarrage rapide

```bash
gh auth login                       # une fois, pour accéder aux dépôts privés
gh repo clone Yannick0911/ai-workstation-kit ~/ai-workstation-kit
cd ~/ai-workstation-kit
claude                              # ou ouvre le dossier dans VS Code avec l'extension Claude Code
                                    # puis : "Installe-moi cet environnement"
```

Sans Claude, tu peux lancer toi-même :

```bash
./scripts/install.sh      # idempotent : ne réécrase jamais l'existant
./scripts/doctor.sh       # vérifie que tout est en place
```

---

## Ce que contient l'environnement

| Couche | Outil | Rôle |
|---|---|---|
| **Agent** | Claude Code (CLI ou extension VS Code) | Agent d'exécution : build, refactor, audit |
| **Méthode** | plugin **superpowers** | Cycle SDLC discipliné : brainstorm → plan → TDD → review → vérification |
| **Sobriété** | plugin **ponytail** | Anti-sur-ingénierie : la solution la plus simple qui marche |
| **Design** | skill **impeccable** | Design anti « AI slop », audit, polish (installé par projet) |
| | skills **gsap-\***, **frontend-design**, **ui-ux-pro-max**, **direction-artistique-premium** | Animation, direction artistique, vitrines premium |
| **Prompts** | skill **prompt-master** | Génère des prompts optimisés par outil cible |
| **Règles (harness)** | `.claude/rules/` (11 fichiers, dans le starter kit) | Qualité, sécurité, IA, conformité, lancement, design, motion |
| **Sécurité** | gitleaks + pre-commit | Aucun secret ne part dans un commit |
| | `permissions.deny` par projet | L'agent ne lit jamais `.env`, clés, `node_modules`, etc. |
| **Outils** | scripts `tools/` du kit | Init de projet, extraction de design d'un site de référence, contrôles « Porte 1 », captures visuelles |
| **Coûts & contexte** | **ccusage**, **Graphify** | Suivi des tokens/coûts ; graphe de connaissances du code ([docs/07](docs/07-optimisation-et-observabilite.md)) |

Détails et justification des choix : [docs/01-architecture.md](docs/01-architecture.md).

---

## Structure du dépôt

```
ai-workstation-kit/
├── README.md                 ← tu es ici
├── CLAUDE.md                 ← fait charger le runbook par Claude Code
├── INSTALL_FOR_CLAUDE.md     ← procédure pas à pas destinée à Claude
├── docs/
│   ├── 01-architecture.md        philosophie, couches, flux de travail
│   ├── 02-outils-et-plugins.md   chaque outil : rôle, install, vérification, MCP
│   ├── 03-starter-kit.md         le starter kit et la séquence d'un nouveau projet
│   ├── 04-securite.md            garde-fous, permissions, secrets, sandbox
│   ├── 05-depannage.md           problèmes connus et solutions
│   ├── 06-depots-git.md          TOUS les dépôts tiers à télécharger (sources, commits)
│   └── 07-optimisation-et-observabilite.md   ccusage, Graphify, RTK… évalués
├── config/                   ← configurations d'exemple, sans aucun secret
│   ├── claude-settings.example.json
│   ├── claude-project-settings.example.json
│   ├── sandbox-settings.example.json
│   ├── CONTEXT.template.md
│   └── extensions.txt
└── scripts/
    ├── install.sh            ← installation idempotente
    └── doctor.sh             ← diagnostic
```

Le **starter kit** (règles, skills, outils, motion kit) est un dépôt privé séparé, cloné par `install.sh` dans `~/dev/saas-starter-kit`. Les skills tiers sont téléchargés depuis leurs dépôts officiels ([docs/06-depots-git.md](docs/06-depots-git.md)).

---

## Principes

1. **Rien n'est écrasé.** Si un fichier de configuration existe déjà chez toi, Claude te montre la différence et fusionne.
2. **Aucun secret dans ce dépôt.** Crée tes propres comptes et clés (GitHub, Anthropic, éventuellement Supabase, Vercel…). Les exemples ne contiennent que des valeurs neutres.
3. **Adapte à ta situation.** Le cadre légal (`15-privacy-legal-checklist.md`), le profil de goût artistique (`JUGE.md`) et ton profil (`CONTEXT.template.md`) sont des **gabarits à remplir**. Détail : [docs/03-starter-kit.md](docs/03-starter-kit.md#à-personnaliser).
4. **Le harness est volontairement strict** : pas de `git push` automatique, commits à titre clair, tests, scan de secrets. C'est ce qui rend l'autonomie de l'agent supportable.

---

## Prérequis

- Linux (Ubuntu/Debian testé). macOS : remplace `apt` par `brew`. Windows : WSL2.
- Compte **GitHub** et CLI `gh`.
- Abonnement ou clé **Anthropic** pour Claude Code.
- VS Code (optionnel) avec l'extension Claude Code.
- Environ 3 Go de disque (Node, Playwright/Chromium, dépendances). Docker est optionnel.

---

## Licence et crédits

Plugins et skills tiers : licence d'origine ([obra/superpowers](https://github.com/obra/superpowers), [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), [nidhinjs/prompt-master](https://github.com/nidhinjs/prompt-master), impeccable, GSAP skills…). Liste complète avec versions : [docs/06-depots-git.md](docs/06-depots-git.md).
