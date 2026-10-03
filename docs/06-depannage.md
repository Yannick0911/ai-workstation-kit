# 06. Dépannage

Problèmes rencontrés lors de la construction de cet environnement.

| Symptôme | Cause | Solution |
|---|---|---|
| `node` ou `pnpm` introuvable dans un script lancé par n8n ou cron | un shell non interactif ne lit pas `.bashrc`/`.zshrc` | les scripts du kit chargent déjà nvm ; vérifie que `~/.nvm/nvm.sh` existe et que `nvm alias default 22` est fait |
| `pnpm` tente de télécharger au premier appel | c'est le shim corepack | installe un vrai binaire pnpm dans `~/.local/bin` (`corepack enable pnpm` suffit pour un usage interactif) |
| Playwright : « requires Node >= 20 » | Node par défaut trop ancien | `nvm install 22 && nvm alias default 22` |
| Playwright : navigateur manquant | Chromium non téléchargé | `cd ~/dev/saas-starter-kit/tools/extract-design-system && npx playwright install chromium` |
| `pre-commit: command not found` | installé via pip `--user`, hors PATH | `pipx install pre-commit` puis `pipx ensurepath`, rouvre le terminal |
| `create-next-app` pose une question interactive | variable `CI` absente | les scripts exportent `CI=true` ; fais de même en manuel |
| Gitleaks signale des « generic-api-key » dans `.next/` | chaînes aléatoires du build | exclure `.next/` du scan, ce sont de faux positifs |
| `agy` ne s'authentifie pas sous SSH | l'auth dépend de la session graphique locale | utilise le worker systemd (`n8n-systemd-worker.sh`) |
| Les plugins n'apparaissent pas dans Claude Code | installation en deux étapes mal enchaînée | envoie les deux commandes `/plugin` dans **deux prompts séparés**, puis redémarre |
| `${CLAUDE_PLUGIN_ROOT}` introuvable dans la skill ui-ux-pro-max | chemins absolus du plugin d'origine | remplace par le chemin réel de la skill dans le projet (constat ouvert de l'auteur) |
| Port déjà utilisé au lancement d'un serveur de dev | un autre projet l'occupe | `ss -tuln` et `docker ps -a`, puis consulte/mets à jour `~/dev/PORTS.md` |
| Disque plein | caches Docker, Playwright, npm | `docker image prune -a`, vide `~/.cache/ms-playwright` si inutilisé, `npm cache clean --force` |

## Diagnostic rapide

```bash
./scripts/doctor.sh
```

Si une commande de ces docs ne marche plus, c'est probablement qu'un outil a évolué : consulte la documentation officielle de l'outil, puis corrige ce dépôt.
