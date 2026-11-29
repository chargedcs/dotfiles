# Fichiers de configuration NixOS

[English version](./README.md)

Ma configuration personnelle de NixOS et de Home Manager pour deux machines `x86_64-linux`. Le nom d’utilisateur est `sou`, défini dans [flake.nix](./flake.nix). Le matériel, les disques, les écrans et les réglages privés sont propres à chaque machine : vérifiez-les avant d’utiliser cette configuration sur un autre ordinateur.

| Hôte | Bureau | Connexion | Principales différences |
| --- | --- | --- | --- |
| `surge` | Niri avec Dux Shell | SDDM | Secure Boot, jeux, virtualisation, services d’IA locaux |
| `volt` | Niri avec Waybar | greetd / tuigreet | Gestion d’énergie du ThinkPad, luminosité, impression, serveur SSH |

![Ancien bureau de Volt](./assets/screenshots/volt_01-03-2026.png)
*Capture historique : Volt avec SwayFX, Waybar et Nixvim. Les deux hôtes utilisent maintenant Niri.*

## Où modifier les réglages

| Fichier ou dossier | Rôle |
| --- | --- |
| [flake.nix](./flake.nix) / [flake.lock](./flake.lock) | Dépendances, utilisateur, construction des hôtes, formatage / versions fixées des dépendances |
| [hosts/](./hosts/) | Gestionnaires de connexion et portails propres aux hôtes |
| [hosts/hardware/](./hosts/hardware/) | Définitions matérielles suivies pour **les deux** hôtes; identifiants des disques, systèmes de fichiers, modules du noyau |
| [modules/system/common.nix](./modules/system/common.nix) | Réglages système communs et intégration de Home Manager |
| [modules/system/packages.nix](./modules/system/packages.nix) | Applications communes, regroupées par usage |
| [modules/system/overlays.nix](./modules/system/overlays.nix) | Correctifs communs de compatibilité des paquets |
| [modules/system/surge.nix](./modules/system/surge.nix) / [volt.nix](./modules/system/volt.nix) | Services, réglages matériels et paquets propres à chaque hôte |
| [modules/system/ai.nix](./modules/system/ai.nix) | Ollama, serveur d’images à la demande et Open WebUI sur Surge |
| [modules/system/claude.nix](./modules/system/claude.nix) | Passerelle et liste de modèles communes à Desktop, au terminal et à Neovim |
| [modules/home/common.nix](./modules/home/common.nix) / [modules/home/](./modules/home/) | Identité, dossiers XDG, environnement, méthodes de saisie / imports des hôtes |
| [modules/default.nix](./modules/default.nix) | Liste commune des imports d’applications Home Manager |
| [modules/programs/common/](./modules/programs/common/) | Réglages communs des applications, dont Alacritty et Rofi |
| [modules/programs/surge/](./modules/programs/surge/) / [volt/](./modules/programs/volt/) | Polices, couleurs, écrans et réglages propres aux hôtes |
| [Guide Nixvim](./modules/programs/common/nixvim/README.md) | Structure de l’éditeur, raccourcis et intégrations |
| [assets/](./assets/) / [scripts/](./scripts/) | Fonds d’écran et scripts du bureau empaquetés / scripts de validation |

Les modules Alacritty et Rofi des hôtes importent les réglages communs et ne définissent que les différences. Gardez les réglages partagés dans `common/` et les valeurs propres à un hôte dans son dossier.

La disposition et les raccourcis communs de Niri sont dans [common/niri.nix](./modules/programs/common/niri.nix). Les modules des hôtes choisissent les écrans, les couleurs, les applications au démarrage et les profils Firefox; respectez la casse des noms `School` sur Surge et `school` sur Volt.

Hyprland sur Surge et SwayFX sur Volt restent configurés, mais désactivés. Les fichiers Hyprpanel et Dunst de Surge sont conservés sans être importés. Volt utilise Dunst; Neovide est actuellement désactivé. La configuration Waybar de Surge est conservée, mais son démarrage Niri utilise Dux Shell plutôt que Waybar. La présence d’un fichier ne signifie pas qu’il est actif : suivez les imports et les options d’activation.

## Valider, construire et appliquer

Depuis le dépôt :

```bash
cd ~/.nixdots
```

```bash
git status --short
```

