<p align="center">
  <img src="./assets/readme/banner-fr.svg" width="100%" alt="Fichiers de configuration NixOS — Surge et Volt">
</p>

<p align="center">
  <strong>Deux machines Niri déclaratives. Un seul flake. Deux palettes distinctes.</strong><br>
  Configuration personnelle NixOS et Home Manager pour l’utilisateur <code>sou</code> sur <code>surge</code> et <code>volt</code>.
</p>

<p align="center">
  <a href="./README.md">English version</a> ·
  <a href="#aperçu">Aperçu</a> ·
  <a href="#hôtes-et-palettes">Hôtes et palettes</a> ·
  <a href="#où-modifier-les-réglages">Structure</a> ·
  <a href="#valider-construire-et-appliquer">Construction</a> ·
  <a href="#qwen-4-local-sur-surge">Qwen 4 local</a> ·
  <a href="./UNLICENSE">Unlicense</a>
</p>

> [!IMPORTANT]
> Le matériel, les disques, les écrans et les réglages privés sont propres à chaque machine (`x86_64-linux`, nom d’utilisateur `sou` dans [flake.nix](./flake.nix)). Vérifiez-les avant d’utiliser cette configuration sur un autre ordinateur.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Aperçu

<p align="center">
  <a href="./assets/screenshots/surge_rice_22-12-2026.png"><img src="./assets/screenshots/surge_rice_22-12-2026.png" width="49%" alt="Surge avec Niri, Dux Shell et Alacritty affichant Nixvim (tokyonight et neo-tree) sur flake.nix à côté de fastfetch et bottom"></a>
  <a href="./assets/screenshots/surge_rofi_22-12-2026.png"><img src="./assets/screenshots/surge_rofi_22-12-2026.png" width="49%" alt="Bureau Surge avec Niri, Dux Shell et le lanceur Rofi lavande crépusculaire sur un fond d’écran de port violet"></a>
</p>
<p align="center"><sub><strong>Surge</strong> — Niri + Dux Shell avec Alacritty exécutant Nixvim (<code>tokyonight</code> + <code>neo-tree</code>), <code>fastfetch</code> et <code>btm</code>, ainsi que le lanceur Rofi lavande. Captures réalisées sur DP-1 (1920×1080).</sub></p>

<p align="center">
  <a href="./assets/screenshots/volt_19_08_2026.png"><img src="./assets/screenshots/volt_19_08_2026.png" width="72%" alt="Portable Volt avec Niri et Waybar sur un fond d’écran crème avec un érable d’automne cramoisi"></a>
</p>
<p align="center"><sub><strong>Volt</strong> — Niri + Waybar sur le ThinkPad avec le fond d’écran érable d’automne (紅葉) et la barre charbon foncé.</sub></p>

<details>
<summary>Archive des captures historiques</summary>
<br>
<p align="center">
  <a href="./assets/screenshots/volt_01-03-2026.png"><img src="./assets/screenshots/volt_01-03-2026.png" width="72%" alt="Ancien bureau Volt avec SwayFX, Waybar et Nixvim dans Neovide"></a>
</p>
<p align="center"><sub>Capture historique : Volt avec SwayFX, Waybar et Nixvim. Les deux hôtes utilisent maintenant Niri.</sub></p>
</details>

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Hôtes et palettes

| | `surge` | `volt` |
| --- | --- | --- |
| **Rôle** | Ordinateur de bureau (`DP-1`, 1920×1080 @ 144 Hz, 1,0×) | Portable ThinkPad (`eDP-1`, 1920×1080 @ 60 Hz, 1,25×) |
| **Bureau** | Niri + Dux Shell | Niri + Waybar + Dunst |
| **Connexion** | SDDM | `greetd` / `tuigreet` |
| **Accent** | Lavande crépusculaire (`#c4a7e7`) | Érable d’automne (`#d84e4a`) |
| **Polices** | JetBrains Mono Nerd Font · Ubuntu Sans Mono | Iosevka Nerd Font · JetBrainsMono Nerd Font |
| **Profil Firefox** | `School` (`Mod+Shift+V`) | `school` (`Mod+Shift+V`) |
| **Particularités** | Secure Boot (`sbctl`), jeux (Steam, Gamemode, Gamescope), virtualisation (Docker, libvirt/QEMU), OpenRGB, QMK/VIA/Vial, IA locale Qwen 4 | `auto-cpufreq` (seuils batterie 75–80 %), `thermald`, `powertop`, luminosité, impression, serveur SSH |

