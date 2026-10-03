# 03. Le starter kit

Le starter kit est un **gabarit réutilisable**, pas une application. C'est un dépôt privé séparé (URL dans [06-depots-git.md](06-depots-git.md#e-le-starter-kit)), cloné par `install.sh` dans `~/dev/saas-starter-kit`. Il est agnostique : tu l'utilises pour **tes** projets.

## Contenu

```
saas-starter-kit/
├── .claude/rules/         11 fichiers de règles (chargés automatiquement par Claude Code)
├── .claude/skills/        impeccable, gsap-*, frontend-design, ui-ux-pro-max, direction-artistique-premium
├── .claude/agents/        4 sous-agents impeccable
├── .pre-commit-config.yaml   hook gitleaks
├── rules-extensions/      extensions de règles par stack (à créer au fil des besoins)
├── tools/                 scripts d'init, d'extraction, de contrôle
├── motion-kit/            composants de mouvement + banc d'essai Next.js
└── docs/exemples/         exemples de fichiers DESIGN.md
```

## Les règles (`.claude/rules/`)

Claude Code charge tout fichier de ce dossier. Les règles `30`, `35`, `40` et `45` (design et motion) portent un en-tête `paths:` : elles ne se chargent que si des fichiers d'interface (`.tsx`, `.css`, `.html`…) sont concernés. Les autres sont toujours actives (environ 50 Ko au total) : si le coût de contexte te gêne, ajoute le même en-tête `paths:` à celles dont tu n'as pas besoin en permanence.

| Fichier | Sujet |
|---|---|
| `00-code-quality-core.md` | Qualité stack-agnostique : CI, migrations, observabilité, `PROJECT_STATUS.md` |
| `05-ai-agent-safety.md` | Risques propres au code généré : dépendances hallucinées (*slopsquatting*), injection de prompt, niveaux d'autonomie, test RLS obligatoire |
| `10-security-checklist.md` | OWASP Top 10:2025 + API Top 10, Argon2id, BOLA, CORS, webhooks, en-têtes HTTP, supply chain |
| `15-privacy-legal-checklist.md` | Confidentialité : gabarit pour ta juridiction + exemples (Côte d'Ivoire, RGPD) |
| `20-launch-checklist.md` | Lancement, SEO, Core Web Vitals, accessibilité WCAG 2.2 AA |
| `25-project-conventions.md` | Registre de ports partagé, standard anti-emoji dans l'UI |
| `30-web-design-workflow.md` | Reverse engineering de sites de référence, bibliothèques DESIGN.md, vérification visuelle |
| `35-premium-feel-checklist.md` | Ressenti premium, composants, copywriting, direction artistique |
| `40-motion-vitrine-premium.md` | Standard de mouvement, 8 recettes d'animation pour vitrines |
| `45-tendances-design-2026.md` | Techniques de design 2026, palettes, direction anti-IA |
| `50-audits-et-esthetique-validee.md` | Séparation audit technique / esthétique validée |

## À personnaliser

| Élément | Action |
|---|---|
| `15-privacy-legal-checklist.md` | Complète le gabarit avec la loi, l'autorité et les obligations du pays de **tes utilisateurs** ; supprime les exemples inutiles |
| `10-security-checklist.md`, section mobile money | Régionale (Afrique de l'Ouest) : garde-la seulement si elle te concerne, sinon garde le pattern (fallback, idempotence) |
| `.claude/skills/direction-artistique-premium/references/JUGE.md` | Gabarit vide : écris ton profil de goût (le skill le lit comme « juge » de la boucle de critique visuelle) |
| `tools/INIT_TEMPLATE.md` | Renseigne ton profil et ton compte GitHub |
| `~/dev/PORTS.md` | Registre de ports local, créé vide par `install.sh` ; rempli au fil de tes projets |
| `~/dev/references-maison/` | Tes références visuelles : `INDEX.md` (captures) et `LIVRES.md` (registre des projets livrés, utilisé par la règle anti-clone du skill de direction artistique). Créés vides |

## Séquence d'un nouveau projet

**Méthode automatique** (recommandée) :
```bash
mkdir mon-projet && cd mon-projet
~/dev/saas-starter-kit/tools/init-project.sh                                # SaaS
~/dev/saas-starter-kit/tools/init-project.sh https://site-inspiration.com   # vitrine premium
```
Le script : scaffold Next.js 14 (App Router, TypeScript, Tailwind, pnpm), installe GSAP/Three.js, copie les règles dans `.claude/rules/`, crée `CLAUDE.md`, `.gitignore`, `.env.example`, `.claude/settings.json` (lectures sensibles refusées), `PROJECT_STATUS.md`, `<nom>_INIT.md`, installe le hook gitleaks, lance `npx impeccable install` et fait le commit initial. Avec une URL, il extrait aussi le design system du site d'inspiration (Playwright) dans `<nom>_BLUEPRINT.md`.

**Puis, dans Claude Code** :
1. Ouvre le dossier (terminal ou VS Code).
2. `/impeccable init`.
3. Décris ton idée en langage naturel et laisse `brainstorming` poser ses questions avant tout code.
4. Avant la mise en production : audit contre `10-security`, `15-privacy`, `20-launch` + `/impeccable audit`.

**Méthode manuelle** : `git init`, copier `.claude/rules/`, ajouter une extension de stack dans `rules-extensions/`, `npx impeccable install`.

## Projet déjà commencé

Fais d'abord un **audit de baseline** (secrets déjà commités, RLS en place ou non, dépendances installées) avant d'appliquer les règles, pour ne pas confondre dette existante et travail nouveau. Utilise `/impeccable document` au lieu de `init`. Graphify ([07](07-optimisation-et-observabilite.md)) aide à cartographier un code existant.

## Outils (`tools/`)

| Script | Rôle |
|---|---|
| `init-project.sh` | Initialise le dossier courant (voir ci-dessus) |
| `new-premium-project.sh <nom>` | Crée un nouveau dossier de vitrine premium |
| `extract-site.sh <url>` | Extrait un site de référence vers `~/dev/extractions/<slug>_<date>/` sans jamais écraser |
| `extract-design-system/` | Extracteur Playwright (design tokens, motion) ; `npm ci` requis |
| `porte1-check.sh`, `porte1-static-guard.sh` | Contrôle objectif : build, qualité, sécurité, rendu navigateur → `.porte1/verdict.txt` |
| `visual-check.sh` | Serveur local + captures (scroll, mobile) + erreurs console et d'hydratation |
| `gout-extract.py`, `gout-verify.py` | Extrait de tes sessions Claude Code tes corrections de goût (`GOUT_PROJECTS="a,b"` pour filtrer), puis les valide |
| `blueprint-to-designmd.py` | Convertit un blueprint d'extraction en `DESIGN.md` |
| `convert-video-to-frames.sh`, `video-ingest.sh` | Vidéo vers images de référence |
| `instagram_downloader.js` | Récupère des assets d'un profil via un miroir tiers (peut échouer) |

Les scripts chargent nvm eux-mêmes et supposent que le kit est dans `~/dev/saas-starter-kit`. Respecte le droit d'auteur et les conditions d'utilisation des sites que tu extrais.

## Motion kit

`motion-kit/banc-essai` : banc d'essai Next.js pour valider des scènes de mouvement (zéro erreur console, repli sans WebGL sur mobile). `cd motion-kit/banc-essai && npm ci && npm run dev`.