Les flakes Git ignorent les fichiers non suivis. Avant l’évaluation ou la construction, examinez les nouveaux modules et ressources à déployer, puis ajoutez seulement les fichiers voulus au suivi, jamais les identifiants privés. Lancez ensuite la validation pour **chaque** hôte :

```bash
bash scripts/check.sh surge
```

```bash
bash scripts/check.sh volt
```

Le script vérifie la syntaxe de tous les fichiers Nix ainsi que des scripts shell du bureau et de validation. Il évalue ensuite la dérivation système de l’hôte choisi sans mettre à jour `flake.lock`. Sans argument, il valide Surge. L’analyse syntaxique d’un module inactif ne valide ni ses options ni son fonctionnement.

Les deux définitions matérielles sont suivies. Si celle d’un hôte manque, le flake utilise `/etc/nixos/hardware-configuration.nix`, ce qui nécessite une évaluation impure. Le script n’autorise ce recours que pour Volt, lorsque la validation s’exécute sur Volt. Ne validez jamais une machine avec la configuration de disques de l’autre.

Construisez d’abord sans activer; remplacez `surge` par `volt` pour le portable :

```bash
nixos-rebuild build --flake .#surge
```

Après avoir vérifié le résultat, activez-le uniquement sur l’hôte correspondant :

```bash
sudo nixos-rebuild switch --flake .#surge
```

L’évaluation ne construit pas les paquets et ne teste pas le matériel. Une construction complète de Surge peut télécharger de grosses dépendances GPU et des modèles d’IA. L’inscription des clés Secure Boot et les identifiants privés restent à configurer localement.

`system.stateVersion` et `home.stateVersion` restent volontairement à `25.05`; ne les augmentez pas lors des mises à jour courantes. Les dépendances restent fixées dans `flake.lock`. Mettez-les à jour délibérément :

```bash
nix flake update
```

Le flake fournit l’outil de formatage de la version fixée de Nixpkgs. Pour formater un fichier précis :

```bash
nix fmt -- modules/programs/common/alacritty.nix
```

L’alias Fish `paru` actualise les versions et les empreintes de Chat On Steroids et des lanceurs Minecraft avant de mettre à jour `flake.lock` et de préparer la prochaine génération. Si une vérification échoue, la mise à niveau conserve les versions précédentes du groupe concerné. Pour une mise à niveau manuelle, exécutez `bash scripts/update-releases.sh` avant `nix flake update`.

Ouvrez **Chat On Steroids** depuis le menu des applications ou avec la commande `chat-on-steroids`. Le [module NixOS](./modules/system/chat-on-steroids.nix) installe l’application sur Surge et Volt. L’assistant de configuration de l’application permet d’associer le navigateur et de configurer le compte.

### Configuration à l’exécution

Les scripts du bureau sont empaquetés avec `writeShellApplication` et des dépendances explicites. Les raccourcis exécutent les commandes installées et les fonds d’écran utilisent des chemins du magasin Nix. Les changements aux ressources prennent effet à la reconstruction; le bureau ne lit pas leurs copies modifiables dans le dépôt.

Sur Surge, Open WebUI, Ollama et le serveur d’images suivent la révision de Nixpkgs mise à jour par `paru`. NixOS télécharge les modèles Ollama déclarés au démarrage du service. Les fichiers de modèles du serveur d’images sont épinglés par leur empreinte.

Open WebUI conserve `ENABLE_PERSISTENT_CONFIG=False` : les paramètres déclarés priment sur les préférences enregistrées dans son interface. Le serveur d’images démarre à la demande par un mandataire de socket local et s’arrête après que celui-ci devient inactif.

## Claude Desktop, terminal et Neovim avec les modèles ChatGPT

Le [module de passerelle](./modules/system/claude.nix) installe Claude Desktop et CLIProxyAPI sur les deux hôtes. Desktop partage le Nixpkgs de l’hôte pour garder ses bibliothèques graphiques compatibles. Lancez **Claude (ChatGPT)** depuis le menu des applications ou utilisez le lanceur `claude-desktop-gpt`. Le client en terminal est `claude`. Les deux lanceurs attendent la même passerelle locale, dont le service utilisateur démarre aussi à la connexion.

| Niveau Claude | Modèle GPT configuré |
| --- | --- |
| Fable | GPT-6 Astra (`gpt-6-astra`) |
| Opus | GPT-6.1 Sol (`gpt-6.1-sol`), par défaut |
| Sonnet | GPT-6.1 Terra (`gpt-6.1-terra`) |
| Haiku | GPT-6 Luna (`gpt-6-luna`) |

