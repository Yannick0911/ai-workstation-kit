# 01. Architecture et philosophie

## L'idée en une phrase

L'humain garde le rôle d'**orchestrateur** (décisions, idées, validation) ; les agents IA exécutent ; un **harness** de règles, de plugins et de garde-fous rend cette exécution fiable, sûre et reproductible.

## Les trois couches

```
┌────────────────────────────────────────────────────────────┐
│ 1. AGENTS        Claude Code        Gemini (Antigravity)   │
│    qui exécute   build, refactor    assets, refontes, IDE  │
├────────────────────────────────────────────────────────────┤
│ 2. HARNESS       plugins (superpowers, ponytail)           │
│    comment       skills (impeccable, gsap, prompt-master…) │
│                  règles  (.agents/rules/*.md)              │
├────────────────────────────────────────────────────────────┤
│ 3. CONTRÔLE      gitleaks + pre-commit, permissions.deny,  │
│    garde-fous    sandbox, "Porte 1", ledger de coûts       │
└────────────────────────────────────────────────────────────┘
```

### Couche 1 : les agents

| Agent | Où | Usage typique |
|---|---|---|
| **Claude Code** | terminal + extension IDE | Construction du code, refactors, audits, orchestration du pipeline |
| **Gemini** | Antigravity IDE (`agy`) | Génération d'images et de vidéos de référence, refontes créatives, vérification visuelle via le *browser subagent* |

Les deux lisent les mêmes règles : `.agents/rules/` (convention Antigravity) et `AGENTS.md` / `CLAUDE.md` à la racine des projets. `CLAUDE.md` contient simplement `@AGENTS.md`, ce qui garde **une seule source de vérité** pour les deux agents.

### Couche 2 : le harness

- **superpowers** impose une méthode : *brainstorming* avant toute création, *writing-plans* avant d'écrire du code, TDD, revue de code, vérification avant de déclarer « terminé ». C'est le plugin qui transforme « un agent qui code » en « un agent qui suit un processus ».
- **ponytail** est le contrepoids : il force la solution minimale (stdlib avant dépendance, une ligne avant cinquante). Il réduit la dette et le coût en tokens.
- **Skills de design** (impeccable, gsap-*, frontend-design, ui-ux-pro-max, direction-artistique-premium) donnent aux agents un vocabulaire et des méthodes de design pour éviter les rendus génériques.
- **Règles** (`.agents/rules/`) : onze fichiers numérotés, chargés à chaque session. Détail dans [03-starter-kit.md](03-starter-kit.md).
- **prompt-master** : quand l'humain doit écrire un prompt pour un autre outil, ce skill le structure.

### Couche 3 : le contrôle

Voir [04-securite.md](04-securite.md). En résumé : aucun secret commité (gitleaks en pre-commit), l'agent ne peut pas lire `.env` ni les clés, pas de push automatique, sandbox pour les exécutions non supervisées, et un contrôle objectif de qualité (« Porte 1 ») avant de considérer un build comme livrable.

## Flux de travail d'un projet

```
idée en langage naturel
   │
   ▼  superpowers:brainstorming (questions de cadrage)
spec validée
   │
   ▼  init-project.sh  (scaffold + règles + gitleaks + impeccable)
projet prêt
   │
   ▼  [vitrine] direction-artistique-premium → 3 directions → choix
   │            (+ génération d'assets par Gemini)
   ▼  superpowers:writing-plans → TDD → implémentation
build
   │
   ▼  porte1-check.sh (build, lint, sécurité, rendu navigateur)
   ▼  visual-check.sh (captures Playwright, erreurs console)
   ▼  audit contre 10-security / 15-privacy / 20-launch + /impeccable audit
livraison
```

## Pourquoi ces choix (décisions prises)

- **Règles en fichiers numérotés plutôt qu'un gros prompt** : chargement automatique, versionnable, modifiable par morceaux.
- **Un seul fichier de règles pour deux agents** (`@AGENTS.md`) : évite la dérive entre Claude et Gemini.
- **impeccable installé par projet, pas globalement** : son état (PRODUCT.md, DESIGN.md) est propre à chaque projet.
- **Pas de skill « always-on » en doublon** : `taste-skill` et les skills d'animation d'emilkowalski ne sont pas installés en permanence, pour éviter les conflits avec impeccable.
- **orca** et **loop-engineering** sont écartés pour l'instant, à réévaluer quand plusieurs projets clients tournent en parallèle.
- **Stack figée pour les vitrines** : Next.js (App Router) + TypeScript + Tailwind + GSAP + Three.js, gestionnaire pnpm. Moins de choix = plus de cohérence entre projets.

## Ce que tu peux changer sans casser le reste

La stack (Next.js → Astro, Vite…), le pays légal, le profil de goût, les skills de design. Ce qu'il vaut mieux garder : la discipline commit/tests/gitleaks, la séparation règles/agents, l'interdiction du push automatique.
