{ pkgs, username, ... }:

{
    # Import the common configurations
    imports = [ ../common-home.nix ];

    # Configure the user
    home.username = username;
    home.homeDirectory = "/home/${username}";

    # Git identity
    programs.git.settings = {
        user.name = "Voivodic";
        user.email = "rodrigo.voivodic@gmail.com";
    };

    # List of packages for this user
    home.packages = with pkgs; [
        # LLM in terminal
        antigravity-cli
        opencode
        pi-coding-agent

        # To help AI agents
        rtk
        jq
        agent-browser
        # Headless browser backend for agent-browser
        chromium

        # For managing containers
        podman
        podman-compose
        apptainer
    ];
}
