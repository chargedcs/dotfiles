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
| [modules/system/ai.nix](./modules/system/ai.nix) | Inférence Qwen locale sur Surge |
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

L’alias Fish `paru` actualise les versions et les empreintes des lanceurs Minecraft avant de mettre à jour `flake.lock` et de préparer la prochaine génération. Si une vérification échoue, la mise à niveau conserve les versions précédentes du groupe concerné. Pour une mise à niveau manuelle, exécutez `bash scripts/update-releases.sh` avant `nix flake update`.

### Configuration à l’exécution

Les scripts du bureau sont empaquetés avec `writeShellApplication` et des dépendances explicites. Les raccourcis exécutent les commandes installées et les fonds d’écran utilisent des chemins du magasin Nix. Les changements aux ressources prennent effet à la reconstruction; le bureau ne lit pas leurs copies modifiables dans le dépôt.

## Qwen 4 local sur Surge

[Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) tourne dans llama.cpp avec [le GGUF Q4_K_M et le projecteur visuel du partenaire de lancement](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF). La configuration Vulkan garde de la marge sur la Radeon de 16 Go et utilise la mémoire vive pour le reste des poids. Une seule session d’inférence de 32 768 jetons sert au code et à la discussion. Une longue requête peut donc faire attendre un autre client. Le service décharge le modèle après dix minutes d’inactivité. La requête suivante doit le recharger.

### Clients et historique

| Client | Connexion | Historique et résumé |
| --- | --- | --- |
| OpenCode, application de bureau ou terminal | Choisissez **Local Qwen / Qwen4-35B-A3B** et l’agent **Qwen Build**. Ouvrez un projet avant de commencer. | OpenCode gère ses propres sessions et résume les anciens échanges à l’approche de la limite configurée. Les interfaces de bureau et Web acceptent les captures d’écran. |
| Llama Chat dans un navigateur | `http://127.0.0.1:8777/` sur Surge ou `https://<nom-tailscale-de-surge>/` sur le réseau Tailscale. Saisissez la clé d’API locale dans les réglages. | L’historique est propre à l’adresse et au profil du navigateur. Surge résume les anciens échanges dans le contexte transmis au modèle vers 24 576 jetons. Les messages récents et l’historique affiché restent intacts. |
| RikkaHub sur Android | Ajoutez un fournisseur compatible OpenAI avec l’URL de base `https://<nom-tailscale-de-surge>/v1`, le modèle `qwen4-35b-a3b` et la même clé d’API. | RikkaHub conserve les discussions et résume les anciens échanges sur le téléphone. Son serveur Web donne accès à cet historique sur un PC. |

Pour retrouver les mêmes discussions RikkaHub sur PC et Android, ouvrez **Paramètres → Serveur Web** sur le téléphone. Activez l’authentification, définissez un mot de passe d’accès, désactivez l’option qui limite l’accès à l’hôte local et démarrez le serveur. Ouvrez l’adresse locale affichée depuis un PC sur le même réseau de confiance. Gardez le téléphone accessible pendant l’utilisation de l’interface Web. L’historique Llama Chat reste dans un espace distinct du navigateur.

### Installation et mises à jour

[Le module d’IA de Surge](./modules/system/ai.nix) déclare les deux services systemd, les chemins du modèle et de la clé d’API, les réglages de Llama Chat et le fournisseur OpenCode. Le profil Llama Chat par défaut utilise une consigne adaptée à la discussion et désactive le raisonnement prolongé pour les réponses courantes.

Après avoir appliqué la génération de Surge, exécutez `qwen4-download` avec le compte `sou`. La commande crée la clé d’API et télécharge environ 34 Go de fichiers épinglés dont elle vérifie les sommes de contrôle, dans `~/.local/share/qwen4/`. Relancez-la pour reprendre un téléchargement interrompu. Systemd démarre `qwen4` lorsque les fichiers du modèle et la clé sont présents. La clé demeure dans `~/.local/share/qwen4/api-key`.

Pour une nouvelle installation, activez HTTPS sur votre réseau Tailscale, puis configurez ces routes privées persistantes sur Surge.

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

