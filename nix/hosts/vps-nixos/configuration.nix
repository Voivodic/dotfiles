{ pkgs, ... }:

{
    imports = [ ./hardware-configuration.nix ];

    # Format of the text
    i18n.defaultLocale = "en_US.UTF-8";
    i18n.extraLocaleSettings = {
        LC_ADDRESS = "es_ES.UTF-8";
        LC_IDENTIFICATION = "es_ES.UTF-8";
        LC_MEASUREMENT = "es_ES.UTF-8";
        LC_MONETARY = "es_ES.UTF-8";
        LC_NAME = "es_ES.UTF-8";
        LC_NUMERIC = "es_ES.UTF-8";
        LC_PAPER = "es_ES.UTF-8";
        LC_TELEPHONE = "es_ES.UTF-8";
        LC_TIME = "es_ES.UTF-8";
    };

    nix.settings = {
        max-jobs = 1;
        cores = 8;
        experimental-features = [ "nix-command" "flakes" ];
        auto-optimise-store = true;
        trusted-users = [ "root" "voivodic" "rodrigues" ];
    };

    # Bootloader (plain systemd-boot, no secure boot on this machine)
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Set the hostname (also used by Tailscale MagicDNS)
    networking.hostName = "vps-nixos";
    networking.networkmanager.enable = true;

    # Set the timezone
    time.timeZone = "America/Chicago";

    # Headless server: keep running even with the lid closed
    services.logind.settings.Login = {
        HandleLidSwitch = "ignore";
        HandleLidSwitchExternalPower = "ignore";
    };

    # Remote access over the tailnet
    services.tailscale = {
        enable = true;
        useRoutingFeatures = "client";
    };
    services.openssh.enable = true;

    # Configure console keymap
    console.keyMap = "br-abnt2";

    # Firmware (e.g. for the Wi-Fi card)
    hardware.enableAllFirmware = true;
    hardware.enableRedistributableFirmware = true;

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    virtualisation.docker.enable = true;

    programs.nix-ld.enable = true;
    programs.nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib
    ];

    # Define a user account.
    users.users.voivodic = {
        isNormalUser = true;
        description = "Voivodic";
        extraGroups = [ "networkmanager" "wheel" "docker" ];
        # The shell is now managed by Home Manager, but it's good to have a fallback.
        shell = pkgs.nushell;
        # Allow rodrigues to traverse the home directory (the dotfiles repo lives here,
        # and her config symlinks point into it).
        homeMode = "755";
        # REMOVED: The entire 'packages' list has been moved to home.nix
    };

    users.users.rodrigues = {
        isNormalUser = true;
        description = "Rodrigues";
        extraGroups = [ "networkmanager" "wheel" "docker" ];
        shell = pkgs.nushell;
    };

    # List of SYSTEM WIDE packages.
    # These are tools needed for the system to function correctly.
    environment.systemPackages = with pkgs; [
        # Sensors (temperatures, fan speeds)
        lm_sensors

        # Network management (nmcli / nmtui)
        networkmanager

        # CLI utilities
        jq

        # File manager (TUI, works over SSH)
        yazi
    ];

    system.stateVersion = "25.05";
}
