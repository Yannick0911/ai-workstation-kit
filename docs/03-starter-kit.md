# 03. Le starter kit

Le starter kit (dépôt privé séparé, voir [07-depots-git.md](07-depots-git.md#e-ce-qui-nest-pas-sur-git-public--le-starter-kit-de-lauteur)) est un **gabarit réutilisable**, pas une application. Une fois installé (`~/dev/saas-starter-kit`), il fournit les règles, skills et outils copiés dans chaque nouveau projet.

## Contenu

```
saas-starter-kit/
├── .agents/rules/         11 fichiers de règles (voir ci-dessous)
├── .claude/skills/        impeccable, gsap-*, frontend-design, ui-ux-pro-max, direction-artistique-premium
├── .claude/agents/        4 sous-agents impeccable
├── .pre-commit-config.yaml   hook gitleaks
├── rules-extensions/      extensions de règles par stack (à créer au fil des besoins)
├── tools/                 scripts d'init, d'extraction, de contrôle, n8n
├── motion-kit/            composants de mouvement + banc d'essai Next.js
├── docs/                  plans, templates de brief, exemples de DESIGN.md
└── n8n/                   workflows n8n exportés
```

## Les règles (`.agents/rules/`)

| Fichier | Sujet |
|---|---|
| `00-code-quality-core.md` | Qualité stack-agnostique : CI, migrations, observabilité |
| `05-ai-agent-safety.md` | Risques propres au code généré par IA : dépendances hallucinées (*slopsquatting*), injection de prompt, niveaux d'autonomie, test RLS obligatoire |
| `10-security-checklist.md` | OWASP Top 10:2025 + API Top 10, Argon2id, BOLA, CORS, webhooks, en-têtes HTTP, supply chain |
| `15-privacy-legal-checklist.md` | Loi ivoirienne 2013-450 / ARTCI + RGPD |
| `20-launch-checklist.md` | Lancement, SEO, Core Web Vitals, accessibilité WCAG 2.2 AA |
| `25-project-conventions.md` | Registre de ports partagé, standard anti-emoji dans l'UI |
| `30-web-design-workflow.md` | Reverse engineering de sites de référence, bibliothèques DESIGN.md, vérification visuelle |
| `35-premium-feel-checklist.md` | Ressenti premium, composants, copywriting, direction artistique |
| `40-motion-vitrine-premium.md` | Standard de mouvement, 8 recettes d'animation pour vitrines |
| `45-tendances-design-2026.md` | 15 techniques de design 2026, palettes, direction anti-IA |
| `50-audits-et-esthetique-validee.md` | Séparation audit technique / esthétique validée |

## Fichiers à personnaliser

| Fichier | Pourquoi |
|---|---|
| `15-privacy-legal-checklist.md` | Cadre légal de la Côte d'Ivoire. Remplace par celui de ton pays |
| `25-project-conventions.md` et `~/dev/PORTS.md` | Le registre de ports liste les projets de l'auteur. Crée le tien, vide |
| `.claude/skills/direction-artistique-premium/references/JUGE_YANNICK.md` | Profil de goût artistique de l'auteur, utilisé comme « juge » dans la boucle de critique visuelle. Écris le tien |
| `tools/INIT_TEMPLATE.md` | Consignes d'init : remplace le nom de compte GitHub par le tien |
| `docs/exemples/`, `docs/INVENTAIRE_SCENES.md` | Exemples tirés de projets de l'auteur, à titre d'inspiration |

## Séquence d'un nouveau projet

**Méthode automatique** (recommandée) :
```bash
mkdir mon-projet && cd mon-projet
~/dev/saas-starter-kit/tools/init-project.sh                    # SaaS
~/dev/saas-starter-kit/tools/init-project.sh https://site-inspiration.com   # vitrine premium
```
Le script : scaffold Next.js 14 (App Router, TypeScript, Tailwind, pnpm), installe GSAP/Three.js, copie `.agents/rules/`, crée `.gitignore`, `.env.example`, `.claude/settings.json` (deny list), `PROJECT_STATUS.md`, `<nom>_INIT.md`, installe le hook gitleaks, lance `npx impeccable install`, fait le commit initial. Avec une URL, il extrait aussi le design system du site d'inspiration (Playwright) dans `<nom>_BLUEPRINT.md`.

**Puis, dans l'agent** :
1. Ouvre le dossier dans Claude Code ou Antigravity.
2. `/impeccable init`.
3. Décris l'idée en langage naturel et laisse `brainstorming` poser ses questions avant tout code.
4. Avant la mise en production : audit contre `10-security`, `15-privacy`, `20-launch` + `/impeccable audit`.

**Méthode manuelle** : `git init`, copier `.agents/rules/`, ajouter une extension de stack dans `rules-extensions/`, `npx impeccable install`.

## Projet déjà commencé

Fais d'abord un **audit de baseline** (secrets déjà commités, RLS en place ou non, dépendances installées) avant d'appliquer les règles, pour ne pas confondre dette existante et travail nouveau. Utilise `/impeccable document` au lieu de `init`.

## Outils (`tools/`)

| Script | Rôle |
|---|---|
| `init-project.sh` | Initialise le dossier courant (voir ci-dessus) |
| `new-premium-project.sh <nom>` | Crée un nouveau dossier de vitrine premium |
| `extract-site.sh <url>` | Extrait un site de référence vers `~/dev/extractions/<slug>_<date>/` sans jamais écraser |
| `extract-design-system/` | Extracteur Playwright (design tokens, motion) ; `npm ci` requis |
| `porte1-check.sh` | Contrôle objectif : build, qualité, sécurité, rendu navigateur → `.porte1/verdict.txt` |
| `porte1-static-guard.sh` | Garde statique associé |
| `visual-check.sh` | Serveur local + captures (scroll, mobile) + erreurs console et d'hydratation |
| `gout-extract.py`, `gout-verify.py`, `blueprint-to-designmd.py` | Extraction du « goût » et conversion de blueprint en DESIGN.md |
| `convert-video-to-frames.sh`, `video-ingest.sh` | Vidéo vers images de référence |
| `instagram_downloader.js` | Récupère les assets d'un profil via miroir tiers (peut échouer, c'est géré) |
| `n8n-*.sh` | Pipeline n8n, voir [05-pipeline-n8n.md](05-pipeline-n8n.md) |

Les scripts chargent nvm eux-mêmes (un shell non interactif n'a pas toujours le bon PATH) et supposent que le kit est dans `~/dev/saas-starter-kit`.

## Motion kit

`motion-kit/` contient des scènes de mouvement standardisées (React + GSAP, shaders avec repli sans WebGL) et un banc d'essai Next.js pour les valider (zéro erreur console, zéro WebGL sur mobile). Lance-le avec `cd motion-kit/banc-essai && npm ci && npm run dev`.
