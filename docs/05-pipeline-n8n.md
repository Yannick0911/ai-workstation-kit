# 05. Pipeline n8n (optionnel, avancé)

> À installer en dernier, une fois le reste maîtrisé. Il fait exécuter des commandes par un worker : lis la section Risques avant de l'activer.

## But

Orchestrer de bout en bout la production d'un site client : récupérer le brief, extraire les sources d'inspiration, construire avec Claude en tâche de fond, contrôler objectivement le résultat (Porte 1), enregistrer la livraison et le coût. n8n sert de chef d'orchestre ; tous les scripts sont dans `tools/n8n-*.sh`.

## Pièces

| Pièce | Rôle |
|---|---|
| `n8n/workflow-pipeline.json` | Workflow principal à importer dans n8n |
| `n8n/workflow-erreur.json` | Workflow de gestion d'erreur |
| `tools/n8n-init-project.sh <slug>` | Crée `~/dev/<slug>` depuis le kit (règles, skills impeccable, dépôt git). Relançable sans risque |
| `tools/n8n-extract-inputs.sh start/status/wait` | Extraction des sources (site client, inspirations) en tâche de fond |
| `tools/n8n-build.sh write-brief/prompt/run/status/wait` | Écrit `BRIEF_INITIAL.md`, assemble le prompt de build, lance `claude -p` sandboxé en arrière-plan |
| `tools/n8n-porte1.sh start/status/wait` | Contrôle technique objectif via Claude sandboxé |
| `tools/n8n-ledger.sh show/add` | Journal des coûts (build, Porte 1) |
| `tools/n8n-register-delivery.sh <slug>` | Enregistre la livraison dans `LIVRES.md` (registre anti-clone) |
| `tools/n8n-systemd-worker.sh` | Worker qui exécute des fichiers `.job` posés par n8n (contourne l'authentification de `agy` sous SSH) |
| `tools/n8n-sandbox-settings.json` | Profil sandbox des exécutions de fond |

Convention des scripts `start/status/wait` : `start` lance et rend la main, `status` affiche l'état en JSON, `wait` attend la fin. L'état vit dans `~/.local/state/n8n-pipeline/<slug>/`.

## Installation

1. n8n : `npx n8n` pour essayer, ou Docker (`docker run -it --rm -p 5678:5678 -v n8n_data:/home/node/.n8n docker.n8n.io/n8nio/n8n`). Données dans `~/.n8n/` (ne jamais les versionner).
2. Importer `workflow-pipeline.json` et `workflow-erreur.json` (menu *Import from file*).
3. **Remplacer les valeurs propres à l'auteur** dans le workflow : l'identité Git des commits (nœud concerné, champ `name`/email), les identifiants de la source de briefs (l'auteur utilise Notion), l'hôte SSH. Les *credentials* n8n ne sont pas dans l'export : recrée les tiens dans n8n.
4. Vérifier que `claude` est dans le PATH du shell que n8n utilise (les scripts chargent nvm et `~/.local/bin` eux-mêmes).
5. Test à blanc : lancer `tools/n8n-build.sh prompt <slug> ...` ne fait qu'afficher le prompt (aucun agent lancé).

## Risques

- Le worker `.job` exécute `bash -c` sur le contenu des fichiers de sa file d'attente : protège le dossier `~/.local/state/n8n-queue` (droits utilisateur uniquement) et n'expose jamais n8n sur Internet sans authentification.
- Un build de fond consomme des tokens : consulte le ledger (`n8n-ledger.sh show`). Un run de l'auteur a coûté plusieurs dollars et heurté la limite de session ; prévois un plafond.
- Les agents de fond tournent avec `n8n-sandbox-settings.json` : ne l'assouplis pas sans comprendre chaque ligne ([04-securite.md](04-securite.md)).
