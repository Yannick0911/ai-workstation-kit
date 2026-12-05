# 07. Optimisation des tokens et observabilité

Évaluation d'outils candidats face au harness existant (superpowers + ponytail + règles + deny lists). Principe appliqué : **n'ajouter que ce qui apporte une capacité nouvelle**, sans doublon ni conflit avec l'existant.

## Verdicts

| Outil | Dépôt | Verdict | Raison |
|---|---|---|---|
| **ccusage** | [ryoppippi/ccusage](https://github.com/ryoppippi/ccusage) | **Installé** | Lit les logs locaux de Claude Code (aucune clé API) et chiffre l'usage par jour, session, modèle et fenêtre de 5 h. Prévient les limites de session et révèle où partent les tokens |
| **Graphify** | [safishamsi/graphify](https://github.com/safishamsi/graphify) | **Installé** | Capacité nouvelle : graphe de connaissances d'un code (AST local, sans LLM). Réduit l'exploration à l'aveugle sur gros projets et projets existants (« baseline d'audit »). Supporte Claude Code |
| **RTK** | [rtk-ai/rtk](https://github.com/rtk-ai/rtk) | **Optionnel** | Compresse les sorties Bash de 60 à 90 %. Mais il réécrit chaque commande via un hook PreToolUse : interaction à tester avec les règles `deny` (`Bash(git push *)`) et les scripts qui lisent des sorties brutes (`porte1-check.sh`). À essayer sur un projet jetable d'abord |
| **Caveman** | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Écarté | Réponses télégraphiques : en conflit avec le style pédagogique détaillé demandé dans `CONTEXT`. Ponytail couvre déjà la sobriété du code. Utile seulement pour des agents de fond (pipeline n8n) où personne ne lit la prose |
| **Karpathy skills** | [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) (anciennement forrestchang) | Écarté | Quatre principes (réfléchir avant de coder, simplicité, changements chirurgicaux, objectifs vérifiables) déjà couverts par ponytail et superpowers (brainstorming, vérification avant complétion) |
| **Obsidian skills** | [kepano/obsidian-skills](https://github.com/kepano/obsidian-skills) | Écarté | Utile seulement si tu utilises Obsidian comme second cerveau. Rien dans ce harness n'en dépend |
| **Claude Code tips** | [ykdojo/claude-code-tips](https://github.com/ykdojo/claude-code-tips) | Lecture | 45 conseils, script de status line, plugin `dx`. Aucune installation requise |
| **claude-code-setup** | plugin officiel (`anthropic-plugin-directory`) | **Installé** | Lecture seule : analyse un projet et recommande 1-2 MCP, hooks, skills, sous-agents. À lancer à chaque nouveau projet : « recommend automations for this project » |
| **claude-md-management** | plugin officiel (`anthropic-plugin-directory`) | **Installé** | `/revise-claude-md` en fin de session (capture les apprentissages), skill `claude-md-improver` pour auditer les CLAUDE.md. À la demande, zéro coût permanent |
| **book-to-skill** | [virgiliojr94/book-to-skill](https://github.com/virgiliojr94/book-to-skill) | **Installé** | Transforme PDF/EPUB/DOCX/dossier en skill par chapitres chargés à la demande. Dans `~/.claude/skills/`, deps dans un venv dédié (`env.PYTHON_BIN` de `~/.claude/settings.json`) ; docling et Calibre non installés |
| **Marketing skills** | [coreyhaines31/marketingskills](https://github.com/coreyhaines31/marketingskills) | **Par projet** | 7 sur 44 (`product-marketing`, `seo-audit`, `ai-seo`, `schema`, `copywriting`, `cro`, `site-architecture`) copiés dans le `.claude/skills/` des sites vitrines seulement. `product-marketing` d'abord : les autres lisent son `.agents/product-marketing.md` |
| **Repomix** | [yamadashy/repomix](https://github.com/yamadashy/repomix) | Optionnel | `npx repomix --compress` (Node ≥ 22) pour envoyer un dépôt entier à une IA web. Claude Code et Graphify couvrent l'usage courant |
| **Task Observer** | [rebelytics/one-skill-to-rule-them-all](https://github.com/rebelytics/one-skill-to-rule-them-all) | Optionnel | Observe les sessions pour améliorer les skills. Consigne permanente dans CLAUDE.md + journaux : seulement si `/revise-claude-md` ne suffit pas |
| **OmniRoute** | [diegosouzapw/OmniRoute](https://github.com/diegosouzapw/OmniRoute) | Optionnel, isolé | Routeur vers modèles non-Claude gratuits. Jamais en global, jamais avec un abonnement (interdit par les CGU Anthropic depuis 02/2026), jamais pour du code client sensible (fournisseurs gratuits sans garantie de confidentialité). Voir section dédiée |
| **claude-mem** | [thedotmack/claude-mem](https://github.com/thedotmack/claude-mem) | Écarté | Doublon de la mémoire native de Claude Code ; mémoire hébergée (cmem.ai) par défaut puis consomme le forfait ; jeton crypto associé |
| **Headroom** | [headroomlabs-ai/headroom](https://github.com/headroomlabs-ai/headroom) | Écarté | Proxy qui voit tout le trafic pour ~3 % d'économie réelle mesurée (rejeu de 614 M tokens, [codepointer](https://codepointer.dev/p/cutting-llm-token-costs-with-rtk)) |
| **Everything Claude Code** | [affaan-m/ECC](https://github.com/affaan-m/ECC) | Écarté | ~41 k tokens permanents par session, conflit avec superpowers/ponytail |
| **BMAD Method** | [bmad-code-org/BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD) | Écarté | Même cycle que superpowers, plus lourd ; deux méthodes en parallèle se contredisent |
| **Dify / Onyx / Flowise** | — | Écarté | Plateformes serveur ; n8n couvre déjà l'automatisation. Flowise archivé (08/2026) |
| **NotebookLM skill** | [PleasePrompto/notebooklm-skill](https://github.com/PleasePrompto/notebooklm-skill) | Écarté | Archivé (09/2026). book-to-skill couvre le besoin en local |

À réévaluer si ton usage change : Caveman si tu lances beaucoup d'agents de fond ; Obsidian si tu montes une base de connaissances ; RTK une fois la facture de tokens identifiée comme un problème (ccusage te le dira).

**Skills tiers** : lire `SKILL.md` et scripts avant toute copie. L'audit Snyk « ToxicSkills » (02/2026) a trouvé une faille critique dans 13,4 % des skills publiés.

## ccusage

Pas d'installation permanente : `npx` le télécharge à la demande (Node ≥ 20).

```bash
npx ccusage@latest daily                  # coût par jour et par modèle
npx ccusage@latest session                # par conversation
npx ccusage@latest blocks                 # fenêtres de 5 h (limites de session)
npx ccusage@latest daily --since 20261001 # filtrer par date
```

Un avertissement « Missing pricing for model_… » est normal pour un modèle encore absent de la table de prix : son coût est exclu du total.

## Graphify

Installation (sans `sudo`) avec `uv`, qui s'installe lui-même dans `~/.local/bin` :

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh     # installateur officiel de uv
export PATH="$HOME/.local/bin:$PATH"
uv tool install graphifyy                           # attention : deux "y"
graphify --help
```

Usage sans rien modifier à ta config :

```bash
cd mon-projet
graphify update .                       # graphe du code seulement, aucun LLM, ~secondes
graphify query "où est gérée l'authentification ?"
graphify explain "NomDuNoeud"
```

Résultat dans `graphify-out/` (`graph.json`, `graph.html` interactif, `GRAPH_REPORT.md`) : **ajoute `graphify-out/` au `.gitignore`**.

**À ne pas faire sans comprendre** : `graphify install` (et `graphify hook install`) modifient la configuration de l'agent : création/édition de `CLAUDE.md`, hooks PreToolUse, hooks git post-commit. Lance-les projet par projet, en connaissance de cause, jamais en global d'emblée.

**Données** : le code est analysé localement (tree-sitter). Seuls docs, PDF et images passent par un modèle (via ton agent, ou une clé API pour `graphify extract`). Les requêtes sont journalisées dans `~/.cache/graphify-queries.log`.

## RTK (si tu veux l'essayer)

```bash
# binaire : voir les releases de https://github.com/rtk-ai/rtk, ou cargo install --git https://github.com/rtk-ai/rtk
rtk gain        # économies mesurées
rtk discover    # commandes où il aurait économisé
```

Teste d'abord **sans** le hook automatique, en préfixant à la main (`rtk git status`). N'active le hook global qu'après avoir vérifié qu'un `git push` reste bloqué par tes règles `deny`.

## OmniRoute (optionnel, isolé)

En conteneur, version épinglée, écoute sur `127.0.0.1` seulement (rien d'exposé au réseau) :

```bash
V=$(gh api repos/diegosouzapw/OmniRoute/releases/latest --jq .tag_name | sed 's/^v//')
docker run -d --name omniroute --restart unless-stopped --stop-timeout 40 \
  -p 127.0.0.1:20128:20128 -v omniroute-data:/app/data diegosouzapw/omniroute:$V
```

Puis dans le tableau de bord `http://127.0.0.1:20128` : définir le mot de passe, créer une clé API OmniRoute, ajouter les fournisseurs (clés gratuites créées par toi). **Ne connecte aucun compte Claude/Codex/Copilot par OAuth** (CGU).

Usage, **une session à la fois**, jamais dans `~/.claude/settings.json` :

```bash
ANTHROPIC_BASE_URL=http://127.0.0.1:20128 ANTHROPIC_AUTH_TOKEN=<clé OmniRoute> claude
```

Cas d'usage raisonnables : tâches jetables, tests de modèles, agents de fond n8n peu sensibles. Pas pour le code client ni CoteAnalytics.

Désinstallation : `docker rm -f omniroute && docker volume rm omniroute-data`.
