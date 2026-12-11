# Add to PATH
$env.PATH = ($env.PATH | split row (char esep) | append "~/.local/bin")

# Source the secrets file
source ~/.config/nushell/secrets.nu

# Set some env configurations
$env.config = {
    show_banner: false,
    render_right_prompt_on_last_line : true
}
# Set starship
mkdir ~/.cache/starship
starship init nu | save -f ~/.cache/starship/init.nu
use ~/.cache/starship/init.nu

# Set the path for hyprshot
$env.HYPRSHOT_DIR = "/home/voivodic/Images"

# Set the default browser
$env.BROWSER = "microsoft-edge"

# Set the default editor
$env.EDITOR = "nvim"

# Skip Pi version check 
$env.PI_SKIP_VERSION_CHECK = 1

# Set some aliases
alias nix-update = nix flake update --flake ~/.config/nix
alias nix-upgrade = sudo nixos-rebuild switch --flake ~/.config/nix#nixos
alias hm-upgrade = home-manager switch --flake ~/.config/nix#voivodic
alias nix-clean = sudo nix-collect-garbage -d
alias pod-up = podman-compose up
alias pod-down = podman-compose down
# def cosmo [file] {apptainer exec ~/ImagesD/Cosmo/cosmo.sif python3 $file}

# Alias for zed
def zed [file] {zeditor $file}

# Source zoxide
zoxide init nushell | save -f ~/.zoxide.nu
source ~/.zoxide.nu
alias cd = z
