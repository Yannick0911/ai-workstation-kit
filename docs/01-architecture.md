# 01. Architecture et philosophie

## L'idée en une phrase

L'humain garde le rôle d'**orchestrateur** (décisions, idées, validation) ; l'agent IA exécute ; un **harness** de règles, de plugins et de garde-fous rend cette exécution fiable, sûre et reproductible.

## Les trois couches

```
┌────────────────────────────────────────────────────────────┐
│ 1. AGENT         Claude Code (CLI ou extension VS Code)    │
│    qui exécute   build, refactor, audit                    │
├────────────────────────────────────────────────────────────┤
│ 2. HARNESS       plugins (superpowers, ponytail)           │
│    comment       skills (impeccable, gsap, prompt-master…) │
│                  règles  (.claude/rules/*.md)              │
├────────────────────────────────────────────────────────────┤
│ 3. CONTRÔLE      gitleaks + pre-commit, permissions.deny,  │
│    garde-fous    sandbox, "Porte 1", suivi des coûts       │
└────────────────────────────────────────────────────────────┘
```

### Couche 1 : l'agent

**Claude Code**, en terminal (`claude`) ou via l'extension VS Code. Il lit les règles du projet dans `.claude/rules/` et les instructions de `CLAUDE.md` à la racine : ce sont les deux mécanismes de mémoire qui rendent son comportement reproductible d'un projet à l'autre.

### Couche 2 : le harness

- **superpowers** impose une méthode : *brainstorming* avant toute création, *writing-plans* avant d'écrire du code, TDD, revue de code, vérification avant de déclarer « terminé ».
- **ponytail** est le contrepoids : il force la solution minimale (bibliothèque standard avant dépendance, une ligne avant cinquante). Il réduit la dette et le coût en tokens.
- **Skills de design** (impeccable, gsap-*, frontend-design, ui-ux-pro-max, direction-artistique-premium) donnent à l'agent un vocabulaire et des méthodes pour éviter les rendus génériques.
- **Règles** (`.claude/rules/`) : onze fichiers numérotés. Les règles de design ne se chargent que lorsque des fichiers d'interface sont concernés (en-tête `paths:`), pour économiser du contexte. Détail : [03-starter-kit.md](03-starter-kit.md).
- **prompt-master** : quand tu dois écrire un prompt pour un autre outil, ce skill le structure.

### Couche 3 : le contrôle

Voir [04-securite.md](04-securite.md). En résumé : aucun secret commité (gitleaks en pre-commit), l'agent ne peut pas lire `.env` ni les clés, pas de push automatique, et un contrôle objectif de qualité (« Porte 1 ») avant de considérer un build comme livrable.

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
   ▼  superpowers:writing-plans → TDD → implémentation
build
   │
   ▼  porte1-check.sh (build, lint, sécurité, rendu navigateur)
   ▼  visual-check.sh (captures Playwright, erreurs console)
   ▼  audit contre 10-security / 15-privacy / 20-launch + /impeccable audit
livraison
```

## Pourquoi ces choix

- **Règles en fichiers numérotés plutôt qu'un gros prompt** : chargement automatique, versionnable, modifiable par morceaux.
- **impeccable installé par projet, pas globalement** : son état (PRODUCT.md, DESIGN.md) est propre à chaque projet.
- **Pas de skill « always-on » en doublon** : évite les conflits entre skills de design qui donnent des consignes contradictoires.
- **Stack figée pour les vitrines** : Next.js (App Router) + TypeScript + Tailwind + GSAP + Three.js, pnpm. Moins de choix = plus de cohérence entre projets.

## Ce que tu peux changer sans casser le reste

La stack (Next.js → Astro, Vite…, via `rules-extensions/`), le cadre légal, ton profil de goût, les skills de design. Ce qu'il vaut mieux garder : la discipline commit/tests/gitleaks et l'interdiction du push automatique.