<p align="center">
  <img src="./assets/readme/palettes.svg" width="100%" alt="Palettes lavande crépusculaire de Surge et érable d’automne de Volt avec leurs codes hexadécimaux">
</p>

### Pile logicielle commune

| Couche | Outils |
| --- | --- |
| **Compositeur** | [Niri](./modules/programs/common/niri.nix) (mosaïque défilante, espacement 10 px, coins arrondis 8 px, `capitaine-cursors-white`) |
| **Terminaux** | [Alacritty](./modules/programs/common/alacritty.nix) (base ANSI inspirée de Dracula + réglages propres aux hôtes) et Ghostty |
| **Shell et invite** | Fish + [Starship](./modules/programs/common/starship.nix) + [Fastfetch](./modules/programs/common/fastfetch.nix) |
| **Éditeur** | [Nixvim](./modules/programs/common/nixvim/README.md) (Neovim configuré déclarativement en Nix) |
| **Lanceur et verrouillage** | Rofi (`rofi-gscreenshot`, `rofi-sleep`, `rofi-wr`) + [Hyprlock](./modules/programs/common/hyprlock.nix) |
| **Saisie simulée** | [`humantype`](./assets/scripts/humantype.py) (presse-papiers via `wl-paste` + `wtype`; démarrage : `Mod+Shift+T`, arrêt : `Mod+Ctrl+Escape`) |

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Où modifier les réglages

```text
~/.nixdots/
├── flake.nix · flake.lock      Dépendances, utilisateur, hôtes, formatage, versions fixées
├── hosts/                      Gestionnaires de connexion et portails des hôtes
│   └── hardware/               Définitions matérielles suivies pour LES DEUX hôtes
├── modules/
│   ├── default.nix             Liste commune des imports Home Manager
│   ├── system/                 common.nix, packages.nix, overlays.nix, surge.nix, volt.nix, ai.nix
│   ├── home/                   Identité, dossiers XDG, environnement, saisie, imports des hôtes
│   └── programs/
│       ├── common/             Réglages communs (Niri, Alacritty, Nixvim, Fish, Starship…)
│       ├── surge/              Réglages de Surge (polices, couleurs, écrans, applications)
│       └── volt/               Réglages de Volt (polices, couleurs, écrans, applications)
├── assets/                     Fonds d’écran, scripts empaquetés, graphiques README, captures
└── scripts/                    Validation (check.sh) et mise à jour des versions épinglées
```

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
| [assets/](./assets/) / [scripts/](./scripts/) | Fonds d’écran, scripts du bureau empaquetés et graphiques README / scripts de validation |

> [!NOTE]
> - Les modules Alacritty et Rofi des hôtes importent les réglages communs et ne définissent que les différences. Gardez les réglages partagés dans `common/` et les valeurs propres à un hôte dans son dossier.
> - La disposition et les raccourcis communs de Niri sont dans [common/niri.nix](./modules/programs/common/niri.nix). Les modules des hôtes choisissent les écrans, les couleurs, les applications au démarrage et les profils Firefox; respectez la casse des noms `School` sur Surge et `school` sur Volt.
> - **Fichiers inactifs conservés :** Hyprland sur Surge et SwayFX sur Volt restent configurés, mais désactivés. Les fichiers Hyprpanel et Dunst de Surge sont conservés sans être importés. Volt utilise Dunst; Neovide est actuellement désactivé. La configuration Waybar de Surge est conservée, mais son démarrage Niri utilise Dux Shell plutôt que Waybar. La présence d’un fichier ne signifie pas qu’il est actif : suivez les imports et les options d’activation.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Valider, construire et appliquer

Depuis le dépôt :

```bash
cd ~/.nixdots
git status --short
```