Il s’agit d’alias de compatibilité locaux, pas d’un accès aux modèles Anthropic. Les identifiants ont été vérifiés le 2026-11-15. Modifiez l’unique liste `models` du module pour mettre à jour ensemble les routes du client en terminal, les étiquettes Desktop et le sélecteur Neovim. Mettez cette liste à jour délibérément, puis reconstruisez pour appliquer les changements de modèles.

Après avoir appliqué la configuration, connectez-vous une fois par machine avec un compte ChatGPT admissible :

```bash
claude-gpt-login
```

Terminez la connexion par code d’appareil. Les identifiants existants de cette installation sont réutilisés; l’admissibilité du compte et les limites d’utilisation de l’abonnement s’appliquent toujours. Les jetons OAuth et la clé locale générée sont dans `~/.local/share/cliproxyapi/`, avec des permissions privées, jamais dans Git ni dans le magasin Nix. **Ne supprimez pas ce dossier.**

Desktop lit la politique non secrète dans `/etc/claude-desktop/managed-settings.json` et obtient la clé par un programme auxiliaire. Aucun import manuel de modèles n’est nécessaire. Nix gère les réglages du fournisseur et des modèles ainsi que les mises à jour de l’application. Le mode d’autorisation Auto est désactivé, car les routes GPT ne fournissent pas le protocole de classification d’Anthropic; les demandes d’autorisation ordinaires restent disponibles.

Le lanceur du client en terminal charge `~/.config/cliproxyapi/cli-settings.json` et utilise le même programme auxiliaire. Aucun export global de clé d’API ni deuxième connexion n’est nécessaire. Par exemple :

```bash
claude --model fable
```

Les autres niveaux sont `opus`, `sonnet` et `haiku`; utilisez `/model` dans une session pour changer de modèle. Les routes sans numéro de version utilisent une fenêtre de contexte prudente de 200 000 jetons dans le client en terminal.

Nixvim active [coder/claudecode.nvim](https://github.com/coder/claudecode.nvim), exécute le même lanceur relié à la passerelle et utilise le terminal Snacks. Ouvrez un projet dans une nouvelle session Neovim, puis lancez `:ClaudeCode`. Les demandes habituelles de confiance du projet et d’autorisation des outils s’appliquent toujours.

| Raccourci Neovim | Action |
| --- | --- |
| Espace a c | Afficher ou masquer le terminal Claude |
| Espace a f | Donner le focus au terminal |
| Espace a m | Choisir le modèle GPT |
| Espace a r | Reprendre une session |
| Espace a b | Ajouter le tampon courant |
| Espace a s (mode visuel) | Envoyer la sélection |
| Espace a a / Espace a d | Accepter ou refuser les changements proposés |

La passerelle écoute seulement sur `127.0.0.1:8317`. Lancez le test isolé de configuration, sans connexion au compte ni vrais identifiants :

```bash
nix shell --inputs-from . nixpkgs#jq nixpkgs#openssl --command bash scripts/check-claude-gpt.sh
```

Pour diagnostiquer le service :

```bash
systemctl --user status cliproxyapi
```

```bash
journalctl --user -u cliproxyapi -n 50
```

Une installation autonome dans le profil utilisateur, issue de la configuration initiale, peut être retirée une fois que la version gérée par NixOS fonctionne. Gardez le dossier des identifiants.

## Crédits et transparence sur l’utilisation de l’IA

J’ai créé moi-même la majeure partie de cette configuration. Codex a aidé à organiser les modules, regrouper les réglages, intégrer les ressources déclarativement et corriger les scripts et la documentation. Un nettoyage ultérieur assisté par l’IA partage les réglages Alacritty/Rofi et améliore la validation et ces guides. L’évaluation et les comparaisons avant/après vérifient les résultats de construction déclarés; elles ne remplacent pas une construction complète ni des essais matériels.

Les fonds d’écran proviennent de [dharmx/walls](https://github.com/dharmx/walls/).

## Configurations antérieures

Avant NixOS (2025 et avant), je gérais mes configurations avec un dépôt Git nu (« bare »). Ces configurations sont disponibles [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

Ce logiciel est libre et non grevé de restrictions, et a été placé dans le domaine public. Consultez [UNLICENSE](./UNLICENSE) et [unlicense.org](https://unlicense.org/).
