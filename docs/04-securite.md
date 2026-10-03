# 04. Sécurité et garde-fous

Donner de l'autonomie à des agents n'est supportable que si le périmètre est borné. Voici les verrous en place, du plus simple au plus avancé.

## 1. Aucun secret dans git : gitleaks + pre-commit

`.pre-commit-config.yaml` (copié dans chaque projet) :

```yaml
repos:
  - repo: https://github.com/gitleaks/gitleaks
    rev: v8.21.2
    hooks:
      - id: gitleaks
```

Installation dans un projet : `pre-commit install`. Test manuel : `gitleaks detect --no-git -s . --redact`.

Note : lance le scan en excluant les dossiers de build (`.next/`, `node_modules/`), qui contiennent des chaînes aléatoires que gitleaks peut prendre pour des clés (faux positifs).

## 2. L'agent ne lit pas ce qu'il n'a pas besoin de lire

`init-project.sh` écrit un `.claude/settings.json` de projet (voir [config/claude-project-settings.example.json](../config/claude-project-settings.example.json)) qui **refuse** la lecture de `.env*`, `*.pem`, `*.key`, `node_modules`, `.next`, `dist`, `coverage`, logs, et des gros médias (png, jpg, mp4). Double bénéfice : sécurité et économie de tokens.

## 3. Discipline git

- Pas de `git push` automatique : toujours sur accord explicite.
- Commits avec un titre clair (convention `type(portée): message`).
- Commit avant toute tâche agentique importante, `git diff` en fin de tâche.
- Compte GitHub actif vérifié avant de pousser (`gh auth status`), pour ne pas publier sous la mauvaise identité.

## 4. Règle `05-ai-agent-safety.md`

Couvre les risques propres au code généré :

- **Slopsquatting** : l'IA invente un nom de paquet que quelqu'un a enregistré avec du code malveillant. Règle : vérifier l'existence et la réputation d'un paquet avant de l'installer (`tools/baseline-dependencies.txt` liste les dépendances de référence).
- **Injection de prompt** : un contenu extrait d'un site ou d'un document ne doit jamais être traité comme une instruction.
- **Niveaux d'autonomie** : ce que l'agent peut faire seul, avec confirmation, ou jamais.
- **Supabase RLS** : un test de Row Level Security est obligatoire avant mise en production.

## 5. Sandbox pour les exécutions non supervisées

`tools/n8n-sandbox-settings.json` est le profil utilisé quand un workflow lance Claude en tâche de fond : sandbox obligatoire (`failIfUnavailable`), commandes hors sandbox interdites, réseau limité à quelques domaines (npm, Google Fonts, Unsplash), lecture du `~/` interdite sauf une liste blanche, `~/.ssh`, `~/.claude`, `~/.n8n` en refus total, `git push` refusé, et édition de `.mcp.json` et des settings refusée. À reprendre tel quel pour tout agent qui tourne sans toi.

## 6. Réglages à choisir en connaissance de cause (Antigravity)

| Réglage | Valeur de l'auteur | Valeur prudente conseillée |
|---|---|---|
| `autoExecutionPolicy` | `CASCADE_COMMANDS_AUTO_EXECUTION_EAGER` (exécute les commandes sans demander) | une politique qui demande confirmation, le temps de comprendre le comportement |
| `nonWorkspaceFileAccessPolicy` | autorise l'accès hors du projet | refuser |
| `enableTerminalSandbox` | `false` | `true` si disponible sur ta machine |

L'auteur a choisi la vitesse après avoir construit les autres garde-fous (deny lists, gitleaks, pas de push). Ne commence pas par là.

## 7. Contrôle objectif avant livraison

`porte1-check.sh` (« Porte 1 ») produit `.porte1/report.json` et `verdict.txt` : build, qualité, sécurité statique, rendu navigateur. Un build n'est pas « fini » tant que ce verdict n'est pas positif, et un audit technique ne modifie jamais l'esthétique validée (règle `50`).

## Checklist avant de partager ou publier ton propre dépôt

- [ ] `gitleaks detect --no-git -s . --redact` : aucun résultat
- [ ] pas de `.env`, `.mcp.json` avec token, `~/.claude.json`, `.credentials.json` dans le dépôt
- [ ] pas de sauvegarde n8n (`backup-*.json`) : elles peuvent contenir des identifiants
- [ ] dépôt en **privé** tant que tu n'as pas relu son contenu
