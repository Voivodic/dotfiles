#!/bin/bash

# Parse the command-line arguments
while [[ "$#" -gt 0 ]]; do
    case "$1" in
        --env)
            if [ -n "$2" ]; then
                ENV_TYPE="$2"
                shift
            else
                echo -e "Error: --env requires an argument (personal, vps or termux).\n"
                exit 1
            fi
            ;;
        *)
            echo -e "Unknown parameter passed: $1\n"
            exit 1
            ;;
    esac
    shift
done

# Check if curl is installed
if ! command -v curl >/dev/null 2>&1; then
     echo -e "curl is not installed! Please install curl to proceed.\n"
     exit 1
fi

# Setup for personal machine
if [ "$ENV_TYPE" = "personal" ]; then
    echo -e "Running personal setup...\n"

    # Create the configuration folders (if not present)
    echo -e "Creating configuration folders...\n"
    mkdir -p $HOME/.config
    mkdir -p $HOME/.ssh

    # Remove the existing directory with configurations
    echo -e "Removing existing configurations...\n"
    for dir in nushell nvim nix ghostty hypr swaync themes wal waybar waypaper wlogout wofi zed opencode; do
        rm -rf $HOME/.config/$dir
    done

    # Create the symbolic links with the configurations
    echo -e "Creating symbolic links...\n"
    ln -sf $PWD/starship/starship.toml $HOME/.config
    ln -sf $PWD/tmux/tmux.conf $HOME/.tmux.conf
    ln -sf $PWD/bash/bashrc $HOME/.bashrc  
    ln -sf $PWD/bash/profile $HOME/.profile
    ln -sf $PWD/ssh/config $HOME/.ssh
    ln -sf $PWD/agents/gemini/settings.json $HOME/.gemini/settings.json
    for dir in nushell nvim nix ghostty hyprland/hypr hyprland/swaync themes hyprland/wal hyprland/waybar hyprland/waypaper hyprland/wlogout hyprland/wofi zed agents/opencode; do
        ln -s $PWD/$dir $HOME/.config
    done

    # Create the correct nix.conf file
    cp $HOME/.config/nix/nix_linux.conf $HOME/.config/nix/nix.conf

    # Create the secrets files
    touch $HOME/.config/nushell/secrets.nu

    # Run nixos-rebuild
    echo -e "Downloading all packages and configuring the system...\n"
    sudo nixos-rebuild switch --flake $HOME/.config/nix#personal

    # Sourcing hyprland
    echo -e "Sourcing hyprland...\n"
    hyprctl reload

    # Manage tpm (Tmux Plugin Manager)
    TPM_DIR="$HOME/.tmux/plugins/tpm"
    if [ ! -d "$TPM_DIR" ]; then
        echo -e "Cloning tpm (Tmux Plugin Manager)...\n"
        git clone https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
    else
        echo -e "tpm (Tmux Plugin Manager) already exists. Updating...\n"
        (cd "$TPM_DIR" && git pull)
    fi

    # Install/update tmux plugins
    echo -e "Installing/updating tmux plugins...\n"
    . "$TPM_DIR/scripts/install_plugins.sh"

    echo -e "Setup complete!\n"

