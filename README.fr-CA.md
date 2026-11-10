# Fichiers de configuration NixOS
Version anglaise [ici](./README.md).

Ce dépôt contient mes fichiers de configuration personnels. Comme ils sont écrits de façon déclarative en Nix, ils devraient fonctionner sur la plupart des systèmes avec quelques adaptations!

![Capture d’écran de Volt](./assets/screenshots/volt_01-03-2026.png)
Ci-dessus : le bureau de mon ThinkPad avec SwayFX, Waybar et Nixvim.

## Structure de la configuration

- `flake.nix` : dépendances, nom d’utilisateur, construction des hôtes et outil de formatage.
- `hosts/` : gestionnaires de connexion et matériel; `hosts/hardware/surge.nix` contient la configuration matérielle générée pour Surge.
- `modules/system/common.nix` : paramètres système communs.
- `modules/system/packages.nix` : applications communes, regroupées par usage.
- `modules/system/overlays.nix` : correctifs communs aux paquets.
- `modules/system/ai.nix` : Ollama, serveur d’images, Open WebUI et correctifs associés sur Surge.
- `modules/system/{surge,volt}.nix` : services et paquets propres à chaque machine.
- `modules/home/common.nix` : identité, répertoires XDG, environnement et méthodes de saisie.
- `modules/default.nix` : liste unique des imports Home Manager communs.
- `modules/programs/common/` : paramètres communs aux applications; les dossiers des hôtes contiennent les différences.
- `assets/` : fonds d’écran et scripts intégrés au magasin Nix, ainsi que captures d’écran.

La disposition et les raccourcis communs de Niri se trouvent dans `modules/programs/common/niri.nix`. Les modules des hôtes définissent les écrans, les couleurs, les applications au démarrage et les noms existants des profils Firefox, dont la casse est significative. Les configurations des autres compositeurs restent disponibles.

## Valider et appliquer

Conservez l’historique Git. Les nouveaux modules Nix et ressources doivent être suivis par Git pour être inclus dans un flake provenant du dépôt. Examinez et ajoutez les modifications voulues avant l’évaluation :

```bash
cd ~/.nixdots
git status --short
git add hosts modules scripts assets flake.nix README.md README.fr-CA.md
bash scripts/check.sh
# Construire sans activer, puis appliquer après avoir vérifié le résultat :
nixos-rebuild build --flake .#surge
sudo nixos-rebuild switch --flake .#surge
```

`system.stateVersion` et `home.stateVersion` restent volontairement à `25.05`.
Les versions des dépendances restent fixées dans `flake.lock`; mettez-les à jour délibérément avec `nix flake update`.
`nix fmt` utilise l’outil de formatage fourni par la version fixée de Nixpkgs.

### Matériel de Volt

Volt utilise encore le fichier local `/etc/nixos/hardware-configuration.nix` et nécessite `--impure`. Sur **Volt**, copiez son propre fichier matériel généré vers `hosts/hardware/volt.nix`, ajoutez-le à Git et synchronisez-le avec l’autre copie du dépôt. Le flake utilise automatiquement `hosts/hardware/${hostname}.nix` lorsque ce fichier est présent. N’utilisez jamais les UUID des disques de Surge pour Volt. Après cette migration, les deux hôtes pourront être évalués en mode pur. Les alias de reconstruction conservent `--impure` tant que Volt utilise le fichier local.

### Configuration déclarative à l’exécution

Les scripts du bureau sont empaquetés avec `writeShellApplication` et des dépendances explicites. Les raccourcis exécutent les commandes installées, et les fonds d’écran utilisent des chemins du magasin Nix. Les modifications de ces ressources prennent effet à la reconstruction; le bureau ne lit plus leurs copies modifiables dans le dépôt.

Open WebUI conserve `ENABLE_PERSISTENT_CONFIG=False`, donc les paramètres d’environnement déclarés priment sur les préférences enregistrées dans son interface. L’inscription des clés Secure Boot, les identifiants privés et la définition matérielle manquante de Volt restent à configurer localement. Les correctifs de compatibilité des paquets et les choix d’applications sont conservés en attendant une construction complète réussie.

Les fonds d’écran proviennent de [dharmx/walls](https://github.com/dharmx/walls/).

## Transparence sur l’utilisation de l’IA

J’ai créé moi-même la majeure partie de cette configuration. Codex a aidé au nettoyage : réorganisation des modules, regroupement des paramètres communs, intégration déclarative des scripts et fonds d’écran, correction des alias, suppression des anciens montages et mise à jour de la documentation. Les vérifications syntaxiques et les comparaisons ciblées ont réussi; l’évaluation et la construction complètes de NixOS ont été bloquées par les restrictions d’accès du bac à sable au démon Nix.

## Configurations antérieures

Avant NixOS (2025 et avant), je gérais mes configurations avec un dépôt Git nu (« bare »). Ces configurations sont disponibles [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

# Unlicense

Le texte intégral se trouve dans le fichier [UNLICENSE](./UNLICENSE).

Ce logiciel est libre et non grevé de restrictions, et a été placé dans le domaine public.<br>
Pour en savoir plus, consultez [unlicense.org](https://unlicense.org/).