La route HTTPS par défaut dessert Llama Chat et l’API de RikkaHub. Le port 8443 dessert l’application Web OpenCode. Pour associer l’application mobile OpenCode, lancez `opencode pair --url https://<nom-tailscale-de-surge>:8443` sur Surge et balayez le code à usage unique.

Les mises à jour habituelles du flake et les reconstructions de NixOS actualisent OpenCode, Node et llama.cpp. Le module fournit temporairement llama.cpp 1.1.1 si Nixpkgs est plus ancien. Dès que la version épinglée dans le dépôt atteint ce minimum, le module sélectionne automatiquement le paquet Vulkan standard. Retirez la solution de repli quand le dépôt n’aura plus à prendre en charge les versions antérieures. Un changement de modèle se fait explicitement. Mettez à jour les noms des fichiers et les sommes de contrôle vérifiées dans [le script de téléchargement](./assets/scripts/qwen4-download.sh), les réglages du modèle et du contexte dans le module d’IA et l’identifiant dans [Qwen Build](./assets/opencode/qwen-build.md) s’il change. Reconstruisez le système, lancez le téléchargement et vérifiez les clients ci-dessous.

### Fonctionnement du résumé dans Llama Chat

`qwen4` écoute sur `127.0.0.1:8778` pour l’inférence. OpenCode l’appelle directement. `qwen4-chat-proxy` écoute sur `127.0.0.1:8777` et transmet à llama.cpp les requêtes de l’interface Web et de l’API avec leurs données d’authentification. [Le service mandataire](./assets/scripts/qwen4-chat-proxy.mjs) utilise la bibliothèque standard de Node et l’API de llama.cpp. L’interface Web intégrée peut ainsi être mise à jour avec llama.cpp.

Le service résume les échanges des requêtes authentifiées qui portent l’en-tête `X-Conversation-Id` de Llama Chat. Il mesure la taille du contexte mis en forme, demande à Qwen de résumer les anciens échanges et joint le résumé aux messages récents. Les anciennes pièces jointes sont signalées par un marqueur textuel. Les appels API de RikkaHub, les appels d’outils et les reprises de réponse passent tels quels. Le nombre de résumés gardés en mémoire est limité. Au redémarrage du service, ils sont effacés et peuvent être régénérés à partir de l’historique du navigateur lors de la prochaine longue requête.

### Vérification et dépannage

```bash
bash scripts/check.sh surge
nix shell --inputs-from . nixpkgs#nodejs-slim -c node --test scripts/check-qwen4-chat-proxy.mjs
systemctl is-active qwen4 qwen4-chat-proxy
curl --fail http://127.0.0.1:8777/health
journalctl -u qwen4 -u qwen4-chat-proxy -n 50 --no-pager
opencode models
tailscale serve status
```

Exécutez les deux premières vérifications depuis le dépôt. Après une mise à jour, envoyez un court message dans Llama Chat et confirmez qu’OpenCode affiche `local-qwen/qwen4-35b-a3b`. Le test du service mandataire simule une longue discussion et vérifie le résumé, la diffusion de la réponse en continu et la transmission des appels API. Si le modèle n’est pas disponible, vérifiez les téléchargements et le journal. Si seul l’accès à distance échoue, vérifiez les routes Tailscale. Si l’interface Web change son en-tête de conversation ou que l’API de llama.cpp change, vérifiez la requête du navigateur et mettez à jour le service mandataire et son test ensemble.

## Crédits et transparence sur l’utilisation de l’IA

J’ai créé moi-même la majeure partie de cette configuration. Codex a aidé à organiser les modules, regrouper les réglages, intégrer les ressources déclarativement et corriger les scripts et la documentation. Un nettoyage ultérieur assisté par l’IA partage les réglages Alacritty/Rofi et améliore la validation et ces guides. L’évaluation et les comparaisons avant/après vérifient les résultats de construction déclarés; elles ne remplacent pas une construction complète ni des essais matériels.

Les fonds d’écran proviennent de [dharmx/walls](https://github.com/dharmx/walls/).

## Configurations antérieures

Avant NixOS (2025 et avant), je gérais mes configurations avec un dépôt Git nu (« bare »). Ces configurations sont disponibles [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

Ce logiciel est libre et non grevé de restrictions, et a été placé dans le domaine public. Consultez [UNLICENSE](./UNLICENSE) et [unlicense.org](https://unlicense.org/).
