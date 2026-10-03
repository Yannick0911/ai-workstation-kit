# 08. Optimisation des tokens et observabilité

Évaluation d'outils candidats face au harness existant (superpowers + ponytail + règles + deny lists). Principe appliqué : **n'ajouter que ce qui apporte une capacité nouvelle**, sans doublon ni conflit avec l'existant.

## Verdicts

| Outil | Dépôt | Verdict | Raison |
|---|---|---|---|
| **ccusage** | [ryoppippi/ccusage](https://github.com/ryoppippi/ccusage) | **Installé** | Lit les logs locaux (aucune clé API) et chiffre l'usage par jour, session, modèle et fenêtre de 5 h. Couvre Claude Code **et** Antigravity. Complète le ledger n8n et prévient les limites de session |
| **Graphify** | [safishamsi/graphify](https://github.com/safishamsi/graphify) | **Installé** | Capacité nouvelle : graphe de connaissances d'un code (AST local, sans LLM). Réduit l'exploration à l'aveugle sur gros projets et projets existants (« baseline d'audit »). Supporte Claude Code et Antigravity |
| **RTK** | [rtk-ai/rtk](https://github.com/rtk-ai/rtk) | **Optionnel** | Compresse les sorties Bash de 60 à 90 %. Mais il réécrit chaque commande via un hook PreToolUse : interaction à tester avec les règles `deny` (`Bash(git push *)`) et les scripts qui lisent des sorties brutes (`porte1-check.sh`). À essayer sur un projet jetable d'abord |
| **Caveman** | [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) | Écarté | Réponses télégraphiques : en conflit avec le style pédagogique détaillé demandé dans `CONTEXT`. Ponytail couvre déjà la sobriété du code. Utile seulement pour des agents de fond (pipeline n8n) où personne ne lit la prose |
| **Karpathy skills** | [multica-ai/andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills) (anciennement forrestchang) | Écarté | Quatre principes (réfléchir avant de coder, simplicité, changements chirurgicaux, objectifs vérifiables) déjà couverts par ponytail et superpowers (brainstorming, vérification avant complétion) |
| **Obsidian skills** | [kepano/obsidian-skills](https://github.com/kepano/obsidian-skills) | Écarté | Utile seulement si tu utilises Obsidian comme second cerveau. Rien dans ce harness n'en dépend |
| **Claude Code tips** | [ykdojo/claude-code-tips](https://github.com/ykdojo/claude-code-tips) | Lecture | 45 conseils, script de status line, plugin `dx`. Aucune installation requise |

À réévaluer si ton usage change : Caveman si tu lances beaucoup d'agents de fond ; Obsidian si tu montes une base de connaissances ; RTK une fois la facture de tokens identifiée comme un problème (ccusage te le dira).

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

**À ne pas faire sans comprendre** : `graphify install` (et `graphify hook install`) modifient la configuration de l'agent : création/édition de `CLAUDE.md`, hooks PreToolUse, hooks git post-commit. Lance-les projet par projet, en connaissance de cause, jamais en global d'emblée. Pour Antigravity : `graphify antigravity install`.

**Données** : le code est analysé localement (tree-sitter). Seuls docs, PDF et images passent par un modèle (via ton agent, ou une clé API pour `graphify extract`). Les requêtes sont journalisées dans `~/.cache/graphify-queries.log`.

## RTK (si tu veux l'essayer)

```bash
# binaire : voir les releases de https://github.com/rtk-ai/rtk, ou cargo install --git https://github.com/rtk-ai/rtk
rtk gain        # économies mesurées
rtk discover    # commandes où il aurait économisé
```

Teste d'abord **sans** le hook automatique, en préfixant à la main (`rtk git status`). N'active le hook global qu'après avoir vérifié qu'un `git push` reste bloqué par tes règles `deny`.