# Setup for vps with nixos
elif [ "$ENV_TYPE" = "vps-nixos" ]; then
    echo -e "Running vps-nixos setup...\n"

    # Create the configuration folders (if not present)
    echo -e "Creating configuration folders...\n"
    mkdir -p $HOME/.config
    mkdir -p $HOME/.ssh
    mkdir -p $HOME/.gemini

    # Remove the existing directory with configurations
    echo -e "Removing existing configurations...\n"
    for dir in nushell nvim nix opencode; do
        rm -rf $HOME/.config/$dir
    done

    # Create the symbolic links with the configurations
    echo -e "Creating symbolic links...\n"
    ln -sf $PWD/starship/starship.toml $HOME/.config
    ln -sf $PWD/tmux/tmux.conf $HOME/.tmux.conf
    ln -sf $PWD/bash/bashrc $HOME/.bashrc  
    ln -sf $PWD/bash/profile $HOME/.profile
    ln -sf $PWD/ssh/config $HOME/.ssh
    ln -sf $PWD/agents/gemini/settings.json $HOME/.gemini/settings.json
    for dir in nushell nvim nix agents/opencode; do
        ln -s $PWD/$dir $HOME/.config
    done

    # Create the correct nix.conf file
    cp $HOME/.config/nix/nix_linux.conf $HOME/.config/nix/nix.conf

    # Create the secrets files
    touch $HOME/.config/nushell/secrets.nu

    # Run nixos-rebuild
    echo -e "Downloading all packages and configuring the system...\n"
    sudo nixos-rebuild switch --flake $HOME/.config/nix#vps-nixos

    # Manage tpm (Tmux Plugin Manager)
    TPM_DIR="$HOME/.tmux/plugins/tpm"
    if [ ! -d "$TPM_DIR" ]; then
        echo -e "Cloning tpm (Tmux Plugin Manager)...\n"
        git clone https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
    else
        echo -e "tpm (Tmux Plugin Manager) already exists. Updating...\n"
        (cd "$TPM_DIR" && git pull)
    fi

    # Configure the user "rodrigues"
    # NOTE: this must run AFTER the nixos-rebuild above, since that is what creates her user.
    # nix.conf and secrets.nu are shared repo files (the config dirs are symlinked to the
    # same repo) and are already handled in voivodic's section, so they are not repeated here.
    echo -e "Configuring the user rodrigues...\n"
    RODRIGUES_HOME="/home/rodrigues"

    # The dotfiles repo lives in voivodic's home; rodrigues must be able to traverse it.
    # (homeMode = "755" in the flake handles new installs; this fixes already-provisioned ones.)
    sudo chmod a+x $HOME

    if id -u rodrigues &>/dev/null; then
        # Create the configuration folders (if not present)
        sudo -u rodrigues -H mkdir -p $RODRIGUES_HOME/.config $RODRIGUES_HOME/.ssh $RODRIGUES_HOME/.gemini

        # Remove the existing directory with configurations
        for dir in nushell nvim nix opencode; do
            sudo -u rodrigues -H rm -rf $RODRIGUES_HOME/.config/$dir
        done

        # Create the symbolic links with the configurations
        sudo -u rodrigues -H ln -sf $PWD/starship/starship.toml $RODRIGUES_HOME/.config
        sudo -u rodrigues -H ln -sf $PWD/tmux/tmux.conf $RODRIGUES_HOME/.tmux.conf
        sudo -u rodrigues -H ln -sf $PWD/bash/bashrc $RODRIGUES_HOME/.bashrc
        sudo -u rodrigues -H ln -sf $PWD/bash/profile $RODRIGUES_HOME/.profile
        for dir in nushell nvim nix; do
            sudo -u rodrigues -H ln -s $PWD/$dir $RODRIGUES_HOME/.config
        done

        # Manage tpm for rodrigues — the plugins are the same as voivodic's, since they
        # come from the shared tmux.conf; only the plugin clones themselves are per-user.
        # Run as a login shell so git resolves from rodrigues' own profile.
        sudo -u rodrigues -H bash -lc '
            export TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/"
            TPM_DIR="$HOME/.tmux/plugins/tpm"
            if [ ! -d "$TPM_DIR" ]; then
                echo -e "Cloning tpm (Tmux Plugin Manager) for rodrigues...\n"
                git clone https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
            else
                echo -e "tpm (Tmux Plugin Manager) already exists for rodrigues. Updating...\n"
                git -C "$TPM_DIR" pull
            fi

            echo -e "Installing/updating tmux plugins for rodrigues...\n"
            . "$TPM_DIR/scripts/install_plugins.sh"
        '
    else
        echo -e "User rodrigues does not exist! Did the nixos-rebuild succeed? Skipping her configuration.\n"
    fi

    # Install/update tmux plugins
    echo -e "Installing/updating tmux plugins...\n"
    # . "$TPM_DIR/scripts/install_plugins.sh"

    echo -e "Setup complete!\n"


