{ hostname, inputs, ... }:
{
    imports = [
        ./programs/common/starship.nix
        ./programs/common/fastfetch.nix
        ./programs/common/hyprlock.nix
        ./programs/common/neovide.nix
        ./programs/common/nixvim
        ./programs/common/fish.nix
        ./programs/common/desktop-scripts.nix
        ./programs/common/agy-updates.nix
        ./programs/${hostname}/alacritty.nix
        ./programs/${hostname}/waybar.nix
        ./programs/${hostname}/rofi.nix
        ./programs/${hostname}/ghostty.nix
        ./programs/${hostname}/niri.nix
        inputs.nixvim.homeModules.nixvim
    ];
}
