# Fichiers de configuration NixOS
English version [here](./README.md).

Ce dépôt contient mes fichiers de configuration personnelle. C'est une configuration déclarative, alors elle doit marcher sur la plupart des systèmes sans beaucoup de modifications. 

![Volt Capture D'écran](./assets/screenshots/volt_01-03-2026.png)
En haut: le bureau de mon ThinkPad avec SwayFX, Waybar et Nixvim. 

> [!IMPORTANT]
> - Cette configuration utilise `/etc/nixos/hardware-configuration.nix`.
> - Vous pouvez changer le nom d'hôte et le nom d'utilisateur. Les deux sont mentionnés une fois dans `flake.nix`.
> - À partir de février 2026, mes fichiers de configuration sont organisés pour plusieurs hôtes, alors vous devez comprendre comment modifier la configuration pour optimiser votre système, en choisissant une de mes configurations.
> - Ce dépôt doit être cloné dans le dossier home. J'utilise `~/.nixdots/` personnellement.
> - Cette configuration contient une commande de démarrage automatique avec `rclone` qui monte les répertoires de mon serveur vers `/home/${username}/.extra/`. Vous devez probablement supprimer cette partie.

## Utiliser mes fichiers de configuration
NixOS le facilite! Clonez le dépôt simplement:
```bash
# Cloner le dépôt dans un dossier joli
git clone https://codeberg.org/charged/Dotfiles.git ~/.nixdots

# Supprimer des liens vers mon dépôt
rm -rf ~/.nixdots/.git

# Construire
sudo nixos-rebuild boot --flake ~/.nixdots#$(hostname) --impure
```
N'oubliez pas de redémarrer votre système après l'avoir fait, puis amusez-vous bien! Vérifiez aussi que vous avez fait les modifications spécifiques pour votre système. 

## Les configurations communes et les hôtes
Cette configuration est organisée avec deux types de fichiers de configuration:
* Tout ce qui se trouve dans `common` contient les paramètres pour tous les hôtes.
* Tout ce qui se trouve dans `surge` par exemple, va contenir des configurations spécifiques pour l'hôte. Dans ce cas, `surge` est mon ordinateur de bureau.

## Quelques notes:
* `./modules/programs` contient tous les programmes configurés en Nix. Ça comprend aussi `modules/programs/nixvim`: ma configuration Nixvim (Neovim).
* `./assets` contient mes fichiers non-Nix, comme des fonds d'écran, ou des captures d'écran 
* Fonds d'écran vient de [dharmx/walls](https://github.com/dharmx/walls/).
* J'utilise maintenant Dank Material Shell au lieu de Waybar sur `surge`. À cause de ça, les références au démarrage automatique ont été supprimées et vous n'allez pas avoir une barre lorsque vous vous connecterez à cette configuration. Veuillez prendre DMS ou activer ma configuration Waybar. 

## Les configurations antérieures 
Avant d'utiliser NixOS (2025 et plus tôt), je gérais des configurations avec la méthode Git bare. Ces configurations sont situées [ici](https://codeberg.org/charged/Dotfiles/src/branch/legacy).

# Unlicense
Le texte intégral est disponible dans le fichier [UNLICENSE](./UNLICENSE).

This is free and unencumbered software released into the public domain.<br>
For more information, please refer to <https://unlicense.org/>