# Setup for vps
elif [ "$ENV_TYPE" = "vps" ]; then
    echo -e "Running vps setup...\n"

    # Check if nix is already installed and sourced
    if ! command -v nix &> /dev/null; then
        # Install nix (multi-user)
        echo -e "Installing nix...\n"
        {
            sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --no-daemon
        } && echo -e "Nix installed!\n" || {
            echo -e "An error occurred while trying to install nix!\n"
            exit 1
        }

        # Source the nix profile script
        echo -e "Sourcing nix profile...\n"
        {
            . $HOME/.nix-profile/etc/profile.d/nix.sh 
        } && echo -e "Nix sourced!\n" || {
            echo -e "An error occurred while trying to source nix!\n"
            exit 1
        }
    else
        echo -e "Nix is already installed and sourced. Skipping installation and sourcing.\n"
    fi

    # Create the configuration foldes (if not present)
    echo -e "Creating configuration folders...\n"
    mkdir -p $HOME/.config
    mkdir -p $HOME/.ssh

    # Remove the existing directory with configurations
    echo -e "Removing existing configurations...\n"
    for dir in nushell nvim nix; do
        rm -rf $HOME/.config/$dir
    done

    # Create the symbolic links with the configurations
    echo -e "Creating symbolic links...\n"
    ln -sf $PWD/starship/starship.toml $HOME/.config
    ln -sf $PWD/tmux/tmux.conf $HOME/.tmux.conf
    ln -sf $PWD/bash/bashrc $HOME/.bashrc  
    ln -sf $PWD/bash/profile $HOME/.profile
    ln -sf $PWD/ssh/config $HOME/.ssh 
    for dir in nushell nvim nix; do
        ln -s $PWD/$dir $HOME/.config
    done

    # Create the correct nix.conf file
    cp $HOME/.config/nix/nix_linux.conf $HOME/.config/nix/nix.conf

    # Create the secrets files
    touch $HOME/.config/nushell/secrets.nu

    # Run home-manager
    echo -e "Downloading all packages and configuring the user ...\n"
    nix run home-manager/master -- switch --flake $HOME/.config/nix#vps

    # Manage tpm (Tmux Plugin Manager)
    TPM_DIR="$HOME/.tmux/plugins/tpm"
    if [ ! -d "$TPM_DIR" ]; then
        echo -e "Cloning tpm (Tmux Plugin Manager)...\n"
        git clone https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
    else
        echo -e "tpm (Tmux Plugin Manager) already exists. Updating...\n"
        (cd "$TPM_DIR" && git pull)
    fi

    # Install/update tmux plugins
    echo -e "Installing/updating tmux plugins...\n"
    . "$TPM_DIR/scripts/install_plugins.sh"

    echo -e "Setup complete!\n"

# Setup for termux using nix-on-droid
elif [ "$ENV_TYPE" = "termux" ]; then
    echo -e "Running termux setup...\n"

    # Create the configuration foldes (if not present)
    echo -e "Creating configuration folders...\n"
    mkdir -p $HOME/.config
    mkdir -p $HOME/.ssh

    # Remove the existing directory with configurations
    echo -e "Removing existing configurations...\n"
    for dir in nushell nix nvim opencode; do
        rm -rf $HOME/.config/$dir
    done
    rm -rf /data/data/com.termux/files/home/.termux

    # Create the symbolic links with the configurations
    echo -e "Creating symbolic links...\n"
    ln -sf $PWD/starship/starship.toml $HOME/.config
    ln -sf $PWD/tmux/tmux.conf $HOME/.tmux.conf
    ln -sf $PWD/bash/bashrc_termux $HOME/.bashrc  
    ln -sf $PWD/bash/profile $HOME/.profile
    ln -sf $PWD/ssh/config $HOME/.ssh 
    for dir in nushell nvim nix; do
        ln -s $PWD/$dir $HOME/.config
    done

    # Create the correct termux configuration
    mkdir /data/data/com.termux/files/home/.termux
    cp $PWD/termux/* /data/data/com.termux/files/home/.termux/

    # Create the correct nix.conf file
    cp $HOME/.config/nix/nix_linux.conf $HOME/.config/nix/nix.conf

    # Create the secrets files
    touch $HOME/.config/nushell/secrets.nu

    # Check if nix is already installed and sourced
    grep -qxF "sandbox = false" ~/.config/nix/nix.conf || echo "sandbox = false" >> ~/.config/nix/nix.conf
    if ! command -v nix &> /dev/null; then
        # Install nix (multi-user)
        echo -e "Installing nix...\n"
        {
            sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --no-daemon
        } && echo -e "Nix installed!\n" || {
            echo -e "An error occurred while trying to install nix!\n"
            exit 1
        }

        # Source the nix profile script
        echo -e "Sourcing nix profile...\n"
        {
            . $HOME/.nix-profile/etc/profile.d/nix.sh 
        } && echo -e "Nix sourced!\n" || {
            echo -e "An error occurred while trying to source nix!\n"
            exit 1
        }
    else
        echo -e "Nix is already installed and sourced. Skipping installation and sourcing.\n"
    fi

    # Run home-manager
    echo -e "Downloading all packages and configuring the user ...\n"
    nix run home-manager/master -- switch --flake $HOME/.config/nix#termux

    # Manage tpm (Tmux Plugin Manager)
    TPM_DIR="$HOME/.tmux/plugins/tpm"
    if [ ! -d "$TPM_DIR" ]; then
        echo -e "Cloning tpm (Tmux Plugin Manager)...\n"
        git clone https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
    else
        echo -e "tpm (Tmux Plugin Manager) already exists. Updating...\n"
        (cd "$TPM_DIR" && git pull)
    fi

    # Install/update tmux plugins
    echo -e "Installing/updating tmux plugins...\n"
    . "$TPM_DIR/scripts/install_plugins.sh"

    echo -e "Setup complete!\n"

else
    echo -e "Unknown environment. Skipping setup.\n"
    exit 1
fi
