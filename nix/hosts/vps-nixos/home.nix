{ pkgs, username, ... }:

{
    # Import the common configurations
    imports = [ ../common-home.nix ];

    # Configure the user
    home.username = username;
    home.homeDirectory = "/home/${username}";

    # List of packages for this system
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