Les flakes Git ignorent les fichiers non suivis. Avant l’évaluation ou la construction, examinez les nouveaux modules et ressources à déployer, puis ajoutez seulement les fichiers voulus au suivi, jamais les identifiants privés. Lancez ensuite la validation pour **chaque** hôte :

```bash
bash scripts/check.sh surge
bash scripts/check.sh volt
```

Le script vérifie la syntaxe de tous les fichiers Nix ainsi que des scripts shell du bureau et de validation. Il évalue ensuite la dérivation système de l’hôte choisi sans mettre à jour `flake.lock`. Sans argument, il valide Surge. L’analyse syntaxique d’un module inactif ne valide ni ses options ni son fonctionnement.

Les deux définitions matérielles sont suivies. Si celle d’un hôte manque, le flake utilise `/etc/nixos/hardware-configuration.nix`, ce qui nécessite une évaluation impure. Le script n’autorise ce recours que pour Volt, lorsque la validation s’exécute sur Volt. Ne validez jamais une machine avec la configuration de disques de l’autre.

Construisez d’abord sans activer (remplacez `surge` par `volt` pour le portable), puis activez le résultat uniquement sur l’hôte correspondant :

```bash
nixos-rebuild build --flake .#surge
sudo nixos-rebuild switch --flake .#surge
```

L’évaluation ne construit pas les paquets et ne teste pas le matériel. Une construction complète de Surge peut télécharger de grosses dépendances GPU et des modèles d’IA. L’inscription des clés Secure Boot et les identifiants privés restent à configurer localement.

### Mises à jour et formatage

- `system.stateVersion` et `home.stateVersion` restent volontairement à `25.05`; ne les augmentez pas lors des mises à jour courantes.
- Les dépendances restent fixées dans `flake.lock`. Mettez-les à jour délibérément avec `nix flake update`.
- L’alias Fish `paru` actualise les versions et les empreintes des lanceurs Minecraft et du lanceur Epic Games avant de mettre à jour `flake.lock` et de préparer la prochaine génération. Si une vérification échoue, la mise à niveau conserve les versions précédentes du groupe concerné. Pour une mise à niveau manuelle, exécutez `bash scripts/update-releases.sh` avant `nix flake update`.
- Le flake fournit l’outil de formatage de la version fixée de Nixpkgs. Pour formater un fichier précis :

```bash
nix fmt -- modules/programs/common/alacritty.nix
```

### Configuration à l’exécution

Les scripts du bureau sont empaquetés avec `writeShellApplication` et des dépendances explicites. Les raccourcis exécutent les commandes installées et les fonds d’écran utilisent des chemins du magasin Nix. Les changements aux ressources prennent effet à la reconstruction; le bureau ne lit pas leurs copies modifiables dans le dépôt.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Qwen 4 local sur Surge

[Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) tourne dans `llama.cpp` avec [le GGUF Q4_K_M et le projecteur visuel](https://huggingface.co/ggml-org/Qwen4-35B-A3B-GGUF) du partenaire de lancement. La Radeon RX 7600 assure l’accélération Vulkan, et la mémoire vive contient le reste des poids. Une seule session d’inférence de 32 768 jetons sert au code et à la discussion. Le modèle se décharge après dix minutes d’inactivité, ce qui peut ralentir la requête suivante.

<p align="center">
  <img src="./assets/readme/surge-ai-flow-fr.svg" width="100%" alt="Schéma d’architecture Qwen 4 local sur Surge via Tailscale Serve, Open WebUI, OpenCode, llama.cpp, Radeon RX 7600 et SearXNG local">
</p>

### Clients et historique

- **Discussion personnelle.** Ouvrez l’URL HTTPS Tailscale de Surge dans un navigateur. Sur Android, installez [Conduit](https://play.google.com/store/apps/details?id=app.cogwheel.conduit), choisissez **Open WebUI**, puis utilisez la même URL HTTPS et le même compte. Open WebUI conserve les discussions sur Surge. Vous pouvez donc continuer le même échange sur les deux appareils et y joindre des images.
- **Programmation.** Ouvrez **OpenCode** depuis le menu des applications ou lancez `opencode` dans un projet. Choisissez **Local Qwen / Qwen4-35B-A3B** et **Qwen Build**. OpenCode gère ses propres sessions, les captures d’écran et les résumés de contexte.

Pour la première connexion à Open WebUI, utilisez `sou@surge.local` et récupérez le mot de passe généré avec `sudo cat /var/lib/open-webui/admin-password` sur Surge. Changez-le dans les paramètres du compte. Les discussions et les pièces jointes sont dans `/var/lib/open-webui/data`. Sauvegardez le répertoire d’état et sa clé de signature des sessions si vous souhaitez pouvoir restaurer le service.

### Installation et mises à jour

[Le module d’IA de Surge](./modules/system/ai.nix) déclare les services et les réglages du modèle. Après une nouvelle installation, appliquez la configuration et exécutez `qwen4-download` avec le compte `sou`. La commande crée une clé d’API locale et télécharge environ 34 Go de fichiers épinglés dont elle vérifie les sommes de contrôle dans `~/.local/share/qwen4/`. Relancez-la pour reprendre le téléchargement. Systemd fournit cette clé à Open WebUI. Le navigateur et le téléphone utilisent le compte Open WebUI.

Pour une nouvelle installation avec HTTPS activé sur votre réseau Tailscale, configurez ces routes privées persistantes sur Surge :

```bash
sudo tailscale serve --bg 8777
opencode service start
sudo tailscale serve --bg --https=8443 49374
tailscale serve status
```

Le port `8777` dessert Open WebUI, et le port HTTPS `8443` de Tailscale dessert OpenCode. Pour associer l’application mobile OpenCode, utilisez `opencode pair --url https://<nom-tailscale-de-surge>:8443`. L’API `llama.cpp` écoute localement sur le port `8778`.

Open WebUI, OpenCode et `llama.cpp` suivent les mises à jour habituelles du flake. Le module fournit `llama.cpp` 1.1.1 en attendant que Nixpkgs atteigne cette version. Pour changer de modèle, mettez à jour les noms et les sommes de contrôle dans [le script de téléchargement](./assets/scripts/qwen4-download.sh), les réglages du modèle et du contexte dans le module d’IA et [Qwen Build](./assets/opencode/qwen-build.md) si l’identifiant du modèle change.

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

Après une mise à jour, vérifiez que les deux clients affichent `qwen4-35b-a3b` et envoyez un court message dans chacun. Si Qwen est absent, vérifiez le téléchargement du modèle et le journal. Avant de lancer `llama.cpp`, Qwen attend qu’udev initialise le nœud de rendu Radeon à l’adresse PCI `0000:03:00.0`. Le service limite Vulkan à cette carte par son adresse PCI. Si la carte change d’emplacement, modifiez `gpuPciAddress` dans le module d’IA. Si seul l’accès à distance échoue, vérifiez Tailscale Serve.

<p align="center">
  <img src="./assets/readme/divider.svg" width="100%" alt="">
</p>

## Crédits et transparence sur l’utilisation de l’IA

J’ai créé moi-même la majeure partie de cette configuration. Plusieurs assistants de programmation par IA ont participé au fil du temps : **Codex** a aidé à organiser les modules, regrouper les réglages, intégrer les ressources déclarativement et corriger les scripts et la documentation; **Antigravity (Gemini)** prend en charge les remaniements continus, la validation, les flux de travail sur le bureau et la documentation (dont cette refonte des README); et **Claude** a aussi apporté quelques modifications antérieures. L’évaluation et les comparaisons avant/après vérifient les résultats de construction déclarés; elles ne remplacent pas une construction complète ni des essais matériels.

Les fonds d’écran proviennent de [dharmx/walls](https://github.com/dharmx/walls/).

## Configurations antérieures

Avant NixOS (2025 et avant), je gérais mes configurations avec un dépôt Git nu (« bare »). Ces configurations sont disponibles [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

## Licence

Ce logiciel est libre et non grevé de restrictions, et a été placé dans le domaine public sous la **Unlicense**. Consultez [UNLICENSE](./UNLICENSE) et [unlicense.org](https://unlicense.org/).
