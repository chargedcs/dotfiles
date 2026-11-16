{ pkgs, ... }:

{
  boot.loader.timeout = 0; # skip wait time

  # Filetransfer
  services.usbmuxd.enable = true;

  services.printing.enable = true;
  services.libinput.enable = true; # trackpad

  # Graphics settings
  hardware.graphics.enable = true; # graphics acceleration

  programs.sway.enable = false; # Retained alternative; the current session is Niri.
  security.polkit.enable = true; # Security

  # Laptop Power Saving
  services.thermald.enable = true; # Helps cooling with Intel CPUs

  # Optimization
  services.auto-cpufreq = {
    enable = true;

    settings = {
      battery = {
        governor = "powersave";
        turbo = "auto";

        # Charging limits
        charge_start_threshold = 75;
        charge_stop_threshold = 80;
      };

      charger = {
        governor = "performance";
        turbo = "auto";
      };
    };
  };

  powerManagement.powertop.enable = true; # Intel power management

  # allow myself to ssh into my laptop from surge
  services.openssh = {
    enable = true;

    settings = {
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
    };
  };

  environment.systemPackages = with pkgs; [
    python313 # for CS class :)
    cheese # camera
    powertop # the binary
    brightnessctl # brightness
    autotiling # for swayfx
  ];
}
