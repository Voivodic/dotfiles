{ pkgs, username, ... }:

{
    # Import the common configurations
    imports = [ ../common-home.nix ];

    # Configurethe user
    home.username = username;
    home.homeDirectory = "/home/${username}";

    # Git identity
    programs.git.settings = {
        user.name = "Voivodic";
        user.email = "rodrigo.voivodic@gmail.com";
    };

    # List of pacckges for this system
    home.packages = with pkgs; [
        # Install latex
        texliveFull

        # Install sphinx for python documentation
        sphinx

        # Install LSPs
        ltex-ls-plus
        texlab
        # Formatters
        # Linters

        # LLM in terminal
        antigravity-cli
        antigravity-hub
        opencode
        pi-coding-agent

        # To help AI agents
        rtk
        jq
        agent-browser
        chromium

        # For managing containers
        podman
        podman-compose
        apptainer

        # Note taking
        obsidian
    ];
}
