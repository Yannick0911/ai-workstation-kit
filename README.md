# AI Workstation Kit

Environnement de travail complet pour construire des **SaaS, applications web, sites vitrines et autres solutions digitales avec des agents IA**. Il combine **Claude Code** et **Gemini dans Antigravity**, un harness de règles et de garde-fous, un starter kit réutilisable, des plugins, des skills, des outils d'automatisation et un pipeline n8n.

Ce dépôt sert à reproduire cet environnement sur une autre machine, avec Claude comme installateur.

> **Si tu es Claude** : lis [INSTALL_FOR_CLAUDE.md](INSTALL_FOR_CLAUDE.md) et suis-le à la lettre. Ce fichier est aussi chargé automatiquement via [CLAUDE.md](CLAUDE.md).
>
> **Si tu es un humain** : lis ce README (5 minutes), puis lance Claude Code dans le dossier cloné et dis-lui : *« Installe-moi cet environnement en suivant ce dépôt. »*

---

## Démarrage rapide

```bash
gh auth login                       # une fois, pour accéder au dépôt privé
gh repo clone <PROPRIETAIRE>/ai-workstation-kit ~/ai-workstation-kit
cd ~/ai-workstation-kit
claude                              # puis : "Installe-moi cet environnement"
```

Sans Claude, tu peux lancer toi-même le script :

```bash
./scripts/install.sh      # idempotent : ne réécrase jamais l'existant
./scripts/doctor.sh       # vérifie que tout est en place
```

---

## Ce que contient l'environnement

| Couche | Outil | Rôle |
|---|---|---|
| **Agents** | Claude Code (CLI + extension IDE) | Agent principal d'exécution, orchestration, build |
| | Gemini dans Antigravity (`agy`) | Second agent : assets visuels, refontes, exécution côté IDE |
| **IDE** | Antigravity IDE (fork VS Code) | Éditeur agentique, browser subagent pour la vérification visuelle |
| **Méthode** | plugin **superpowers** | Cycle SDLC discipliné : brainstorm → plan → TDD → review → vérification |
| **Sobriété** | plugin **ponytail** | Anti-sur-ingénierie : la solution la plus simple qui marche |
| **Design** | skill **impeccable** | Design anti « AI slop », audit, polish (installé par projet) |
| | skills **gsap-\***, **frontend-design**, **ui-ux-pro-max**, **direction-artistique-premium** | Animation, direction artistique, vitrines premium |
| **Prompts** | skill **prompt-master** | Génère des prompts optimisés par outil cible |
| **Règles (harness)** | `.agents/rules/` (11 fichiers) | Qualité, sécurité, IA, RGPD/ARTCI, lancement, design, motion |
| **Sécurité** | gitleaks + pre-commit | Aucun secret ne part dans un commit |
| | `permissions.deny` par projet | L'agent ne lit jamais `.env`, clés, `node_modules`, etc. |
| **Automatisation** | scripts `tools/` + pipeline **n8n** | Init de projet, extraction de design, contrôles « Porte 1 », build orchestré |
| **Coûts & contexte** | **ccusage**, **Graphify** | Suivi des tokens/coûts ; graphe de connaissances du code. Évaluation des alternatives : [docs/08](docs/08-optimisation-et-observabilite.md) |
| **MCP** | GitHub MCP server (Antigravity), `ponytail-mcp` | Voir [docs/02-outils-et-plugins.md](docs/02-outils-et-plugins.md) |

Détails, pourquoi chaque choix, et comment ils s'articulent : [docs/01-architecture.md](docs/01-architecture.md).

---

## Structure du dépôt

```
ai-workstation-kit/
├── README.md                 ← tu es ici
├── CLAUDE.md                 ← fait charger le runbook par Claude Code
├── INSTALL_FOR_CLAUDE.md     ← procédure pas à pas destinée à Claude
├── docs/
│   ├── 01-architecture.md        philosophie, rôles de chaque agent, flux de travail
│   ├── 02-outils-et-plugins.md   chaque outil : rôle, install, vérification, MCP
│   ├── 03-starter-kit.md         le starter kit et la séquence d'un nouveau projet
│   ├── 04-securite.md            garde-fous, permissions, secrets, sandbox
│   ├── 05-pipeline-n8n.md        pipeline de build automatisé
│   ├── 06-depannage.md           problèmes connus et solutions
│   ├── 07-depots-git.md          TOUS les dépôts tiers à télécharger (sources, commits)
│   └── 08-optimisation-et-observabilite.md   ccusage, Graphify, RTK… évalués
├── config/                   ← configurations d'exemple, sans aucun secret
│   ├── claude-settings.example.json
│   ├── claude-project-settings.example.json
│   ├── antigravity-config.example.json
│   ├── GEMINI.md.example
│   ├── CONTEXT.template.md
│   └── extensions.txt
├── scripts/
│   ├── install.sh            ← installation idempotente
│   └── doctor.sh             ← diagnostic
```

Le starter kit de l'auteur et les skills tiers ne sont pas copiés ici : ils sont téléchargés depuis leurs dépôts (voir [docs/07-depots-git.md](docs/07-depots-git.md)).

---

## Principes à connaître avant d'installer

1. **Rien n'est écrasé.** Si un fichier de configuration existe déjà chez toi, Claude te montre la différence et fusionne, il ne remplace pas.
2. **Aucun secret dans ce dépôt.** Tu devras créer tes propres comptes et clés (GitHub, Anthropic, Google/Antigravity, éventuellement Supabase, Vercel, etc.). Les fichiers d'exemple ne contiennent que des valeurs neutres.
3. **Adapte, ne copie pas aveuglément.** Quelques fichiers reflètent le contexte de l'auteur (droit ivoirien et ARTCI, registre de ports, profil de goût artistique). Ils sont signalés dans [docs/03-starter-kit.md](docs/03-starter-kit.md#fichiers-à-personnaliser).
4. **Le harness est volontairement strict.** Pas de `git push` automatique, commits à titre clair, tests, scan de secrets. C'est ce qui rend l'autonomie des agents supportable.

---

## Prérequis

- Linux (Ubuntu/Debian testé). macOS fonctionne en adaptant `apt` en `brew`. Sous Windows, passe par WSL2.
- Un compte **GitHub** et le CLI `gh`.
- Un abonnement ou une clé **Anthropic** pour Claude Code.
- Un compte **Google** pour Antigravity / Gemini.
- Environ 3 Go de disque (Node, Playwright/Chromium, dépendances du kit). Docker est optionnel.

---

## Licence et crédits

Les plugins et skills tiers gardent leur licence d'origine : [obra/superpowers](https://github.com/obra/superpowers), [DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail), [nidhinjs/prompt-master](https://github.com/nidhinjs/prompt-master) (MIT), impeccable, GSAP skills. La liste complète des dépôts, avec les commits utilisés par l'auteur, est dans [docs/07-depots-git.md](docs/07-depots-git.md).
