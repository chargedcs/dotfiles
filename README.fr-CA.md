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

L’alias Fish `paru` actualise les versions et les empreintes des lanceurs Minecraft et du lanceur Epic Games avant de mettre à jour `flake.lock` et de préparer la prochaine génération. Si une vérification échoue, la mise à niveau conserve les versions précédentes du groupe concerné. Pour une mise à niveau manuelle, exécutez `bash scripts/update-releases.sh` avant `nix flake update`.

### Configuration à l’exécution

Les scripts du bureau sont empaquetés avec `writeShellApplication` et des dépendances explicites. Les raccourcis exécutent les commandes installées et les fonds d’écran utilisent des chemins du magasin Nix. Les changements aux ressources prennent effet à la reconstruction; le bureau ne lit pas leurs copies modifiables dans le dépôt.

## Qwen 4 local sur Surge

[Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) tourne dans llama.cpp avec [le GGUF Q4_K_M et le projecteur visuel](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF) du partenaire de lancement. La Radeon RX 7600 assure l’accélération Vulkan, et la mémoire vive contient le reste des poids. Une seule session d’inférence de 32 768 jetons sert au code et à la discussion. Le modèle se décharge après dix minutes d’inactivité, ce qui peut ralentir la requête suivante.

### Clients et historique

- **Discussion personnelle.** Ouvrez l’URL HTTPS Tailscale de Surge dans un navigateur. Sur Android, installez [Conduit](https://play.google.com/store/apps/details?id=app.cogwheel.conduit), choisissez **Open WebUI**, puis utilisez la même URL HTTPS et le même compte. Open WebUI conserve les discussions sur Surge. Vous pouvez donc continuer le même échange sur les deux appareils et y joindre des images.
- **Programmation.** Ouvrez **OpenCode** depuis le menu des applications ou lancez `opencode` dans un projet. Choisissez **Local Qwen / Qwen4-35B-A3B** et **Qwen Build**. OpenCode gère ses propres sessions, les captures d’écran et les résumés de contexte.

Pour la première connexion à Open WebUI, utilisez `sou@surge.local` et récupérez le mot de passe généré avec `sudo cat /var/lib/open-webui/admin-password` sur Surge. Changez-le dans les paramètres du compte. Les discussions et les pièces jointes sont dans `/var/lib/open-webui/data`. Sauvegardez le répertoire d’état et sa clé de signature des sessions si vous souhaitez pouvoir restaurer le service.

### Installation et mises à jour

[Le module d’IA de Surge](./modules/system/ai.nix) déclare les services et les réglages du modèle. Après une nouvelle installation, appliquez la configuration et exécutez `qwen4-download` avec le compte `sou`. La commande crée une clé d’API locale et télécharge environ 34 Go de fichiers épinglés dont elle vérifie les sommes de contrôle dans `~/.local/share/qwen4/`. Relancez-la pour reprendre le téléchargement. Systemd fournit cette clé à Open WebUI. Le navigateur et le téléphone utilisent le compte Open WebUI.

Pour une nouvelle installation avec HTTPS activé sur votre réseau Tailscale, configurez ces routes privées persistantes sur Surge.

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

Le port 8777 dessert Open WebUI, et le port HTTPS 8443 de Tailscale dessert OpenCode. Pour associer l’application mobile OpenCode, utilisez `opencode pair --url https://<nom-tailscale-de-surge>:8443`. L’API llama.cpp écoute localement sur le port 8778.

Open WebUI, OpenCode et llama.cpp suivent les mises à jour habituelles du flake. Le module fournit llama.cpp 1.1.1 en attendant que Nixpkgs atteigne cette version. Pour changer de modèle, mettez à jour les noms et les sommes de contrôle dans [le script de téléchargement](./assets/scripts/qwen4-download.sh), les réglages du modèle et du contexte dans le module d’IA et [Qwen Build](./assets/opencode/qwen-build.md) si l’identifiant du modèle change.

### Recherche Web pour la programmation

Qwen Build interroge l’instance SearXNG du réseau local avec le paquet `mcp-searxng` de Nixpkgs. Chaque appel renvoie au plus six résultats courts pour économiser le contexte. L’ouverture d’un résultat par HTTPS demande une autorisation. L’adresse est déclarée dans le module d’IA de Surge et doit accepter les requêtes de recherche JSON depuis Surge. Exécutez `opencode mcp list` pour vérifier le connecteur, puis demandez à Qwen Build de rechercher de la documentation à jour.

### Réglages de discussion

La consigne de discussion favorise des réponses chaleureuses, franches et pratiques. Le raisonnement prolongé et la génération de titres, d’étiquettes et de questions de suivi en arrière-plan sont désactivés. Les images et le comptage des jetons sont activés. Vers 24 576 jetons, Open WebUI résume les échanges anciens, garde les 20 % de messages les plus récents mot pour mot, conserve l’historique complet et accorde au modèle jusqu’à 512 jetons pour le résumé. Ces réglages du serveur sont déclarés dans Nix.

### Vérification et dépannage

```bash
bash scripts/check.sh surge
systemctl is-active qwen4 open-webui
curl --fail http://127.0.0.1:8777/health
journalctl -u qwen4 -u open-webui -n 50 --no-pager
opencode models
tailscale serve status
```

Après une mise à jour, vérifiez que les deux clients affichent `qwen4-35b-a3b` et envoyez un court message dans chacun. Si Qwen est absent, vérifiez le téléchargement du modèle et le journal. Avant de lancer llama.cpp, Qwen attend qu’udev initialise le nœud de rendu Radeon à l’adresse PCI `0000:03:00.0`. Le service limite Vulkan à cette carte par son adresse PCI. Si la carte change d’emplacement, modifiez `gpuPciAddress` dans le module d’IA. Si seul l’accès à distance échoue, vérifiez Tailscale Serve.

## Crédits et transparence sur l’utilisation de l’IA

J’ai créé moi-même la majeure partie de cette configuration. Codex a aidé à organiser les modules, regrouper les réglages, intégrer les ressources déclarativement et corriger les scripts et la documentation. Un nettoyage ultérieur assisté par l’IA partage les réglages Alacritty/Rofi et améliore la validation et ces guides. L’évaluation et les comparaisons avant/après vérifient les résultats de construction déclarés; elles ne remplacent pas une construction complète ni des essais matériels.

Les fonds d’écran proviennent de [dharmx/walls](https://github.com/dharmx/walls/).

## Configurations antérieures

Avant NixOS (2025 et avant), je gérais mes configurations avec un dépôt Git nu (« bare »). Ces configurations sont disponibles [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Unlicense

Ce logiciel est libre et non grevé de restrictions, et a été placé dans le domaine public. Consultez [UNLICENSE](./UNLICENSE) et [unlicense.org](https://unlicense.org/).
